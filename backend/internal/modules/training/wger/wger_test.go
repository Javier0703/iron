package wger_test

import (
	"context"
	"encoding/json"
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"
	"time"

	"github.com/Javier0703/iron/backend/internal/modules/training"
	"github.com/Javier0703/iron/backend/internal/modules/training/wger"
)

func TestSanitizeDescription(t *testing.T) {
	raw := `<p>Acuéstate en el banco&nbsp;plano.</p><ul><li>Baja la <strong>barra</strong> al pecho</li><li>Empuja&amp;sube<br/>con control</li></ul><script>alert(1)</script>`
	got := wger.SanitizeDescription(raw)
	if strings.Contains(got, "<") || strings.Contains(got, ">") || strings.Contains(got, "&nbsp;") {
		t.Fatalf("expected HTML tags and entities stripped, got %q", got)
	}
	if !strings.Contains(got, "Acuéstate en el banco plano.") || !strings.Contains(got, "- Baja la barra al pecho") {
		t.Fatalf("unexpected sanitized description: %q", got)
	}

	// Truncation to <= 1000 runes
	longRaw := "<p>" + strings.Repeat("á", 1200) + "</p>"
	longGot := wger.SanitizeDescription(longRaw)
	if len([]rune(longGot)) > 1000 {
		t.Fatalf("expected <= 1000 runes, got %d", len([]rune(longGot)))
	}
}

func TestNormalizeExerciseMapsESENAndZones(t *testing.T) {
	raw := wger.RawExerciseInfo{
		ID:       192,
		Category: wger.RawCategory{ID: 11, Name: "Chest"},
		Muscles: []wger.RawMuscle{
			{ID: 4, Name: "Pectoralis major", ImageURLMain: "/static/images/muscles/main/muscle-4.svg"},
		},
		MusclesSecondary: []wger.RawMuscle{
			{ID: 2, Name: "Anterior deltoid", ImageURLSecondary: "/static/images/muscles/secondary/muscle-2.svg"},
			{ID: 5, Name: "Triceps brachii", ImageURLSecondary: "/static/images/muscles/secondary/muscle-5.svg"},
		},
		Equipment: []wger.RawEquipment{{ID: 1, Name: "Barbell"}},
		Images:    []wger.RawImage{{ID: 1, Image: "https://wger.de/media/exercise-images/192/bench.png", IsMain: true}},
		Translations: []wger.RawTranslation{
			{Language: 2, Name: "Bench Press", Description: "<p>Push the barbell up.</p>"},
			{Language: 4, Name: "Press de banca", Description: "<p>Empuja la barra.</p>"},
		},
	}

	norm, ok := wger.NormalizeExercise(raw)
	if !ok {
		t.Fatal("expected valid exercise to normalize")
	}
	if norm.WgerID != 192 || norm.Name != "Press de banca" || norm.Equipment != "barbell" || norm.PrimaryMuscle != "chest" {
		t.Fatalf("unexpected normalized core fields: %+v", norm)
	}
	if norm.NameEN == nil || *norm.NameEN != "Bench Press" || norm.NameES == nil || *norm.NameES != "Press de banca" {
		t.Fatalf("unexpected i18n names: es=%v en=%v", norm.NameES, norm.NameEN)
	}
	if norm.Notes == nil || *norm.Notes != "Empuja la barra." {
		t.Fatalf("unexpected sanitized notes: %v", norm.Notes)
	}
	if len(norm.FrontAnatomyZones) == 0 || len(norm.BackAnatomyZones) == 0 || len(norm.VisualRefs) != 4 {
		t.Fatalf("unexpected zones/visuals: front=%v back=%v refs=%v", norm.FrontAnatomyZones, norm.BackAnatomyZones, norm.VisualRefs)
	}
	if norm.ID != wger.DeterministicWgerUUID(192) {
		t.Fatal("expected deterministic UUID for wger_id=192")
	}

	// Entry without ES/EN name should be skipped
	_, skipOK := wger.NormalizeExercise(wger.RawExerciseInfo{ID: 999})
	if skipOK {
		t.Fatal("expected entry without ES/EN translation to be skipped")
	}
}

type memoryCatalogWriter struct {
	items map[int32]training.WgerExerciseUpsert
}

func (m *memoryCatalogWriter) UpsertWgerExercise(_ context.Context, item training.WgerExerciseUpsert, _ time.Time) (bool, error) {
	prev, exists := m.items[item.WgerID]
	m.items[item.WgerID] = item
	if !exists || prev.Name != item.Name {
		return true, nil
	}
	return false, nil
}

func (m *memoryCatalogWriter) ExecuteSeedSQL(_ context.Context, _ string) error {
	return nil
}

func TestSeedFromWgerPaginationAndIdempotency(t *testing.T) {
	var srv *httptest.Server
	srv = httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("Content-Type", "application/json")
		offset := r.URL.Query().Get("offset")
		if offset == "" || offset == "0" {
			next := srv.URL + "/exerciseinfo/?limit=100&offset=100"
			if encErr := json.NewEncoder(w).Encode(wger.ExerciseInfoPage{
				Count: 2,
				Next:  &next,
				Results: []wger.RawExerciseInfo{
					{
						ID:           101,
						Category:     wger.RawCategory{ID: 11, Name: "Chest"},
						Muscles:      []wger.RawMuscle{{ID: 4, Name: "Chest"}},
						Equipment:    []wger.RawEquipment{{ID: 3, Name: "Dumbbell"}},
						Translations: []wger.RawTranslation{{Language: 4, Name: "Press mancuernas", Description: "<p>Desc 1</p>"}},
					},
				},
			}); encErr != nil {
				t.Errorf("encode page 1: %v", encErr)
			}
			return
		}
		if encErr := json.NewEncoder(w).Encode(wger.ExerciseInfoPage{
			Count: 2,
			Next:  nil,
			Results: []wger.RawExerciseInfo{
				{
					ID:           102,
					Category:     wger.RawCategory{ID: 12, Name: "Back"},
					Muscles:      []wger.RawMuscle{{ID: 12, Name: "Lats"}},
					Equipment:    []wger.RawEquipment{{ID: 6, Name: "Pull-up bar"}},
					Translations: []wger.RawTranslation{{Language: 2, Name: "Pull-up", Description: "<p>Desc 2</p>"}},
				},
			},
		}); encErr != nil {
			t.Errorf("encode page 2: %v", encErr)
		}
	}))
	defer srv.Close()

	client := wger.NewClient(srv.URL, srv.Client())
	writer := &memoryCatalogWriter{items: make(map[int32]training.WgerExerciseUpsert)}

	stats1, collected, err := wger.SeedFromWger(context.Background(), client, writer, 5)
	if err != nil {
		t.Fatalf("first seed failed: %v", err)
	}
	if stats1.Pages != 2 || stats1.Fetched != 2 || stats1.InsertedOrUpdated != 2 || len(collected) != 2 {
		t.Fatalf("unexpected first seed stats: %+v", stats1)
	}

	stats2, _, err := wger.SeedFromWger(context.Background(), client, writer, 5)
	if err != nil {
		t.Fatalf("second seed failed: %v", err)
	}
	if stats2.InsertedOrUpdated != 0 || stats2.Unchanged != 2 {
		t.Fatalf("expected idempotent second run with 0 changes, got %+v", stats2)
	}

	sqlOut := wger.ExportSeedSQL(collected)
	if !strings.Contains(sqlOut, "ON CONFLICT (wger_id) DO UPDATE") {
		t.Fatal("expected idempotent ON CONFLICT SQL export")
	}
}
