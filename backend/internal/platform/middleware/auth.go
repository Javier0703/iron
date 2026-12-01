package middleware

import (
	"context"
	"log/slog"
	"net/http"
	"strings"
	"time"

	"github.com/google/uuid"

	"github.com/Javier0703/iron/backend/internal/platform/httpx"
)

type authUserIDKey struct{}

// AccessClaims carries verified subject and token metadata extracted from a JWT access token.
type AccessClaims struct {
	UserID    uuid.UUID
	TokenID   uuid.UUID
	ExpiresAt time.Time
}

// AccessTokenVerifier verifies bearer JWT access tokens without coupling middleware to auth internals.
type AccessTokenVerifier interface {
	VerifyAccessToken(token string) (AccessClaims, error)
}

// Authenticate validates the Bearer JWT access token and injects the verified user_id into the request context.
func Authenticate(verifier AccessTokenVerifier, log *slog.Logger) func(http.Handler) http.Handler {
	return func(next http.Handler) http.Handler {
		return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
			reqID := GetRequestID(r.Context())
			if verifier == nil {
				httpx.WriteError(w, log, http.StatusUnauthorized, "UNAUTHORIZED", "Authentication verifier unavailable.", reqID, nil)
				return
			}

			authHeader := strings.TrimSpace(r.Header.Get("Authorization"))
			if len(authHeader) < 8 || !strings.EqualFold(authHeader[:7], "Bearer ") {
				httpx.WriteError(w, log, http.StatusUnauthorized, "UNAUTHORIZED", "Missing or invalid Bearer token.", reqID, nil)
				return
			}

			token := strings.TrimSpace(authHeader[7:])
			if token == "" {
				httpx.WriteError(w, log, http.StatusUnauthorized, "UNAUTHORIZED", "Missing Bearer token.", reqID, nil)
				return
			}

			claims, err := verifier.VerifyAccessToken(token)
			if err != nil || claims.UserID == uuid.Nil {
				httpx.WriteError(w, log, http.StatusUnauthorized, "UNAUTHORIZED", "Invalid or expired access token.", reqID, nil)
				return
			}

			next.ServeHTTP(w, r.WithContext(WithAuthUserID(r.Context(), claims.UserID)))
		})
	}
}

// WithAuthUserID stores an authenticated user UUID in ctx.
func WithAuthUserID(ctx context.Context, userID uuid.UUID) context.Context {
	return context.WithValue(ctx, authUserIDKey{}, userID)
}

// GetAuthUserID extracts the verified authenticated user UUID from ctx.
func GetAuthUserID(ctx context.Context) (uuid.UUID, bool) {
	if ctx == nil {
		return uuid.Nil, false
	}
	id, ok := ctx.Value(authUserIDKey{}).(uuid.UUID)
	return id, ok && id != uuid.Nil
}
