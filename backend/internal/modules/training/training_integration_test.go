package training_test

import (
	"context"
	"encoding/json"
	"io"
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/Javier0703/iron/backend/internal/modules/auth"
	"github.com/Javier0703/iron/backend/internal/modules/training"
	"github.com/Javier0703/iron/backend/internal/modules/training/wger"
	"github.com/Javier0703/iron/backend/internal/modules/users"
	"github.com/Javier0703/iron/backend/internal/platform/config"
	"github.com/Javier0703/iron/backend/internal/platform/database"
	"github.com/Javier0703/iron/backend/internal/platform/logger"
	"github.com/Javier0703/iron/backend/internal/platform/server"
	"github.com/Javier0703/iron/backend/internal/platform/timeutil"
)

func TestWgerSeederIdempotentStaticAndCatalogEndpoints(t *testing.T) {
	pool := database.OpenTestPool(t)
	log := logger.New("error", io.Discard)

	uRepo := users.NewPostgresRepository(pool)
	usersSvc := users.NewService(uRepo)
	tRepo := training.NewPostgresRepository(pool)
	tSvc := training.NewService(tRepo)
	tHandler := training.NewHTTPHandler(tSvc, log)

	jwtMgr, err := auth.NewJWTManager("test-jwt-secret-key-at-least-32-bytes-long", "iron-api", 15*time.Minute)
	if err != nil {
		t.Fatalf("new jwt manager: %v", err)
	}

	r := server.NewRouter(server.RouterDeps{
		Config: config.Config{
			AppEnv:             "test",
			AppVersion:         "1.0.0-test",
			CORSAllowedOrigins: []string{"*"},
			RateLimitRPS:       500,
			RateLimitBurst:     500,
		},
		Logger:        log,
		DB:            pool,
		AuthVerifier:  jwtMgr,
		MountTraining: tHandler.RegisterRoutes,
	})

	ctx := context.Background()

	// 1. Apply embedded static seed twice -> 0 errors, >= 42 exercises, zero duplicates
	if _, seedErr := wger.ApplyEmbeddedStaticSeeds(ctx, tRepo); seedErr != nil {
		t.Fatalf("apply static seed #1: %v", seedErr)
	}
	if _, seedErr := wger.ApplyEmbeddedStaticSeeds(ctx, tRepo); seedErr != nil {
		t.Fatalf("apply static seed #2: %v", seedErr)
	}

	// 2. Mock wger REST API v2 ingestion twice against PostgreSQL -> 2nd run reports 0 updates!
	const testWgerID = 999123
	t.Cleanup(func() {
		cleanCtx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
		defer cancel()
		if _, delErr := pool.Exec(cleanCtx, `DELETE FROM exercises WHERE wger_id = $1`, testWgerID); delErr != nil {
			t.Errorf("cleanup test wger exercise: %v", delErr)
		}
	})

	srv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, _ *http.Request) {
		w.Header().Set("Content-Type", "application/json")
		if encErr := json.NewEncoder(w).Encode(wger.ExerciseInfoPage{
			Count: 1,
			Next:  nil,
			Results: []wger.RawExerciseInfo{
				{
					ID:           testWgerID,
					Category:     wger.RawCategory{ID: 11, Name: "Chest"},
					Muscles:      []wger.RawMuscle{{ID: 4, Name: "Pectoralis major", ImageURLMain: "/static/images/muscles/main/muscle-4.svg"}},
					Equipment:    []wger.RawEquipment{{ID: 1, Name: "Barbell"}},
					Translations: []wger.RawTranslation{{Language: 4, Name: "Press Test Wger", Description: "<p>Descripción <b>limpia</b></p>"}, {Language: 2, Name: "Wger Test Press"}},
				},
			},
		}); encErr != nil {
			t.Errorf("encode mock wger page: %v", encErr)
		}
	}))
	defer srv.Close()

	client := wger.NewClient(srv.URL, srv.Client())
	stats1, _, err := wger.SeedFromWger(ctx, client, tRepo, 2)
	if err != nil {
		t.Fatalf("SeedFromWger run #1: %v", err)
	}
	if stats1.Fetched != 1 {
		t.Fatalf("expected 1 fetched, got %+v", stats1)
	}
	stats2, _, err := wger.SeedFromWger(ctx, client, tRepo, 2)
	if err != nil {
		t.Fatalf("SeedFromWger run #2: %v", err)
	}
	if stats2.InsertedOrUpdated != 0 || stats2.Unchanged != 1 {
		t.Fatalf("expected 0 updates and 1 unchanged on second wger seed run, got %+v", stats2)
	}

	// Verify HTML was stripped in DB
	var notes string
	if err := pool.QueryRow(ctx, `SELECT COALESCE(notes, '') FROM exercises WHERE wger_id = $1`, testWgerID).Scan(&notes); err != nil {
		t.Fatalf("query seeded wger notes: %v", err)
	}
	if strings.Contains(notes, "<") || notes != "Descripción limpia" {
		t.Fatalf("expected clean notes without HTML, got %q", notes)
	}

	// 3. Provision 2 users for catalog & anti-IDOR checks
	userA := provisionTrainingUser(t, pool, usersSvc, "ta")
	userB := provisionTrainingUser(t, pool, usersSvc, "tb")
	tokA, _, err := jwtMgr.IssueAccessToken(userA.ID, timeutil.NowUTC())
	if err != nil {
		t.Fatalf("issue token A: %v", err)
	}
	tokB, _, err := jwtMgr.IssueAccessToken(userB.ID, timeutil.NowUTC())
	if err != nil {
		t.Fatalf("issue token B: %v", err)
	}

	// 4. GET /api/v1/training/exercises/catalog pagination + ETag 304
	code, hdr, raw := callTrainingAPI(t, r, "/api/v1/training/exercises/catalog?limit=15", tokA, "")
	if code != http.StatusOK {
		t.Fatalf("expected 200 on catalog page 1, got %d: %s", code, string(raw))
	}
	etag := hdr.Get("ETag")
	if etag == "" || !strings.Contains(hdr.Get("Cache-Control"), "max-age=3600") {
		t.Fatalf("expected ETag and Cache-Control headers, got etag=%q cc=%q", etag, hdr.Get("Cache-Control"))
	}

	var cat1 training.ExerciseCatalogResponse
	if err := json.Unmarshal(raw, &cat1); err != nil {
		t.Fatalf("decode catalog response: %v", err)
	}
	if len(cat1.Items) != 15 || !cat1.HasMore || cat1.TotalCount < 42 || cat1.NextCursorTS == nil || cat1.NextCursorID == nil {
		t.Fatalf("unexpected page 1 catalog response: len=%d has_more=%v total=%d", len(cat1.Items), cat1.HasMore, cat1.TotalCount)
	}

	// Conditional request with If-None-Match -> 304 Not Modified
	code304, _, _ := callTrainingAPI(t, r, "/api/v1/training/exercises/catalog?limit=15", tokA, etag)
	if code304 != http.StatusNotModified {
		t.Fatalf("expected 304 Not Modified for matching ETag, got %d", code304)
	}

	// 5. Anti-IDOR on GET /api/v1/training/exercises/{id}
	customExID, err := uuid.NewV7()
	if err != nil {
		t.Fatalf("new uuid v7 customEx: %v", err)
	}
	now := timeutil.NowUTC()
	if _, upErr := tRepo.UpsertCustomExerciseSync(ctx, userA.ID, training.Exercise{
		ID:            customExID,
		Name:          "Secreto de User A",
		Equipment:     "dumbbells",
		PrimaryMuscle: "chest",
		TrackingType:  "weight_reps",
	}, now, now); upErr != nil {
		t.Fatalf("insert custom exercise for A: %v", upErr)
	}

	// User A can read own custom exercise & system wger exercise; User B gets 404 on User A's custom exercise
	codeA, _, _ := callTrainingAPI(t, r, "/api/v1/training/exercises/"+customExID.String(), tokA, "")
	if codeA != http.StatusOK {
		t.Fatalf("expected User A to read own custom exercise (200), got %d", codeA)
	}
	codeB, _, _ := callTrainingAPI(t, r, "/api/v1/training/exercises/"+customExID.String(), tokB, "")
	if codeB != http.StatusNotFound {
		t.Fatalf("expected User B to get 404 on User A custom exercise, got %d", codeB)
	}
	codeWger, _, _ := callTrainingAPI(t, r, "/api/v1/training/exercises/"+cat1.Items[0].ID.String(), tokB, "")
	if codeWger != http.StatusOK {
		t.Fatalf("expected User B to read public wger exercise (200), got %d", codeWger)
	}
}

func provisionTrainingUser(t *testing.T, pool *pgxpool.Pool, svc *users.Service, label string) users.UserProfile {
	t.Helper()
	uid, err := uuid.NewV7()
	if err != nil {
		t.Fatalf("new uuid v7 user: %v", err)
	}
	suffix := strings.ReplaceAll(uuid.NewString(), "-", "")[:8]
	prof, err := svc.ProvisionUser(context.Background(), users.ProvisionUserInput{
		ID:          uid,
		Email:       label + "_" + suffix + "@iron.local",
		DisplayName: "Trainer " + label,
	})
	if err != nil {
		t.Fatalf("provision user: %v", err)
	}
	t.Cleanup(func() {
		ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
		defer cancel()
		if _, delErr := pool.Exec(ctx, `DELETE FROM users WHERE id = $1`, prof.ID); delErr != nil {
			t.Errorf("cleanup user %s: %v", prof.ID, delErr)
		}
	})
	return prof
}

func callTrainingAPI(t *testing.T, r http.Handler, path, tok, ifNoneMatch string) (int, http.Header, []byte) {
	t.Helper()
	req, err := http.NewRequestWithContext(context.Background(), http.MethodGet, path, nil)
	if err != nil {
		t.Fatalf("new request: %v", err)
	}
	req.Header.Set("Authorization", "Bearer "+tok)
	if ifNoneMatch != "" {
		req.Header.Set("If-None-Match", ifNoneMatch)
	}
	rec := httptest.NewRecorder()
	r.ServeHTTP(rec, req)
	res := rec.Result()
	defer func() {
		if closeErr := res.Body.Close(); closeErr != nil {
			t.Errorf("close body: %v", closeErr)
		}
	}()
	raw, err := io.ReadAll(res.Body)
	if err != nil {
		t.Fatalf("read body: %v", err)
	}
	return res.StatusCode, res.Header, raw
}
