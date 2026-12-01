package server_test

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"net/http"
	"net/http/httptest"
	"os"
	"strings"
	"testing"
	"time"

	"github.com/go-chi/chi/v5"
	"github.com/google/uuid"

	"github.com/Javier0703/iron/backend/internal/platform/config"
	"github.com/Javier0703/iron/backend/internal/platform/database"
	"github.com/Javier0703/iron/backend/internal/platform/httpx"
	"github.com/Javier0703/iron/backend/internal/platform/logger"
	"github.com/Javier0703/iron/backend/internal/platform/middleware"
	"github.com/Javier0703/iron/backend/internal/platform/server"
	"github.com/Javier0703/iron/backend/internal/platform/timeutil"
)

type stubPinger struct {
	err error
}

func (s stubPinger) Ping(_ context.Context) error {
	return s.err
}

func baseConfig() config.Config {
	return config.Config{
		AppEnv:             "test",
		AppVersion:         "0.1.0-test",
		HTTPAddr:           ":0",
		DatabaseURL:        "postgres://iron:iron@127.0.0.1:5433/iron?sslmode=disable",
		CORSAllowedOrigins: []string{"https://app.iron.local"},
		RateLimitRPS:       50,
		RateLimitBurst:     5,
		TrustProxyHeaders:  false,
	}
}

func TestHealthEndpointHealthyAndRequestID(t *testing.T) {
	log := logger.New("error", io.Discard)
	r := server.NewRouter(server.RouterDeps{
		Config: baseConfig(),
		Logger: log,
		DB:     stubPinger{err: nil},
	})

	req, err := http.NewRequestWithContext(context.Background(), http.MethodGet, "/api/v1/health", nil)
	if err != nil {
		t.Fatalf("create request: %v", err)
	}
	req.Header.Set("Origin", "https://app.iron.local")

	rec := httptest.NewRecorder()
	r.ServeHTTP(rec, req)

	res := rec.Result()
	defer func() {
		if closeErr := res.Body.Close(); closeErr != nil {
			t.Errorf("close body: %v", closeErr)
		}
	}()

	if res.StatusCode != http.StatusOK {
		t.Fatalf("expected 200 OK, got %d", res.StatusCode)
	}
	if gotReqID := res.Header.Get(middleware.HeaderRequestID); gotReqID == "" {
		t.Fatal("expected generated X-Request-ID header")
	}
	if gotCORS := res.Header.Get("Access-Control-Allow-Origin"); gotCORS != "https://app.iron.local" {
		t.Fatalf("expected CORS origin https://app.iron.local, got %q", gotCORS)
	}

	var status server.HealthStatus
	if err := json.NewDecoder(res.Body).Decode(&status); err != nil {
		t.Fatalf("decode HealthStatus: %v", err)
	}
	if status.Status != "ok" || status.DBStatus != "up" || status.Service != "iron-api" {
		t.Fatalf("unexpected HealthStatus payload: %+v", status)
	}
}

func TestHealthEndpointDatabaseFailureReturns503(t *testing.T) {
	log := logger.New("error", io.Discard)
	r := server.NewRouter(server.RouterDeps{
		Config: baseConfig(),
		Logger: log,
		DB:     stubPinger{err: errors.New("connection refused")},
	})

	req, err := http.NewRequestWithContext(context.Background(), http.MethodGet, "/api/v1/health", nil)
	if err != nil {
		t.Fatalf("create request: %v", err)
	}
	req.Header.Set(middleware.HeaderRequestID, "req_custom_123")

	rec := httptest.NewRecorder()
	r.ServeHTTP(rec, req)

	res := rec.Result()
	defer func() {
		if closeErr := res.Body.Close(); closeErr != nil {
			t.Errorf("close body: %v", closeErr)
		}
	}()

	if res.StatusCode != http.StatusServiceUnavailable {
		t.Fatalf("expected 503 Service Unavailable, got %d", res.StatusCode)
	}

	var errResp httpx.ErrorResponse
	if err := json.NewDecoder(res.Body).Decode(&errResp); err != nil {
		t.Fatalf("decode ErrorResponse: %v", err)
	}
	if errResp.Code != "DATABASE_UNAVAILABLE" || errResp.RequestID != "req_custom_123" {
		t.Fatalf("unexpected error response: %+v", errResp)
	}
}

func TestRateLimiterIgnoresSpoofedXForwardedForByDefault(t *testing.T) {
	cfg := baseConfig()
	cfg.RateLimitRPS = 0.01
	cfg.RateLimitBurst = 2
	cfg.TrustProxyHeaders = false

	r := server.NewRouter(server.RouterDeps{
		Config: cfg,
		Logger: logger.New("error", io.Discard),
		DB:     stubPinger{err: nil},
	})

	for i := 0; i < 3; i++ {
		req, err := http.NewRequestWithContext(context.Background(), http.MethodGet, "/api/v1/health", nil)
		if err != nil {
			t.Fatalf("create request: %v", err)
		}
		req.RemoteAddr = "198.51.100.77:51234"
		// Attacker rotates X-Forwarded-For on every request to attempt rate-limit bypass:
		req.Header.Set("X-Forwarded-For", fmt.Sprintf("203.0.113.%d", i+1))

		rec := httptest.NewRecorder()
		r.ServeHTTP(rec, req)
		res := rec.Result()
		if closeErr := res.Body.Close(); closeErr != nil {
			t.Fatalf("close body: %v", closeErr)
		}

		if i < 2 && res.StatusCode != http.StatusOK {
			t.Fatalf("iteration %d: expected 200, got %d", i, res.StatusCode)
		}
		if i == 2 && res.StatusCode != http.StatusTooManyRequests {
			t.Fatalf("iteration %d: expected 429 despite spoofed X-Forwarded-For, got %d", i, res.StatusCode)
		}
	}
}

func TestRecoveryMiddlewareCatchesPanicsWithoutLeakingStack(t *testing.T) {
	r := chi.NewRouter()
	r.Use(middleware.RequestID)
	r.Use(middleware.Recovery(logger.New("error", io.Discard)))
	r.Get("/boom", func(_ http.ResponseWriter, _ *http.Request) {
		panic("sensitive sql internal failure")
	})

	req, err := http.NewRequestWithContext(context.Background(), http.MethodGet, "/boom", nil)
	if err != nil {
		t.Fatalf("create request: %v", err)
	}
	rec := httptest.NewRecorder()
	r.ServeHTTP(rec, req)

	res := rec.Result()
	defer func() {
		if closeErr := res.Body.Close(); closeErr != nil {
			t.Errorf("close body: %v", closeErr)
		}
	}()

	if res.StatusCode != http.StatusInternalServerError {
		t.Fatalf("expected 500, got %d", res.StatusCode)
	}
	bodyBytes, err := io.ReadAll(res.Body)
	if err != nil {
		t.Fatalf("read body: %v", err)
	}
	if strings.Contains(string(bodyBytes), "sensitive sql internal failure") {
		t.Fatalf("panic details leaked to client: %s", string(bodyBytes))
	}
}

func TestHealthAndMigrationsIntegrationWithPostgres(t *testing.T) {
	dsn := strings.TrimSpace(os.Getenv("TEST_DATABASE_URL"))
	if dsn == "" {
		dsn = strings.TrimSpace(os.Getenv("DATABASE_URL"))
	}
	if dsn == "" {
		t.Skip("skipping live PostgreSQL integration test: TEST_DATABASE_URL / DATABASE_URL not set")
	}

	ctx, cancel := context.WithTimeout(context.Background(), 30*time.Second)
	defer cancel()

	pool, err := database.NewPool(ctx, dsn, database.PoolOptions{MaxConns: 4, MinConns: 1})
	if err != nil {
		t.Fatalf("connect PostgreSQL: %v", err)
	}
	t.Cleanup(pool.Close)

	lockConn, err := pool.Acquire(ctx)
	if err != nil {
		t.Fatalf("acquire exclusive schema lock conn: %v", err)
	}
	if _, err := lockConn.Exec(ctx, `SELECT pg_advisory_lock($1)`, database.AdvisoryLockSchemaID); err != nil {
		lockConn.Release()
		t.Fatalf("acquire exclusive schema lock: %v", err)
	}
	t.Cleanup(func() {
		unlockCtx, unlockCancel := context.WithTimeout(context.Background(), 5*time.Second)
		defer unlockCancel()
		if _, unlockErr := lockConn.Exec(unlockCtx, `SELECT pg_advisory_unlock($1)`, database.AdvisoryLockSchemaID); unlockErr != nil {
			t.Errorf("release exclusive schema lock: %v", unlockErr)
		}
		lockConn.Release()
	})

	// Full reversible migration cycle: up -> down-all (0) -> up
	if err := database.RunMigrations(ctx, pool, "up"); err != nil {
		t.Fatalf("apply goose migrations up (initial): %v", err)
	}
	if err := database.RunMigrations(ctx, pool, "down-all"); err != nil {
		t.Fatalf("rollback goose migrations down-all to 0: %v", err)
	}
	if err := database.RunMigrations(ctx, pool, "up"); err != nil {
		t.Fatalf("re-apply goose migrations up: %v", err)
	}

	// Verify exact millisecond parity (0 ms drift) across Go <-> PostgreSQL TIMESTAMPTZ(3) <-> ISO-8601 <-> epoch_ms
	userID, err := uuid.NewV7()
	if err != nil {
		t.Fatalf("generate UUIDv7: %v", err)
	}
	edgeSubMs := time.Date(2026, 11, 30, 22, 15, 30, 999_850_000, time.UTC)
	truncatedUTC := timeutil.TruncateMillisUTC(edgeSubMs)
	expectedMs := truncatedUTC.UnixMilli()

	_, err = pool.Exec(ctx, `
		INSERT INTO users (id, email, handle, display_name, created_at, updated_at)
		VALUES ($1, $2, $3, $4, $5, $5)
	`, userID, "audit@iron.local", "audit_user", "Audit User", truncatedUTC)
	if err != nil {
		t.Fatalf("insert test user with .999ms timestamp: %v", err)
	}
	t.Cleanup(func() {
		cleanCtx, cleanCancel := context.WithTimeout(context.Background(), 5*time.Second)
		defer cleanCancel()
		if _, cleanErr := pool.Exec(cleanCtx, `DELETE FROM users WHERE id = $1`, userID); cleanErr != nil {
			t.Errorf("cleanup test user: %v", cleanErr)
		}
	})

	var storedUpdatedAt time.Time
	if err := pool.QueryRow(ctx, `SELECT updated_at FROM users WHERE id = $1`, userID).Scan(&storedUpdatedAt); err != nil {
		t.Fatalf("query stored updated_at: %v", err)
	}
	if storedUpdatedAt.UTC().UnixMilli() != expectedMs {
		t.Fatalf("TIMESTAMPTZ(3) subsecond drift: got %d, want %d", storedUpdatedAt.UTC().UnixMilli(), expectedMs)
	}
	if iso := timeutil.FormatCursorISO(storedUpdatedAt); iso != "2026-11-30T22:15:30.999Z" {
		t.Fatalf("unexpected cursor ISO: got %q, want 2026-11-30T22:15:30.999Z", iso)
	}

	r := server.NewRouter(server.RouterDeps{
		Config: baseConfig(),
		Logger: logger.New("error", io.Discard),
		DB:     pool,
	})

	req, err := http.NewRequestWithContext(ctx, http.MethodGet, "/api/v1/health", nil)
	if err != nil {
		t.Fatalf("create request: %v", err)
	}
	rec := httptest.NewRecorder()
	r.ServeHTTP(rec, req)

	res := rec.Result()
	defer func() {
		if closeErr := res.Body.Close(); closeErr != nil {
			t.Errorf("close body: %v", closeErr)
		}
	}()

	if res.StatusCode != http.StatusOK {
		t.Fatalf("expected live /api/v1/health 200 OK, got %d", res.StatusCode)
	}
}
