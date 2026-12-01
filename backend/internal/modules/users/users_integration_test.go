package users_test

import (
	"bytes"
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
	"github.com/Javier0703/iron/backend/internal/modules/users"
	"github.com/Javier0703/iron/backend/internal/platform/config"
	"github.com/Javier0703/iron/backend/internal/platform/database"
	"github.com/Javier0703/iron/backend/internal/platform/logger"
	"github.com/Javier0703/iron/backend/internal/platform/server"
	"github.com/Javier0703/iron/backend/internal/platform/timeutil"
)

type usersTestEnv struct {
	pool   *pgxpool.Pool
	router http.Handler
	jwt    *auth.JWTManager
	svc    *users.Service
}

func setupUsersTestEnv(t *testing.T) *usersTestEnv {
	t.Helper()
	pool := database.OpenTestPool(t)
	log := logger.New("error", io.Discard)

	uRepo := users.NewPostgresRepository(pool)
	svc := users.NewService(uRepo)
	jwtMgr, err := auth.NewJWTManager("test-jwt-secret-key-at-least-32-bytes-long", "iron-api", 15*time.Minute)
	if err != nil {
		t.Fatalf("new jwt manager: %v", err)
	}

	h := users.NewHTTPHandler(svc, log)
	r := server.NewRouter(server.RouterDeps{
		Config: config.Config{
			AppEnv:             "test",
			AppVersion:         "1.0.0-test",
			CORSAllowedOrigins: []string{"*"},
			RateLimitRPS:       500,
			RateLimitBurst:     500,
		},
		Logger:       log,
		DB:           pool,
		AuthVerifier: jwtMgr,
		MountUsers:   h.RegisterRoutes,
	})

	return &usersTestEnv{pool: pool, router: r, jwt: jwtMgr, svc: svc}
}

func provisionTestUser(t *testing.T, env *usersTestEnv, label string) (users.UserProfile, string) {
	t.Helper()
	uid, err := uuid.NewV7()
	if err != nil {
		t.Fatalf("uuid v7: %v", err)
	}
	suffix := strings.ReplaceAll(uuid.NewString(), "-", "")[:8]
	prof, err := env.svc.ProvisionUser(context.Background(), users.ProvisionUserInput{
		ID:          uid,
		Email:       label + "_" + suffix + "@iron.local",
		DisplayName: "User " + label,
	})
	if err != nil {
		t.Fatalf("provision user %s: %v", label, err)
	}
	t.Cleanup(func() {
		ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
		defer cancel()
		if _, delErr := env.pool.Exec(ctx, `DELETE FROM users WHERE id = $1`, prof.ID); delErr != nil {
			t.Errorf("cleanup user %s: %v", prof.ID, delErr)
		}
	})
	tok, _, err := env.jwt.IssueAccessToken(prof.ID, timeutil.NowUTC())
	if err != nil {
		t.Fatalf("issue token: %v", err)
	}
	return prof, tok
}

func callUsersAPI(t *testing.T, r http.Handler, method, path, token string, body any) (int, []byte) {
	t.Helper()
	var bodyReader io.Reader
	if body != nil {
		raw, err := json.Marshal(body)
		if err != nil {
			t.Fatalf("marshal body: %v", err)
		}
		bodyReader = bytes.NewReader(raw)
	}
	req, err := http.NewRequestWithContext(context.Background(), method, path, bodyReader)
	if err != nil {
		t.Fatalf("new request: %v", err)
	}
	if body != nil {
		req.Header.Set("Content-Type", "application/json")
	}
	if token != "" {
		req.Header.Set("Authorization", "Bearer "+token)
	}
	rec := httptest.NewRecorder()
	r.ServeHTTP(rec, req)
	res := rec.Result()
	defer func() {
		if closeErr := res.Body.Close(); closeErr != nil {
			t.Errorf("close body: %v", closeErr)
		}
	}()
	data, err := io.ReadAll(res.Body)
	if err != nil {
		t.Fatalf("read body: %v", err)
	}
	return res.StatusCode, data
}

func TestUsersProfileHandleMealSlotsGoalsWeightsPrefsAndAntiIDOR(t *testing.T) {
	env := setupUsersTestEnv(t)
	userA, tokA := provisionTestUser(t, env, "alpha")
	userB, tokB := provisionTestUser(t, env, "beta")

	// 1. GET /users/me includes server-enforced free entitlements
	status, raw := callUsersAPI(t, env.router, http.MethodGet, "/api/v1/users/me", tokA, nil)
	if status != http.StatusOK {
		t.Fatalf("expected 200 on GET /users/me, got %d: %s", status, string(raw))
	}
	var profA users.UserProfile
	if err := json.Unmarshal(raw, &profA); err != nil {
		t.Fatalf("decode profile: %v", err)
	}
	if profA.Entitlements.PlanTier != "free" || *profA.Entitlements.MaxCustomExercises != 6 || *profA.Entitlements.MaxCustomWorkouts != 4 {
		t.Fatalf("unexpected entitlements: %+v", profA.Entitlements)
	}

	// 2. PATCH /users/me body metrics + handle availability + PATCH /users/me/handle
	status, raw = callUsersAPI(t, env.router, http.MethodPatch, "/api/v1/users/me", tokA, map[string]any{
		"display_name":    "Javier Iron",
		"birth_date":      "1995-05-20",
		"biological_sex":  "male",
		"height_cm":       180.0,
		"start_weight_kg": 82.0,
		"goal_weight_kg":  76.0,
		"specialty":       "hypertrophy",
	})
	if status != http.StatusOK {
		t.Fatalf("expected 200 on PATCH /users/me, got %d: %s", status, string(raw))
	}
	if err := json.Unmarshal(raw, &profA); err != nil {
		t.Fatalf("decode patched profile: %v", err)
	}
	if profA.AgeYears == nil || profA.BMI == nil || *profA.BMI != 25.3 {
		t.Fatalf("expected computed age_years and BMI 25.3, got age=%v bmi=%v", profA.AgeYears, profA.BMI)
	}

	newHandle := "iron_javier_" + strings.ReplaceAll(uuid.NewString(), "-", "")[:6]
	status, raw = callUsersAPI(t, env.router, http.MethodGet, "/api/v1/users/handles/availability?handle="+strings.ToUpper(newHandle), tokA, nil)
	if status != http.StatusOK {
		t.Fatalf("expected 200 on handle availability, got %d: %s", status, string(raw))
	}
	var avail users.HandleAvailability
	if err := json.Unmarshal(raw, &avail); err != nil {
		t.Fatalf("decode availability: %v", err)
	}
	if !avail.Available || avail.NormalizedHandle != newHandle {
		t.Fatalf("expected normalized handle %q available, got %+v", newHandle, avail)
	}

	status, _ = callUsersAPI(t, env.router, http.MethodPatch, "/api/v1/users/me/handle", tokA, map[string]any{
		"handle": strings.ToUpper(newHandle),
	})
	if status != http.StatusOK {
		t.Fatalf("expected 200 on PATCH /users/me/handle, got %d", status)
	}

	// User B checks case-insensitive availability -> false + conflict on update
	status, raw = callUsersAPI(t, env.router, http.MethodGet, "/api/v1/users/handles/availability?handle="+strings.ToUpper(newHandle), tokB, nil)
	if status != http.StatusOK {
		t.Fatalf("expected 200 checking taken handle, got %d", status)
	}
	if err := json.Unmarshal(raw, &avail); err != nil {
		t.Fatalf("decode availability B: %v", err)
	}
	if avail.Available {
		t.Fatal("expected User A's handle to be unavailable for User B case-insensitively")
	}
	status, _ = callUsersAPI(t, env.router, http.MethodPatch, "/api/v1/users/me/handle", tokB, map[string]any{
		"handle": strings.ToUpper(newHandle),
	})
	if status != http.StatusConflict {
		t.Fatalf("expected 409 conflict on taken handle, got %d", status)
	}

	// 3. Meal slots: 2..8 validation + reorder + anti-IDOR
	status, raw = callUsersAPI(t, env.router, http.MethodGet, "/api/v1/users/me/meal-slots", tokA, nil)
	if status != http.StatusOK {
		t.Fatalf("expected 200 listing meal slots, got %d", status)
	}
	var slotsResp struct {
		Items []users.UserMealSlot `json:"items"`
	}
	if err := json.Unmarshal(raw, &slotsResp); err != nil || len(slotsResp.Items) != 4 {
		t.Fatalf("expected 4 default meal slots, got len=%d err=%v", len(slotsResp.Items), err)
	}

	// Invalid 1 slot -> 422
	status, _ = callUsersAPI(t, env.router, http.MethodPut, "/api/v1/users/me/meal-slots", tokA, map[string]any{
		"items": []map[string]any{{"id": slotsResp.Items[0].ID, "slot_index": 0, "name": "Única"}},
	})
	if status != http.StatusUnprocessableEntity {
		t.Fatalf("expected 422 for < 2 meal slots, got %d", status)
	}

	// Valid reorder + rename + 5th slot
	slot5ID, err := uuid.NewV7()
	if err != nil {
		t.Fatalf("new uuid v7 slot5: %v", err)
	}
	status, raw = callUsersAPI(t, env.router, http.MethodPut, "/api/v1/users/me/meal-slots", tokA, map[string]any{
		"items": []map[string]any{
			{"id": slotsResp.Items[1].ID, "slot_index": 0, "name": "Almuerzo Temprano"},
			{"id": slotsResp.Items[0].ID, "slot_index": 1, "name": "Desayuno Tardío"},
			{"id": slot5ID, "slot_index": 2, "name": "Pre-entreno"},
		},
	})
	if status != http.StatusOK {
		t.Fatalf("expected 200 replacing/reordering meal slots, got %d: %s", status, string(raw))
	}
	if err := json.Unmarshal(raw, &slotsResp); err != nil || len(slotsResp.Items) != 3 {
		t.Fatalf("expected 3 updated meal slots, got %d err=%v", len(slotsResp.Items), err)
	}

	// Anti-IDOR: User B tries to hijack User A's meal slot UUID -> 403
	otherBSlotID, err := uuid.NewV7()
	if err != nil {
		t.Fatalf("new uuid v7 otherBSlot: %v", err)
	}
	status, _ = callUsersAPI(t, env.router, http.MethodPut, "/api/v1/users/me/meal-slots", tokB, map[string]any{
		"items": []map[string]any{
			{"id": slotsResp.Items[0].ID, "slot_index": 0, "name": "Hijack"},
			{"id": otherBSlotID, "slot_index": 1, "name": "Cena"},
		},
	})
	if status != http.StatusForbidden {
		t.Fatalf("expected 403 when User B attempts to claim User A meal slot ID, got %d", status)
	}

	// 4. Nutrition Goals (macro sum != 100 -> 422; valid -> 200 with Mifflin-St Jeor bmr_kcal)
	goalsID, err := uuid.NewV7()
	if err != nil {
		t.Fatalf("new uuid v7 goals: %v", err)
	}
	status, _ = callUsersAPI(t, env.router, http.MethodPut, "/api/v1/users/me/goals", tokA, map[string]any{
		"id":                     goalsID,
		"target_kcal":            2300,
		"maintenance_kcal":       2700,
		"diet_type":              "high_protein",
		"protein_pct":            40,
		"carbs_pct":              40,
		"fats_pct":               30,
		"exercise_days_per_week": 4,
		"goal_delta_pct":         -15,
		"water_goal_ml":          3000,
	})
	if status != http.StatusUnprocessableEntity {
		t.Fatalf("expected 422 when macro percentages sum to 110, got %d", status)
	}

	status, raw = callUsersAPI(t, env.router, http.MethodPut, "/api/v1/users/me/goals", tokA, map[string]any{
		"id":                     goalsID,
		"target_kcal":            2300,
		"maintenance_kcal":       2700,
		"diet_type":              "high_protein",
		"protein_pct":            35,
		"carbs_pct":              40,
		"fats_pct":               25,
		"locked_macro":           "protein",
		"exercise_days_per_week": 4,
		"goal_delta_pct":         -15,
		"water_goal_ml":          3000,
	})
	if status != http.StatusOK {
		t.Fatalf("expected 200 saving nutrition goals, got %d: %s", status, string(raw))
	}
	var goals users.NutritionGoals
	if err := json.Unmarshal(raw, &goals); err != nil {
		t.Fatalf("decode goals: %v", err)
	}
	if goals.BMRKcal == nil || *goals.BMRKcal <= 0 {
		t.Fatalf("expected computed bmr_kcal from Mifflin-St Jeor profile, got %v", goals.BMRKcal)
	}

	// 5. Weight entries CRUD + stats + Anti-IDOR
	wt1ID, err := uuid.NewV7()
	if err != nil {
		t.Fatalf("new uuid v7 wt1: %v", err)
	}
	wt2ID, err := uuid.NewV7()
	if err != nil {
		t.Fatalf("new uuid v7 wt2: %v", err)
	}
	nowMs := timeutil.NowUTC().UnixMilli()

	status, _ = callUsersAPI(t, env.router, http.MethodPost, "/api/v1/users/me/weights", tokA, map[string]any{
		"id":             wt1ID,
		"weight_kg":      81.4,
		"logged_date":    "2026-11-29",
		"recorded_at_ms": nowMs - 86400000,
		"context_tag":    "fasted",
		"note":           "Ayunas",
	})
	if status != http.StatusCreated {
		t.Fatalf("expected 201 creating weight 1, got %d", status)
	}
	status, _ = callUsersAPI(t, env.router, http.MethodPost, "/api/v1/users/me/weights", tokA, map[string]any{
		"id":             wt2ID,
		"weight_kg":      80.6,
		"logged_date":    "2026-11-30",
		"recorded_at_ms": nowMs,
		"context_tag":    "morning",
	})
	if status != http.StatusCreated {
		t.Fatalf("expected 201 creating weight 2, got %d", status)
	}

	status, raw = callUsersAPI(t, env.router, http.MethodGet, "/api/v1/users/me/weights?from=2026-11-01&to=2026-12-31", tokA, nil)
	if status != http.StatusOK {
		t.Fatalf("expected 200 listing weights, got %d", status)
	}
	var hist users.WeightHistory
	if err := json.Unmarshal(raw, &hist); err != nil || len(hist.Items) != 2 {
		t.Fatalf("expected 2 weight entries, got %d err=%v", len(hist.Items), err)
	}
	if *hist.MinKg != 80.6 || *hist.MaxKg != 81.4 || *hist.AvgKg != 81.0 {
		t.Fatalf("unexpected weight stats: min=%v avg=%v max=%v", *hist.MinKg, *hist.AvgKg, *hist.MaxKg)
	}

	// Anti-IDOR: User B cannot patch or delete User A's weight entry
	status, _ = callUsersAPI(t, env.router, http.MethodPatch, "/api/v1/users/me/weights/"+wt1ID.String(), tokB, map[string]any{
		"id":             wt1ID,
		"weight_kg":      50.0,
		"logged_date":    "2026-11-29",
		"recorded_at_ms": nowMs,
		"context_tag":    "evening",
	})
	if status != http.StatusNotFound {
		t.Fatalf("expected 404 when User B patches User A weight entry, got %d", status)
	}
	status, _ = callUsersAPI(t, env.router, http.MethodDelete, "/api/v1/users/me/weights/"+wt1ID.String(), tokB, nil)
	if status != http.StatusNotFound {
		t.Fatalf("expected 404 when User B deletes User A weight entry, got %d", status)
	}

	// User A updates and deletes own weight entry
	status, _ = callUsersAPI(t, env.router, http.MethodDelete, "/api/v1/users/me/weights/"+wt1ID.String(), tokA, nil)
	if status != http.StatusNoContent {
		t.Fatalf("expected 204 deleting own weight entry, got %d", status)
	}

	// 6. Preferences (SI/Imperial formatting + reminders)
	prefID, err := uuid.NewV7()
	if err != nil {
		t.Fatalf("new uuid v7 pref: %v", err)
	}
	status, raw = callUsersAPI(t, env.router, http.MethodPut, "/api/v1/users/me/preferences", tokA, map[string]any{
		"id":                     prefID,
		"weight_unit":            "lb",
		"height_unit":            "ft_in",
		"food_unit":              "oz",
		"energy_unit":            "kj",
		"water_unit":             "fl_oz",
		"time_format":            "12h",
		"week_start":             "sunday",
		"decimal_separator":      "dot",
		"default_water_step_ml":  350,
		"meal_reminder_enabled":  true,
		"meal_reminder_time":     "13:30",
		"water_reminder_enabled": true,
		"health_sync_enabled":    false,
	})
	if status != http.StatusOK {
		t.Fatalf("expected 200 updating preferences, got %d: %s", status, string(raw))
	}
	var prefs users.UserPreferences
	if err := json.Unmarshal(raw, &prefs); err != nil {
		t.Fatalf("decode prefs: %v", err)
	}
	if prefs.WeightUnit != "lb" || prefs.DefaultWaterStepMl != 350 || !prefs.MealReminderEnabled {
		t.Fatalf("unexpected preferences saved: %+v", prefs)
	}
	if userA.ID == userB.ID {
		t.Fatalf("expected distinct user IDs for userA and userB")
	}
}
