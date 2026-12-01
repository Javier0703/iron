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
