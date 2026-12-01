package auth_test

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

	"github.com/go-chi/chi/v5"
	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/Javier0703/iron/backend/internal/modules/auth"
	"github.com/Javier0703/iron/backend/internal/modules/users"
	"github.com/Javier0703/iron/backend/internal/platform/config"
	"github.com/Javier0703/iron/backend/internal/platform/database"
	"github.com/Javier0703/iron/backend/internal/platform/logger"
	"github.com/Javier0703/iron/backend/internal/platform/server"
)

type captureEmailSender struct {
	lastMsg *auth.PasswordResetEmail
}

func (c *captureEmailSender) SendPasswordReset(_ context.Context, msg auth.PasswordResetEmail) error {
	cp := msg
	c.lastMsg = &cp
	return nil
}

type authTestHarness struct {
	pool   *pgxpool.Pool
	router http.Handler
	oauth  *auth.MockOAuthVerifier
	mailer *captureEmailSender
}

func newAuthTestHarness(t *testing.T) *authTestHarness {
	t.Helper()
	pool := database.OpenTestPool(t)
	log := logger.New("error", io.Discard)

	uRepo := users.NewPostgresRepository(pool)
	aRepo := auth.NewPostgresRepository(pool)
	usersSvc := users.NewService(uRepo)

	jwtMgr, err := auth.NewJWTManager("test-jwt-secret-key-at-least-32-bytes-long", "iron-api", 15*time.Minute)
	if err != nil {
		t.Fatalf("new jwt manager: %v", err)
	}
	mockOAuth := auth.NewMockOAuthVerifier()
	mailer := &captureEmailSender{}

	authSvc, err := auth.NewAuthenticator(
		aRepo,
		usersSvc,
		auth.NewArgon2idHasher(),
		jwtMgr,
		mockOAuth,
		mailer,
		auth.ServiceConfig{
			RefreshTTL:       24 * time.Hour,
			PasswordResetTTL: 30 * time.Minute,
		},
	)
	if err != nil {
		t.Fatalf("new auth service: %v", err)
	}

	authHandler := auth.NewHTTPHandler(authSvc, log)
	usersHandler := users.NewHTTPHandler(usersSvc, log)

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
		MountAuth: func(ar chi.Router, authMW func(http.Handler) http.Handler) {
			authHandler.RegisterRoutes(ar, authMW)
		},
		MountUsers: usersHandler.RegisterRoutes,
	})

	return &authTestHarness{
		pool:   pool,
		router: r,
		oauth:  mockOAuth,
		mailer: mailer,
	}
}

func cleanupUser(t *testing.T, pool *pgxpool.Pool, userID uuid.UUID) {
	t.Helper()
	t.Cleanup(func() {
		ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
		defer cancel()
		if _, err := pool.Exec(ctx, `DELETE FROM users WHERE id = $1`, userID); err != nil {
			t.Errorf("cleanup user %s: %v", userID, err)
		}
	})
}

func doJSONReq(t *testing.T, r http.Handler, method, path, bearer string, body any) (int, []byte) {
	t.Helper()
	var bodyReader io.Reader
	if body != nil {
		raw, err := json.Marshal(body)
		if err != nil {
			t.Fatalf("marshal request body: %v", err)
		}
		bodyReader = bytes.NewReader(raw)
	}
	req, err := http.NewRequestWithContext(context.Background(), method, path, bodyReader)
	if err != nil {
		t.Fatalf("new request %s %s: %v", method, path, err)
	}
	if body != nil {
		req.Header.Set("Content-Type", "application/json")
	}
	if bearer != "" {
		req.Header.Set("Authorization", "Bearer "+bearer)
	}
	rec := httptest.NewRecorder()
	r.ServeHTTP(rec, req)
	res := rec.Result()
	defer func() {
		if closeErr := res.Body.Close(); closeErr != nil {
			t.Errorf("close response body: %v", closeErr)
		}
	}()
	data, err := io.ReadAll(res.Body)
	if err != nil {
		t.Fatalf("read response body: %v", err)
	}
	return res.StatusCode, data
}

func TestAuthLifecycleRotationReuseLogoutAndAntiIDOR(t *testing.T) {
	h := newAuthTestHarness(t)
	suffix := strings.ReplaceAll(uuid.NewString(), "-", "")[:10]
	emailA := "auth_a_" + suffix + "@iron.local"
	emailB := "auth_b_" + suffix + "@iron.local"

	// 1. Register User A
	status, raw := doJSONReq(t, h.router, http.MethodPost, "/api/v1/auth/register", "", map[string]any{
		"display_name": "Atleta Uno",
		"email":        emailA,
		"password":     "IronStrong99!",
		"accept_legal": true,
	})
	if status != http.StatusCreated {
		t.Fatalf("expected 201 on register, got %d: %s", status, string(raw))
	}
	var sessA auth.Session
	if err := json.Unmarshal(raw, &sessA); err != nil {
		t.Fatalf("decode register session: %v", err)
	}
	cleanupUser(t, h.pool, sessA.User.ID)
	if sessA.User.Entitlements.PlanTier != "free" {
		t.Fatalf("expected free tier on new user, got %q", sessA.User.Entitlements.PlanTier)
	}

	// 2. Duplicate email must fail with 409
	status, _ = doJSONReq(t, h.router, http.MethodPost, "/api/v1/auth/register", "", map[string]any{
		"display_name": "Dup User",
		"email":        strings.ToUpper(emailA),
		"password":     "IronStrong99!",
		"accept_legal": true,
	})
	if status != http.StatusConflict {
		t.Fatalf("expected 409 on duplicate email, got %d", status)
	}

	// 3. Protected endpoint without JWT returns 401, with JWT returns 200
	status, _ = doJSONReq(t, h.router, http.MethodGet, "/api/v1/users/me", "", nil)
	if status != http.StatusUnauthorized {
		t.Fatalf("expected 401 without bearer token, got %d", status)
	}
	status, _ = doJSONReq(t, h.router, http.MethodGet, "/api/v1/users/me", sessA.AccessToken, nil)
	if status != http.StatusOK {
		t.Fatalf("expected 200 with valid bearer token, got %d", status)
	}

	// 4. Invalid password returns 401; valid login returns 200 with refresh token R1
	status, _ = doJSONReq(t, h.router, http.MethodPost, "/api/v1/auth/login", "", map[string]any{
		"email":    emailA,
		"password": "WrongPassword123",
	})
	if status != http.StatusUnauthorized {
		t.Fatalf("expected 401 on wrong password, got %d", status)
	}

	status, raw = doJSONReq(t, h.router, http.MethodPost, "/api/v1/auth/login", "", map[string]any{
		"email":    emailA,
		"password": "IronStrong99!",
	})
	if status != http.StatusOK {
		t.Fatalf("expected 200 on login, got %d: %s", status, string(raw))
	}
	var loginSess auth.Session
	if err := json.Unmarshal(raw, &loginSess); err != nil {
		t.Fatalf("decode login session: %v", err)
	}
	r1 := loginSess.RefreshToken

	// 5. Rotate R1 -> R2
	status, raw = doJSONReq(t, h.router, http.MethodPost, "/api/v1/auth/refresh", "", map[string]any{
		"refresh_token": r1,
	})
	if status != http.StatusOK {
		t.Fatalf("expected 200 on refresh R1->R2, got %d: %s", status, string(raw))
	}
	var rotSess auth.Session
	if err := json.Unmarshal(raw, &rotSess); err != nil {
		t.Fatalf("decode rotated session: %v", err)
	}
	r2 := rotSess.RefreshToken
	if r2 == r1 {
		t.Fatal("expected rotated refresh token to differ from R1")
	}

	// 6. Replay R1 -> triggers reuse detection (401) AND revokes whole family (so R2 also fails!)
	status, raw = doJSONReq(t, h.router, http.MethodPost, "/api/v1/auth/refresh", "", map[string]any{
		"refresh_token": r1,
	})
	if status != http.StatusUnauthorized || !strings.Contains(string(raw), "TOKEN_REUSE_DETECTED") {
		t.Fatalf("expected 401 TOKEN_REUSE_DETECTED on R1 replay, got %d: %s", status, string(raw))
	}
	status, _ = doJSONReq(t, h.router, http.MethodPost, "/api/v1/auth/refresh", "", map[string]any{
		"refresh_token": r2,
	})
	if status != http.StatusUnauthorized {
		t.Fatalf("expected 401 for R2 after family revocation, got %d", status)
	}

	// 7. Anti-IDOR on /auth/logout: User B cannot revoke User A's refresh token
	status, raw = doJSONReq(t, h.router, http.MethodPost, "/api/v1/auth/register", "", map[string]any{
		"display_name": "Atleta Dos",
		"email":        emailB,
		"password":     "IronStrong99!",
		"accept_legal": true,
	})
	if status != http.StatusCreated {
		t.Fatalf("expected 201 registering user B, got %d: %s", status, string(raw))
	}
	var sessB auth.Session
	if err := json.Unmarshal(raw, &sessB); err != nil {
		t.Fatalf("decode user B session: %v", err)
	}
	cleanupUser(t, h.pool, sessB.User.ID)

	status, _ = doJSONReq(t, h.router, http.MethodPost, "/api/v1/auth/logout", sessB.AccessToken, map[string]any{
		"refresh_token": sessA.RefreshToken,
	})
	if status != http.StatusNoContent {
		t.Fatalf("expected 204 on logout, got %d", status)
	}

	// User A's initial session refresh token must STILL work because User B could not revoke it!
	status, raw = doJSONReq(t, h.router, http.MethodPost, "/api/v1/auth/refresh", "", map[string]any{
		"refresh_token": sessA.RefreshToken,
	})
	if status != http.StatusOK {
		t.Fatalf("expected User A refresh token to remain valid after User B logout attempt, got %d: %s", status, string(raw))
	}
	var sessA2 auth.Session
	if err := json.Unmarshal(raw, &sessA2); err != nil {
		t.Fatalf("decode sessA2: %v", err)
	}

	// 8. User A logs out cleanly -> refresh token is now revoked (401)
	status, _ = doJSONReq(t, h.router, http.MethodPost, "/api/v1/auth/logout", sessA2.AccessToken, map[string]any{
		"refresh_token": sessA2.RefreshToken,
	})
	if status != http.StatusNoContent {
		t.Fatalf("expected 204 on User A logout, got %d", status)
	}
	status, _ = doJSONReq(t, h.router, http.MethodPost, "/api/v1/auth/refresh", "", map[string]any{
		"refresh_token": sessA2.RefreshToken,
	})
	if status != http.StatusUnauthorized {
		t.Fatalf("expected 401 after User A logout, got %d", status)
	}
}

func TestAuthOAuthGoogleAppleAndPasswordResetFlow(t *testing.T) {
	h := newAuthTestHarness(t)
	suffix := strings.ReplaceAll(uuid.NewString(), "-", "")[:10]
	oauthEmail := "oauth_" + suffix + "@iron.local"

	googleToken := "mock-google-id-token-" + suffix + "-valid"
	appleToken := "mock-apple-id-token-" + suffix + "-valid"

	h.oauth.RegisterToken(auth.ProviderGoogle, googleToken, auth.OAuthClaims{
		Subject:       "gsub-" + suffix,
		Email:         oauthEmail,
		EmailVerified: true,
		DisplayName:   "Google Athlete",
	})
	h.oauth.RegisterToken(auth.ProviderApple, appleToken, auth.OAuthClaims{
		Subject:       "asub-" + suffix,
		Email:         oauthEmail,
		EmailVerified: true,
		DisplayName:   "Apple Athlete",
	})

	// 1. Google Sign-In provisions account
	status, raw := doJSONReq(t, h.router, http.MethodPost, "/api/v1/auth/oauth/google", "", map[string]any{
		"id_token": googleToken,
	})
	if status != http.StatusOK {
		t.Fatalf("expected 200 on google oauth, got %d: %s", status, string(raw))
	}
	var gSess auth.Session
	if err := json.Unmarshal(raw, &gSess); err != nil {
		t.Fatalf("decode google session: %v", err)
	}
	cleanupUser(t, h.pool, gSess.User.ID)

	// 2. Apple Sign-In with same verified email links to same user ID!
	status, raw = doJSONReq(t, h.router, http.MethodPost, "/api/v1/auth/oauth/apple", "", map[string]any{
		"id_token": appleToken,
	})
	if status != http.StatusOK {
		t.Fatalf("expected 200 on apple oauth, got %d: %s", status, string(raw))
	}
	var aSess auth.Session
	if err := json.Unmarshal(raw, &aSess); err != nil {
		t.Fatalf("decode apple session: %v", err)
	}
	if aSess.User.ID != gSess.User.ID {
		t.Fatalf("expected Apple OAuth to link to existing verified email user %s, got %s", gSess.User.ID, aSess.User.ID)
	}

	// 3. Invalid OAuth token returns 401
	status, _ = doJSONReq(t, h.router, http.MethodPost, "/api/v1/auth/oauth", "", map[string]any{
		"provider": "google",
		"id_token": "unrecognized-invalid-token-1234567890",
	})
	if status != http.StatusUnauthorized {
		t.Fatalf("expected 401 on invalid oauth token, got %d", status)
	}

	// 4. Forgot password returns 202 for non-existent and existing email
	status, _ = doJSONReq(t, h.router, http.MethodPost, "/api/v1/auth/forgot-password", "", map[string]any{
		"email": "nobody_" + suffix + "@iron.local",
	})
	if status != http.StatusAccepted {
		t.Fatalf("expected 202 for unknown email, got %d", status)
	}
	if h.mailer.lastMsg != nil {
		t.Fatal("expected no email sent for unknown user")
	}

	status, _ = doJSONReq(t, h.router, http.MethodPost, "/api/v1/auth/forgot-password", "", map[string]any{
		"email": oauthEmail,
	})
	if status != http.StatusAccepted {
		t.Fatalf("expected 202 for known email, got %d", status)
	}
	if h.mailer.lastMsg == nil || len(h.mailer.lastMsg.RawToken) < 24 {
		t.Fatal("expected captured password reset token")
	}
	resetTok := h.mailer.lastMsg.RawToken

	// 5. Reset password sets password, revokes existing refresh tokens, and invalidates single-use token
	status, _ = doJSONReq(t, h.router, http.MethodPost, "/api/v1/auth/reset-password", "", map[string]any{
		"token":        resetTok,
		"new_password": "NewIronPassword2026!",
	})
	if status != http.StatusNoContent {
		t.Fatalf("expected 204 on reset-password, got %d", status)
	}

	// Prior refresh token from Apple session must now be revoked
	status, _ = doJSONReq(t, h.router, http.MethodPost, "/api/v1/auth/refresh", "", map[string]any{
		"refresh_token": aSess.RefreshToken,
	})
	if status != http.StatusUnauthorized {
		t.Fatalf("expected 401 for refresh token after password reset, got %d", status)
	}

	// Reusing reset token must fail with 422
	status, _ = doJSONReq(t, h.router, http.MethodPost, "/api/v1/auth/reset-password", "", map[string]any{
		"token":        resetTok,
		"new_password": "AnotherPassword2026!",
	})
	if status != http.StatusUnprocessableEntity {
		t.Fatalf("expected 422 on consumed reset token reuse, got %d", status)
	}

	// Login with new password succeeds
	status, _ = doJSONReq(t, h.router, http.MethodPost, "/api/v1/auth/login", "", map[string]any{
		"email":    oauthEmail,
		"password": "NewIronPassword2026!",
	})
	if status != http.StatusOK {
		t.Fatalf("expected 200 logging in with reset password, got %d", status)
	}

	// Oversized password (>128 chars) on /login must be rejected immediately with 422
	oversizedPassword := strings.Repeat("A", 129)
	status, raw = doJSONReq(t, h.router, http.MethodPost, "/api/v1/auth/login", "", map[string]any{
		"email":    oauthEmail,
		"password": oversizedPassword,
	})
	if status != http.StatusUnprocessableEntity {
		t.Fatalf("expected 422 on oversized password login, got %d: %s", status, string(raw))
	}
}
