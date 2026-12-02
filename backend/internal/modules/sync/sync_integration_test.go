package sync_test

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
	"github.com/Javier0703/iron/backend/internal/modules/nutrition"
	"github.com/Javier0703/iron/backend/internal/modules/summary"
	"github.com/Javier0703/iron/backend/internal/modules/sync"
	"github.com/Javier0703/iron/backend/internal/modules/training"
	"github.com/Javier0703/iron/backend/internal/modules/users"
	"github.com/Javier0703/iron/backend/internal/platform/config"
	"github.com/Javier0703/iron/backend/internal/platform/database"
	"github.com/Javier0703/iron/backend/internal/platform/logger"
	"github.com/Javier0703/iron/backend/internal/platform/server"
	"github.com/Javier0703/iron/backend/internal/platform/timeutil"
)

type syncTestEnv struct {
	pool     *pgxpool.Pool
	router   http.Handler
	jwt      *auth.JWTManager
	usersSvc *users.Service
}

func setupSyncTestEnv(t *testing.T) *syncTestEnv {
	t.Helper()
	pool := database.OpenTestPool(t)
	log := logger.New("error", io.Discard)

	uRepo := users.NewPostgresRepository(pool)
	nRepo := nutrition.NewPostgresRepository(pool)
	tRepo := training.NewPostgresRepository(pool)
	sRepo := summary.NewPostgresRepository(pool)
	syncRepo := sync.NewPostgresRepository(pool)

	usersSvc := users.NewService(uRepo)
	jwtMgr, err := auth.NewJWTManager("test-jwt-secret-key-at-least-32-bytes-long", "iron-api", 15*time.Minute)
	if err != nil {
		t.Fatalf("new jwt manager: %v", err)
	}

	var handlers []sync.EntitySyncHandler
	handlers = append(handlers, usersSvc.SyncHandlers()...)
	handlers = append(handlers, nutrition.SyncHandlers(nRepo, usersSvc)...)
	handlers = append(handlers, training.SyncHandlers(tRepo, usersSvc)...)
	handlers = append(handlers, summary.NewDailyActivitySyncHandler(sRepo))
	syncSvc := sync.NewService(syncRepo, handlers...)

	syncHandler := sync.NewHTTPHandler(syncSvc, log)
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
		MountSync:    syncHandler.RegisterRoutes,
	})

	return &syncTestEnv{pool: pool, router: r, jwt: jwtMgr, usersSvc: usersSvc}
}

func createSyncUser(t *testing.T, env *syncTestEnv, label string) (users.UserProfile, string) {
	t.Helper()
	uid, err := uuid.NewV7()
	if err != nil {
		t.Fatalf("uuid v7: %v", err)
	}
	suffix := strings.ReplaceAll(uuid.NewString(), "-", "")[:8]
	prof, err := env.usersSvc.ProvisionUser(context.Background(), users.ProvisionUserInput{
		ID:          uid,
		Email:       "sync_" + label + "_" + suffix + "@iron.local",
		DisplayName: "Sync " + label,
	})
	if err != nil {
		t.Fatalf("provision user: %v", err)
	}
	t.Cleanup(func() {
		ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
		defer cancel()
		if _, delErr := env.pool.Exec(ctx, `DELETE FROM diary_entries WHERE user_id = $1`, prof.ID); delErr != nil {
			t.Errorf("cleanup diary_entries for %s: %v", prof.ID, delErr)
		}
		if _, delErr := env.pool.Exec(ctx, `DELETE FROM recipes WHERE user_id = $1`, prof.ID); delErr != nil {
			t.Errorf("cleanup recipes for %s: %v", prof.ID, delErr)
		}
		if _, delErr := env.pool.Exec(ctx, `DELETE FROM users WHERE id = $1`, prof.ID); delErr != nil {
			t.Errorf("cleanup sync user %s: %v", prof.ID, delErr)
		}
	})
	tok, _, err := env.jwt.IssueAccessToken(prof.ID, timeutil.NowUTC())
	if err != nil {
		t.Fatalf("issue token: %v", err)
	}
	return prof, tok
}

func doSyncReq(t *testing.T, r http.Handler, method, path, tok string, body any) (int, []byte) {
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
	if tok != "" {
		req.Header.Set("Authorization", "Bearer "+tok)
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

func TestSyncPushPullIdempotencyLWWSoftDeletePaginationAndAntiIDOR(t *testing.T) {
	env := setupSyncTestEnv(t)
	userA, tokA := createSyncUser(t, env, "alpha")
	userB, tokB := createSyncUser(t, env, "beta")

	t1 := time.Date(2026, 11, 30, 10, 0, 0, 500_000_000, time.UTC)
	t2 := time.Date(2026, 11, 30, 10, 0, 1, 999_000_000, time.UTC)
	tStale := t1

	wtID, err := uuid.NewV7()
	if err != nil {
		t.Fatalf("new uuid v7 wtID: %v", err)
	}
	opCreate, err := uuid.NewV7()
	if err != nil {
		t.Fatalf("new uuid v7 opCreate: %v", err)
	}

	// 1. Push create weight_entry
	status, raw := doSyncReq(t, env.router, http.MethodPost, "/api/v1/sync/push", tokA, map[string]any{
		"operations": []map[string]any{
			{
				"operation_id":         opCreate,
				"entity_type":          "weight_entry",
				"entity_id":            wtID,
				"op_type":              "UPSERT",
				"base_version":         0,
				"client_updated_at_ms": t1.UnixMilli(),
				"payload": map[string]any{
					"weight_kg":      80.5,
					"logged_date":    "2026-11-30",
					"recorded_at_ms": t1.UnixMilli(),
					"context_tag":    "fasted",
				},
			},
		},
	})
	if status != http.StatusOK {
		t.Fatalf("expected 200 on sync/push, got %d: %s", status, string(raw))
	}
	var pushResp sync.PushResponse
	if err := json.Unmarshal(raw, &pushResp); err != nil {
		t.Fatalf("decode pushResp: %v", err)
	}
	if len(pushResp.Results) != 1 || pushResp.Results[0].Status != sync.StatusApplied || pushResp.Results[0].ServerVersion != 1 {
		t.Fatalf("unexpected push create result: %+v", pushResp.Results)
	}

	// 2. Duplicate operation_id -> duplicate_ignored (100% idempotent)
	status, raw = doSyncReq(t, env.router, http.MethodPost, "/api/v1/sync/push", tokA, map[string]any{
		"operations": []map[string]any{
			{
				"operation_id":         opCreate,
				"entity_type":          "weight_entry",
				"entity_id":            wtID,
				"op_type":              "UPSERT",
				"base_version":         0,
				"client_updated_at_ms": t1.UnixMilli(),
				"payload": map[string]any{
					"weight_kg":      99.9,
					"logged_date":    "2026-11-30",
					"recorded_at_ms": t1.UnixMilli(),
					"context_tag":    "fasted",
				},
			},
		},
	})
	if status != http.StatusOK {
		t.Fatalf("expected 200 on duplicate push, got %d", status)
	}
	if err := json.Unmarshal(raw, &pushResp); err != nil {
		t.Fatalf("decode duplicate pushResp: %v", err)
	}
	if pushResp.Results[0].Status != sync.StatusDuplicateIgnored || pushResp.Results[0].ServerVersion != 1 {
		t.Fatalf("expected duplicate_ignored with version 1, got %+v", pushResp.Results[0])
	}

	// 3. Newer update at .999Z -> applied (version 2)
	opUpdate, err := uuid.NewV7()
	if err != nil {
		t.Fatalf("new uuid v7 opUpdate: %v", err)
	}
	status, raw = doSyncReq(t, env.router, http.MethodPost, "/api/v1/sync/push", tokA, map[string]any{
		"operations": []map[string]any{
			{
				"operation_id":         opUpdate,
				"entity_type":          "weight_entry",
				"entity_id":            wtID,
				"op_type":              "UPSERT",
				"base_version":         1,
				"client_updated_at_ms": t2.UnixMilli(),
				"payload": map[string]any{
					"weight_kg":      79.8,
					"logged_date":    "2026-11-30",
					"recorded_at_ms": t2.UnixMilli(),
					"context_tag":    "morning",
				},
			},
		},
	})
	if status != http.StatusOK {
		t.Fatalf("expected 200 on update push, got %d", status)
	}
	if err := json.Unmarshal(raw, &pushResp); err != nil {
		t.Fatalf("decode update pushResp: %v", err)
	}
	if pushResp.Results[0].Status != sync.StatusApplied || pushResp.Results[0].ServerVersion != 2 {
		t.Fatalf("expected applied version 2, got %+v", pushResp.Results[0])
	}

	// 4. Stale update with older timestamp -> stale_conflict + authoritative snapshot
	opStale, err := uuid.NewV7()
	if err != nil {
		t.Fatalf("new uuid v7 opStale: %v", err)
	}
	status, raw = doSyncReq(t, env.router, http.MethodPost, "/api/v1/sync/push", tokA, map[string]any{
		"operations": []map[string]any{
			{
				"operation_id":         opStale,
				"entity_type":          "weight_entry",
				"entity_id":            wtID,
				"op_type":              "UPSERT",
				"base_version":         1,
				"client_updated_at_ms": tStale.UnixMilli(),
				"payload": map[string]any{
					"weight_kg":      90.0,
					"logged_date":    "2026-11-30",
					"recorded_at_ms": tStale.UnixMilli(),
					"context_tag":    "evening",
				},
			},
		},
	})
	if status != http.StatusOK {
		t.Fatalf("expected 200 on stale push, got %d", status)
	}
	if err := json.Unmarshal(raw, &pushResp); err != nil {
		t.Fatalf("decode stale pushResp: %v", err)
	}
	resStale := pushResp.Results[0]
	if resStale.Status != sync.StatusStaleConflict || resStale.ServerVersion != 2 || resStale.ServerSnapshot == nil {
		t.Fatalf("expected stale_conflict with snapshot, got %+v", resStale)
	}
	if gotKg, ok := resStale.ServerSnapshot["weight_kg"].(float64); !ok || gotKg != 79.8 {
		t.Fatalf("expected server snapshot weight_kg 79.8, got %v", resStale.ServerSnapshot["weight_kg"])
	}

	// 5. Anti-IDOR: User B tries to overwrite User A's weight_entry, User A's profile, and replay User A's operation_id
	opIDOR1, err := uuid.NewV7()
	if err != nil {
		t.Fatalf("new uuid v7 opIDOR1: %v", err)
	}
	opIDOR2, err := uuid.NewV7()
	if err != nil {
		t.Fatalf("new uuid v7 opIDOR2: %v", err)
	}
	status, raw = doSyncReq(t, env.router, http.MethodPost, "/api/v1/sync/push", tokB, map[string]any{
		"operations": []map[string]any{
			{
				"operation_id":         opIDOR1,
				"entity_type":          "weight_entry",
				"entity_id":            wtID,
				"op_type":              "DELETE",
				"base_version":         2,
				"client_updated_at_ms": t2.Add(time.Second).UnixMilli(),
			},
			{
				"operation_id":         opIDOR2,
				"entity_type":          "user_profile",
				"entity_id":            userA.ID,
				"op_type":              "UPSERT",
				"base_version":         1,
				"client_updated_at_ms": t2.Add(time.Second).UnixMilli(),
				"payload":              map[string]any{"display_name": "Hacked"},
			},
			{
				"operation_id":         opCreate,
				"entity_type":          "weight_entry",
				"entity_id":            wtID,
				"op_type":              "UPSERT",
				"base_version":         0,
				"client_updated_at_ms": t2.Add(time.Second).UnixMilli(),
				"payload":              map[string]any{"weight_kg": 70.0, "logged_date": "2026-11-30", "recorded_at_ms": t2.UnixMilli(), "context_tag": "fasted"},
			},
		},
	})
	if status != http.StatusOK {
		t.Fatalf("expected 200 on IDOR batch, got %d: %s", status, string(raw))
	}
	if err := json.Unmarshal(raw, &pushResp); err != nil {
		t.Fatalf("decode IDOR pushResp: %v", err)
	}
	for i, item := range pushResp.Results {
		if item.Status != sync.StatusRejected {
			t.Fatalf("result %d: expected rejected for IDOR attempt, got %+v", i, item)
		}
	}

	// 6. Push two water_logs sharing identical millisecond timestamp .500Z + soft-delete weight_entry
	sameTS := time.Date(2026, 11, 30, 11, 0, 0, 500_000_000, time.UTC)
	wl1, err := uuid.NewV7()
	if err != nil {
		t.Fatalf("new uuid v7 wl1: %v", err)
	}
	wl2, err := uuid.NewV7()
	if err != nil {
		t.Fatalf("new uuid v7 wl2: %v", err)
	}
	tDel := time.Date(2026, 11, 30, 12, 0, 0, 123_000_000, time.UTC)
	opWL1, err := uuid.NewV7()
	if err != nil {
		t.Fatalf("new uuid v7 opWL1: %v", err)
	}
	opWL2, err := uuid.NewV7()
	if err != nil {
		t.Fatalf("new uuid v7 opWL2: %v", err)
	}
	opDel, err := uuid.NewV7()
	if err != nil {
		t.Fatalf("new uuid v7 opDel: %v", err)
	}

	status, raw = doSyncReq(t, env.router, http.MethodPost, "/api/v1/sync/push", tokA, map[string]any{
		"operations": []map[string]any{
			{
				"operation_id":         opWL1,
				"entity_type":          "water_log",
				"entity_id":            wl1,
				"op_type":              "UPSERT",
				"base_version":         0,
				"client_updated_at_ms": sameTS.UnixMilli(),
				"payload":              map[string]any{"diary_date": "2026-11-30", "amount_ml": 250, "step_used_ml": 250},
			},
			{
				"operation_id":         opWL2,
				"entity_type":          "water_log",
				"entity_id":            wl2,
				"op_type":              "UPSERT",
				"base_version":         0,
				"client_updated_at_ms": sameTS.UnixMilli(),
				"payload":              map[string]any{"diary_date": "2026-11-30", "amount_ml": 500, "step_used_ml": 250},
			},
			{
				"operation_id":         opDel,
				"entity_type":          "weight_entry",
				"entity_id":            wtID,
				"op_type":              "DELETE",
				"base_version":         2,
				"client_updated_at_ms": tDel.UnixMilli(),
			},
		},
	})
	if status != http.StatusOK {
		t.Fatalf("expected 200 on batch 2, got %d: %s", status, string(raw))
	}

	// 7. Paginate /api/v1/sync/pull?since=2026-11-30T10:59:59.999Z&limit=1 -> must return wl1, wl2 (same .500Z!), wtID tombstone,
	// plus the user's bootstrapped profile/preferences/entitlements/4 meal_slots (10 records total) without dropping any tie-broken row!
	since := "2026-11-30T10:59:59.999Z"
	var pulled []sync.ChangeRecord
	cursorTS := since
	cursorID := ""
	for page := 0; page < 15; page++ {
		url := "/api/v1/sync/pull?since=" + cursorTS + "&limit=1"
		if cursorID != "" {
			url = "/api/v1/sync/pull?cursor_ts=" + cursorTS + "&cursor_id=" + cursorID + "&limit=1"
		}
		pStatus, pRaw := doSyncReq(t, env.router, http.MethodGet, url, tokA, nil)
		if pStatus != http.StatusOK {
			t.Fatalf("pull page %d failed with %d: %s", page, pStatus, string(pRaw))
		}
		var pullResp sync.PullResponse
		if err := json.Unmarshal(pRaw, &pullResp); err != nil {
			t.Fatalf("decode pullResp: %v", err)
		}
		pulled = append(pulled, pullResp.Changes...)
		if !pullResp.HasMore {
			break
		}
		if pullResp.NextCursorTS == nil || pullResp.NextCursorID == nil {
			t.Fatal("expected next_cursor_ts and next_cursor_id when has_more=true")
		}
		cursorTS = *pullResp.NextCursorTS
		cursorID = pullResp.NextCursorID.String()
	}

	if len(pulled) != 10 {
		t.Fatalf("expected 10 pulled records (2 water_logs + 1 weight tombstone + 7 bootstrap records), got %d: %+v", len(pulled), pulled)
	}
	seenIDs := make(map[uuid.UUID]sync.ChangeRecord, len(pulled))
	for _, ch := range pulled {
		seenIDs[ch.EntityID] = ch
	}
	if _, ok := seenIDs[wl1]; !ok {
		t.Fatal("missing wl1 from tie-breaker pagination")
	}
	if _, ok := seenIDs[wl2]; !ok {
		t.Fatal("missing wl2 from tie-breaker pagination")
	}
	if _, ok := seenIDs[userA.ID]; !ok {
		t.Fatal("missing userA profile from incremental pull")
	}
	tomb, ok := seenIDs[wtID]
	if !ok || !tomb.IsDeleted || tomb.DeletedAtMs == nil || *tomb.DeletedAtMs != tDel.UnixMilli() {
		t.Fatalf("expected soft-delete tombstone for wtID with exact ms %d, got %+v", tDel.UnixMilli(), tomb)
	}

	// User B's pull must NOT contain any of User A's entity IDs!
	status, raw = doSyncReq(t, env.router, http.MethodGet, "/api/v1/sync/pull?since=2026-11-30T10:59:59.999Z", tokB, nil)
	if status != http.StatusOK {
		t.Fatalf("expected 200 on User B pull, got %d", status)
	}
	var pullB sync.PullResponse
	if err := json.Unmarshal(raw, &pullB); err != nil {
		t.Fatalf("decode pullB: %v", err)
	}
	for _, ch := range pullB.Changes {
		if ch.EntityID == wtID || ch.EntityID == wl1 || ch.EntityID == wl2 || ch.EntityID == userA.ID {
			t.Fatalf("IDOR leak: User B pulled User A entity %s", ch.EntityID)
		}
	}

	// 8. Entitlement quota enforcement via /sync/push (free tier max 6 custom exercises -> 7th rejected)
	ops := make([]map[string]any, 0, 7)
	tsBase := time.Date(2026, 11, 30, 14, 0, 0, 0, time.UTC)
	for i := 0; i < 7; i++ {
		exID, exErr := uuid.NewV7()
		if exErr != nil {
			t.Fatalf("new uuid v7 exID: %v", exErr)
		}
		opID, opErr := uuid.NewV7()
		if opErr != nil {
			t.Fatalf("new uuid v7 opID: %v", opErr)
		}
		ops = append(ops, map[string]any{
			"operation_id":         opID,
			"entity_type":          "exercise",
			"entity_id":            exID,
			"op_type":              "UPSERT",
			"base_version":         0,
			"client_updated_at_ms": tsBase.Add(time.Duration(i) * time.Millisecond).UnixMilli(),
			"payload": map[string]any{
				"name":              "Custom Exercise",
				"equipment":         "dumbbells",
				"primary_muscle":    "chest",
				"secondary_muscles": []string{},
				"tracking_type":     "weight_reps",
			},
		})
	}
	status, raw = doSyncReq(t, env.router, http.MethodPost, "/api/v1/sync/push", tokA, map[string]any{"operations": ops})
	if status != http.StatusOK {
		t.Fatalf("expected 200 on exercise quota batch, got %d: %s", status, string(raw))
	}
	if err := json.Unmarshal(raw, &pushResp); err != nil {
		t.Fatalf("decode quota pushResp: %v", err)
	}
	for i := 0; i < 6; i++ {
		if pushResp.Results[i].Status != sync.StatusApplied {
			t.Fatalf("expected exercise %d to be applied, got %+v", i, pushResp.Results[i])
		}
	}
	if pushResp.Results[6].Status != sync.StatusRejected || pushResp.Results[6].ErrorCode == nil || *pushResp.Results[6].ErrorCode != "ENTITLEMENT_LIMIT_REACHED" {
		t.Fatalf("expected 7th exercise to be rejected with ENTITLEMENT_LIMIT_REACHED, got %+v", pushResp.Results[6])
	}
	if userB.ID == userA.ID {
		t.Fatalf("expected distinct user IDs")
	}
}

func TestSyncAuditRegressionsProfileClearingBMRMealSlotReplacementAndExerciseValidation(t *testing.T) {
	env := setupSyncTestEnv(t)
	user, tok := createSyncUser(t, env, "audit_reg")

	mustUUID := func() uuid.UUID {
		id, err := uuid.NewV7()
		if err != nil {
			t.Fatalf("uuid.NewV7: %v", err)
		}
		return id
	}

	baseTS := timeutil.NowUTC().Add(time.Minute)

	// 1. Set anthropometric profile fields + nutrition_goal -> verify bmr_kcal computed & returned in push snapshot
	goalID := mustUUID()
	status, raw := doSyncReq(t, env.router, http.MethodPost, "/api/v1/sync/push", tok, map[string]any{
		"operations": []map[string]any{
			{
				"operation_id":         mustUUID(),
				"entity_type":          "user_profile",
				"entity_id":            user.ID,
				"op_type":              "UPSERT",
				"base_version":         user.Version,
				"client_updated_at_ms": baseTS.UnixMilli(),
				"payload": map[string]any{
					"birth_date":      "1996-05-10",
					"biological_sex":  "male",
					"height_cm":       180.0,
					"start_weight_kg": 80.0,
					"goal_weight_kg":  75.0,
				},
			},
			{
				"operation_id":         mustUUID(),
				"entity_type":          "nutrition_goal",
				"entity_id":            goalID,
				"op_type":              "UPSERT",
				"base_version":         0,
				"client_updated_at_ms": baseTS.Add(10 * time.Millisecond).UnixMilli(),
				"payload": map[string]any{
					"id":                     goalID,
					"target_kcal":            2300,
					"maintenance_kcal":       2600,
					"diet_type":              "high_protein",
					"protein_pct":            35,
					"carbs_pct":              40,
					"fats_pct":               25,
					"exercise_days_per_week": 4,
					"goal_delta_pct":         -11.5,
					"water_goal_ml":          3000,
				},
			},
		},
	})
	if status != http.StatusOK {
		t.Fatalf("expected 200 setting profile + goal, got %d: %s", status, string(raw))
	}
	var pushResp sync.PushResponse
	if err := json.Unmarshal(raw, &pushResp); err != nil {
		t.Fatalf("decode pushResp: %v", err)
	}
	if pushResp.Results[1].Status != sync.StatusApplied || pushResp.Results[1].ServerSnapshot == nil {
		t.Fatalf("expected nutrition_goal applied with snapshot, got %+v", pushResp.Results[1])
	}
	if bmrVal, ok := pushResp.Results[1].ServerSnapshot["bmr_kcal"].(float64); !ok || bmrVal <= 0 {
		t.Fatalf("expected positive bmr_kcal in nutrition_goal push snapshot, got %v", pushResp.Results[1].ServerSnapshot["bmr_kcal"])
	}

	// Verify /sync/pull includes bmr_kcal for nutrition_goal
	status, raw = doSyncReq(t, env.router, http.MethodGet, "/api/v1/sync/pull?since="+timeutil.FormatCursorISO(baseTS.Add(-time.Second)), tok, nil)
	if status != http.StatusOK {
		t.Fatalf("expected 200 on sync/pull, got %d: %s", status, string(raw))
	}
	var pullResp sync.PullResponse
	if err := json.Unmarshal(raw, &pullResp); err != nil {
		t.Fatalf("decode pullResp: %v", err)
	}
	foundGoalBMR := false
	for _, ch := range pullResp.Changes {
		if ch.EntityType == "nutrition_goal" && ch.Data != nil {
			if bmrVal, ok := ch.Data["bmr_kcal"].(float64); ok && bmrVal > 0 {
				foundGoalBMR = true
			}
		}
	}
	if !foundGoalBMR {
		t.Fatalf("expected /sync/pull nutrition_goal data to include positive bmr_kcal")
	}

	// 2. Explicit JSON null clears nullable profile fields via /sync/push
	clearTS := baseTS.Add(100 * time.Millisecond)
	status, raw = doSyncReq(t, env.router, http.MethodPost, "/api/v1/sync/push", tok, map[string]any{
		"operations": []map[string]any{
			{
				"operation_id":         mustUUID(),
				"entity_type":          "user_profile",
				"entity_id":            user.ID,
				"op_type":              "UPSERT",
				"base_version":         2,
				"client_updated_at_ms": clearTS.UnixMilli(),
				"payload": map[string]any{
					"height_cm":      nil,
					"goal_weight_kg": nil,
				},
			},
		},
	})
	if status != http.StatusOK {
		t.Fatalf("expected 200 clearing nullable profile fields, got %d: %s", status, string(raw))
	}
	if err := json.Unmarshal(raw, &pushResp); err != nil {
		t.Fatalf("decode clear pushResp: %v", err)
	}
	snap := pushResp.Results[0].ServerSnapshot
	if pushResp.Results[0].Status != sync.StatusApplied || snap == nil {
		t.Fatalf("expected applied profile clear, got %+v", pushResp.Results[0])
	}
	if snap["height_cm"] != nil || snap["goal_weight_kg"] != nil {
		t.Fatalf("expected height_cm and goal_weight_kg cleared to nil, got height=%v goal=%v", snap["height_cm"], snap["goal_weight_kg"])
	}

	// 3. Offline user_meal_slot replacement at occupied slot_index 0 displaces server default cleanly,
	// and deleting below minimum 2 active slots is rejected with VALIDATION_ERROR.
	initialSlots, err := env.usersSvc.ListMealSlots(context.Background(), user.ID)
	if err != nil || len(initialSlots) != 4 {
		t.Fatalf("expected 4 initial meal slots, got len=%d err=%v", len(initialSlots), err)
	}
	newSlot0 := mustUUID()
	slotTS := clearTS.Add(50 * time.Millisecond)
	status, raw = doSyncReq(t, env.router, http.MethodPost, "/api/v1/sync/push", tok, map[string]any{
		"operations": []map[string]any{
			{
				"operation_id":         mustUUID(),
				"entity_type":          "user_meal_slot",
				"entity_id":            newSlot0,
				"op_type":              "UPSERT",
				"base_version":         0,
				"client_updated_at_ms": slotTS.UnixMilli(),
				"payload": map[string]any{
					"slot_index": 0,
					"name":       "Pre-Entreno Offline",
				},
			},
			// Delete slots 2 & 3 -> leaves 2 active slots (allowed)
			{
				"operation_id":         mustUUID(),
				"entity_type":          "user_meal_slot",
				"entity_id":            initialSlots[2].ID,
				"op_type":              "DELETE",
				"base_version":         initialSlots[2].Version,
				"client_updated_at_ms": slotTS.Add(1 * time.Millisecond).UnixMilli(),
			},
			{
				"operation_id":         mustUUID(),
				"entity_type":          "user_meal_slot",
				"entity_id":            initialSlots[3].ID,
				"op_type":              "DELETE",
				"base_version":         initialSlots[3].Version,
				"client_updated_at_ms": slotTS.Add(2 * time.Millisecond).UnixMilli(),
			},
			// Attempt deleting slot 1 -> only 1 slot would remain -> MUST be rejected
			{
				"operation_id":         mustUUID(),
				"entity_type":          "user_meal_slot",
				"entity_id":            initialSlots[1].ID,
				"op_type":              "DELETE",
				"base_version":         initialSlots[1].Version,
				"client_updated_at_ms": slotTS.Add(3 * time.Millisecond).UnixMilli(),
			},
		},
	})
	if status != http.StatusOK {
		t.Fatalf("expected 200 on meal slot batch, got %d: %s", status, string(raw))
	}
	if err := json.Unmarshal(raw, &pushResp); err != nil {
		t.Fatalf("decode meal slot pushResp: %v", err)
	}
	for i := 0; i < 3; i++ {
		if pushResp.Results[i].Status != sync.StatusApplied {
			t.Fatalf("slot op %d expected applied, got %+v", i, pushResp.Results[i])
		}
	}
	if pushResp.Results[3].Status != sync.StatusRejected || pushResp.Results[3].ErrorCode == nil || *pushResp.Results[3].ErrorCode != "VALIDATION_ERROR" {
		t.Fatalf("expected 4th delete (below 2 slots) rejected with VALIDATION_ERROR, got %+v", pushResp.Results[3])
	}

	// 4. Invalid exercise category must reject cleanly with VALIDATION_ERROR (never 500 PG CHECK error)
	badExID := mustUUID()
	status, raw = doSyncReq(t, env.router, http.MethodPost, "/api/v1/sync/push", tok, map[string]any{
		"operations": []map[string]any{
			{
				"operation_id":         mustUUID(),
				"entity_type":          "exercise",
				"entity_id":            badExID,
				"op_type":              "UPSERT",
				"base_version":         0,
				"client_updated_at_ms": slotTS.Add(10 * time.Millisecond).UnixMilli(),
				"payload": map[string]any{
					"name":              "Bad Cat Exercise",
					"category":          "invalid_cat",
					"equipment":         "dumbbells",
					"primary_muscle":    "chest",
					"secondary_muscles": []string{},
					"tracking_type":     "weight_reps",
				},
			},
		},
	})
	if status != http.StatusOK {
		t.Fatalf("expected 200 with per-op rejection on invalid exercise category, got %d: %s", status, string(raw))
	}
	if err := json.Unmarshal(raw, &pushResp); err != nil {
		t.Fatalf("decode badEx pushResp: %v", err)
	}
	if pushResp.Results[0].Status != sync.StatusRejected || pushResp.Results[0].ErrorCode == nil || *pushResp.Results[0].ErrorCode != "VALIDATION_ERROR" {
		t.Fatalf("expected VALIDATION_ERROR for invalid exercise category, got %+v", pushResp.Results[0])
	}
}


func TestSyncNutritionParityNullClearingAndAntiIDOR(t *testing.T) {
	env := setupSyncTestEnv(t)
	userA, tokA := createSyncUser(t, env, "nutri_a")
	_, tokB := createSyncUser(t, env, "nutri_b")

	mustUUID := func() uuid.UUID {
		id, err := uuid.NewV7()
		if err != nil {
			t.Fatalf("uuid.NewV7: %v", err)
		}
		return id
	}

	slotsA, err := env.usersSvc.ListMealSlots(context.Background(), userA.ID)
	if err != nil || len(slotsA) == 0 {
		t.Fatalf("list meal slots A: %v", err)
	}

	ts := time.Date(2026, 12, 1, 9, 0, 0, 123_000_000, time.UTC)
	foodID := mustUUID()
	recipeID := mustUUID()
	ingID := mustUUID()
	entryID := mustUUID()
	waterID := mustUUID()

	// 1. Push food_item (with brand & 2 micros) + recipe + diary_entry + water_log for User A
	status, raw := doSyncReq(t, env.router, http.MethodPost, "/api/v1/sync/push", tokA, map[string]any{
		"operations": []map[string]any{
			{
				"operation_id":         mustUUID(),
				"entity_type":          "food_item",
				"entity_id":            foodID,
				"op_type":              "UPSERT",
				"base_version":         0,
				"client_updated_at_ms": ts.UnixMilli(),
				"payload": map[string]any{
					"name":              "Avena Sync",
					"brand":             "Hacendado",
					"base_amount_g":     100,
					"default_serving_g": 60,
					"serving_label":     "g",
					"protein_g":         15,
					"carbs_g":           60,
					"fats_g":            7,
					"micronutrients": map[string]any{
						"sugars_g": 1.2,
						"fiber_g":  10.0,
					},
				},
			},
			{
				"operation_id":         mustUUID(),
				"entity_type":          "recipe",
				"entity_id":            recipeID,
				"op_type":              "UPSERT",
				"base_version":         0,
				"client_updated_at_ms": ts.Add(5 * time.Millisecond).UnixMilli(),
				"payload": map[string]any{
					"name":           "Porridge Sync",
					"servings_yield": 1,
					"ingredients": []map[string]any{
						{"id": ingID, "food_id": foodID, "amount_g": 60, "position": 0},
					},
				},
			},
			{
				"operation_id":         mustUUID(),
				"entity_type":          "diary_entry",
				"entity_id":            entryID,
				"op_type":              "UPSERT",
				"base_version":         0,
				"client_updated_at_ms": ts.Add(10 * time.Millisecond).UnixMilli(),
				"payload": map[string]any{
					"diary_date":         "2026-12-01",
					"meal_slot_id":       slotsA[0].ID,
					"food_id":            foodID,
					"item_name_snapshot": "Avena Sync",
					"quantity_g":         60,
					"servings_count":     1,
					"kcal":               217.8,
					"protein_g":          9,
					"carbs_g":            36,
					"fats_g":             4.2,
				},
			},
			{
				"operation_id":         mustUUID(),
				"entity_type":          "water_log",
				"entity_id":            waterID,
				"op_type":              "UPSERT",
				"base_version":         0,
				"client_updated_at_ms": ts.Add(15 * time.Millisecond).UnixMilli(),
				"payload": map[string]any{
					"diary_date":   "2026-12-01",
					"amount_ml":    300,
					"step_used_ml": 300,
				},
			},
		},
	})
	if status != http.StatusOK {
		t.Fatalf("expected 200 on nutrition sync push, got %d: %s", status, string(raw))
	}
	var pushResp sync.PushResponse
	if err := json.Unmarshal(raw, &pushResp); err != nil {
		t.Fatalf("decode pushResp: %v", err)
	}
	for i, res := range pushResp.Results {
		if res.Status != sync.StatusApplied {
			t.Fatalf("op %d expected applied, got %+v", i, res)
		}
	}

	// 2. Explicit null clears brand & sugars_g while preserving fiber_g; invalid negative micro & negative water rejected cleanly
	ts2 := ts.Add(50 * time.Millisecond)
	status, raw = doSyncReq(t, env.router, http.MethodPost, "/api/v1/sync/push", tokA, map[string]any{
		"operations": []map[string]any{
			{
				"operation_id":         mustUUID(),
				"entity_type":          "food_item",
				"entity_id":            foodID,
				"op_type":              "UPSERT",
				"base_version":         1,
				"client_updated_at_ms": ts2.UnixMilli(),
				"payload": map[string]any{
					"name":              "Avena Sync",
					"brand":             nil,
					"base_amount_g":     100,
					"default_serving_g": 60,
					"serving_label":     "g",
					"kcal":              363,
					"protein_g":         15,
					"carbs_g":           60,
					"fats_g":            7,
					"micronutrients": map[string]any{
						"sugars_g": nil,
					},
				},
			},
			{
				"operation_id":         mustUUID(),
				"entity_type":          "food_item",
				"entity_id":            mustUUID(),
				"op_type":              "UPSERT",
				"base_version":         0,
				"client_updated_at_ms": ts2.Add(time.Millisecond).UnixMilli(),
				"payload": map[string]any{
					"name":           "Bad Micro",
					"base_amount_g":  100,
					"serving_label":  "g",
					"kcal":           100,
					"protein_g":      10,
					"carbs_g":        10,
					"fats_g":         2,
					"micronutrients": map[string]any{"fiber_g": -1},
				},
			},
			{
				"operation_id":         mustUUID(),
				"entity_type":          "water_log",
				"entity_id":            mustUUID(),
				"op_type":              "UPSERT",
				"base_version":         0,
				"client_updated_at_ms": ts2.Add(2 * time.Millisecond).UnixMilli(),
				"payload": map[string]any{
					"diary_date":   "2026-12-01",
					"amount_ml":    -500,
					"step_used_ml": 500,
				},
			},
		},
	})
	if status != http.StatusOK {
		t.Fatalf("expected 200 on batch 2, got %d: %s", status, string(raw))
	}
	if err := json.Unmarshal(raw, &pushResp); err != nil {
		t.Fatalf("decode batch 2: %v", err)
	}
	if pushResp.Results[0].Status != sync.StatusApplied || pushResp.Results[0].ServerSnapshot == nil {
		t.Fatalf("expected food null-clear applied, got %+v", pushResp.Results[0])
	}
	if pushResp.Results[0].ServerSnapshot["brand"] != nil {
		t.Fatalf("expected brand cleared to nil, got %v", pushResp.Results[0].ServerSnapshot["brand"])
	}
	microSnap, ok := pushResp.Results[0].ServerSnapshot["micronutrients"].(map[string]any)
	if !ok {
		t.Fatalf("expected micronutrients map in server snapshot, got %T", pushResp.Results[0].ServerSnapshot["micronutrients"])
	}
	if microSnap["sugars_g"] != nil || microSnap["fiber_g"] != 10.0 {
		t.Fatalf("expected sugars_g nil and fiber_g 10 preserved, got %+v", microSnap)
	}
	if pushResp.Results[1].Status != sync.StatusRejected || pushResp.Results[1].ErrorCode == nil || *pushResp.Results[1].ErrorCode != "VALIDATION_ERROR" {
		t.Fatalf("expected VALIDATION_ERROR for negative fiber_g, got %+v", pushResp.Results[1])
	}
	if pushResp.Results[2].Status != sync.StatusRejected || pushResp.Results[2].ErrorCode == nil || *pushResp.Results[2].ErrorCode != "VALIDATION_ERROR" {
		t.Fatalf("expected VALIDATION_ERROR for negative daily water total, got %+v", pushResp.Results[2])
	}

	// 3. Anti-IDOR via /sync/push: User B tries deleting User A's entities & referencing User A's private food/recipe/slot
	ts3 := ts2.Add(50 * time.Millisecond)
	status, raw = doSyncReq(t, env.router, http.MethodPost, "/api/v1/sync/push", tokB, map[string]any{
		"operations": []map[string]any{
			{
				"operation_id":         mustUUID(),
				"entity_type":          "food_item",
				"entity_id":            foodID,
				"op_type":              "DELETE",
				"base_version":         2,
				"client_updated_at_ms": ts3.UnixMilli(),
			},
			{
				"operation_id":         mustUUID(),
				"entity_type":          "recipe",
				"entity_id":            mustUUID(),
				"op_type":              "UPSERT",
				"base_version":         0,
				"client_updated_at_ms": ts3.Add(time.Millisecond).UnixMilli(),
				"payload": map[string]any{
					"name":           "IDOR Recipe",
					"servings_yield": 1,
					"ingredients": []map[string]any{
						{"id": mustUUID(), "food_id": foodID, "amount_g": 50, "position": 0},
					},
				},
			},
			{
				"operation_id":         mustUUID(),
				"entity_type":          "diary_entry",
				"entity_id":            mustUUID(),
				"op_type":              "UPSERT",
				"base_version":         0,
				"client_updated_at_ms": ts3.Add(2 * time.Millisecond).UnixMilli(),
				"payload": map[string]any{
					"diary_date":         "2026-12-01",
					"meal_slot_id":       slotsA[0].ID,
					"recipe_id":          recipeID,
					"item_name_snapshot": "IDOR",
					"quantity_g":         50,
					"kcal":               100,
					"protein_g":          10,
					"carbs_g":            10,
					"fats_g":             2,
				},
			},
			{
				"operation_id":         mustUUID(),
				"entity_type":          "water_log",
				"entity_id":            waterID,
				"op_type":              "DELETE",
				"base_version":         1,
				"client_updated_at_ms": ts3.Add(3 * time.Millisecond).UnixMilli(),
			},
		},
	})
	if status != http.StatusOK {
		t.Fatalf("expected 200 on IDOR batch, got %d: %s", status, string(raw))
	}
	if err := json.Unmarshal(raw, &pushResp); err != nil {
		t.Fatalf("decode IDOR batch: %v", err)
	}
	for i, res := range pushResp.Results {
		if res.Status != sync.StatusRejected || res.ErrorCode == nil || *res.ErrorCode != "FORBIDDEN" {
			t.Fatalf("IDOR op %d expected FORBIDDEN rejection, got %+v", i, res)
		}
	}
}
