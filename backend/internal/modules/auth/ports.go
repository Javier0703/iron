package auth

import (
	"context"
	"errors"
	"fmt"
	"time"

	"github.com/google/uuid"

	"github.com/Javier0703/iron/backend/internal/modules/users"
	"github.com/Javier0703/iron/backend/internal/platform/middleware"
)

const (
	// ProviderPassword identifies email + Argon2id password identities.
	ProviderPassword = "password"
	// ProviderGoogle identifies Google Sign-In OAuth identities.
	ProviderGoogle = "google"
	// ProviderApple identifies Apple Sign-In OAuth identities.
	ProviderApple = "apple"
)

var (
	// ErrInvalidCredentials indicates an unknown email or mismatched password.
	ErrInvalidCredentials = errors.New("invalid email or password")
	// ErrEmailAlreadyExists indicates an account with the email already exists.
	ErrEmailAlreadyExists = errors.New("email already registered")
	// ErrTokenInvalid indicates an invalid, expired, or revoked refresh token.
	ErrTokenInvalid = errors.New("invalid or expired token")
	// ErrTokenReuseDetected indicates a previously rotated refresh token was replayed and the token family was revoked.
	ErrTokenReuseDetected = errors.New("refresh token reuse detected")
	// ErrResetTokenInvalid indicates a password reset token is invalid, expired, or already consumed.
	ErrResetTokenInvalid = errors.New("invalid or expired password reset token")
	// ErrOAuthFailed indicates OAuth ID token verification failed.
	ErrOAuthFailed = errors.New("oauth verification failed")
	// ErrValidation indicates domain validation failed for an auth request.
	ErrValidation = errors.New("auth validation error")
)

// ValidationError carries a human-readable validation message and optional field metadata.
type ValidationError struct {
	Message string
	Details map[string]any
}

// Error implements error.
func (e *ValidationError) Error() string {
	return e.Message
}

// Unwrap allows errors.Is(err, ErrValidation).
func (e *ValidationError) Unwrap() error {
	return ErrValidation
}

func newValidationError(msg string, details map[string]any) error {
	return fmt.Errorf("%w: %w", ErrValidation, &ValidationError{Message: msg, Details: details})
}

// IdentityRecord represents a verified user authentication credential.
type IdentityRecord struct {
	ID              uuid.UUID
	UserID          uuid.UUID
	Provider        string
	ProviderSubject string
	PasswordHash    *string
}

// RefreshTokenRecord represents a persisted refresh token row.
type RefreshTokenRecord struct {
	ID           uuid.UUID
	UserID       uuid.UUID
	FamilyID     uuid.UUID
	TokenHash    string
	ExpiresAt    time.Time
	RevokedAt    *time.Time
	ReplacedByID *uuid.UUID
	UserAgent    *string
	IPAddress    *string
	CreatedAt    time.Time
}

// PasswordResetRecord represents a persisted single-use password reset token.
type PasswordResetRecord struct {
	ID         uuid.UUID
	UserID     uuid.UUID
	TokenHash  string
	ExpiresAt  time.Time
	ConsumedAt *time.Time
	CreatedAt  time.Time
}

// Service defines the public cross-module contract of the auth module.
type Service interface {
	FindIdentity(ctx context.Context, provider, subject string) (IdentityRecord, error)
}

// UserProvisioner bridges account creation and lookup into the users module.
type UserProvisioner interface {
	ProvisionUser(ctx context.Context, input users.ProvisionUserInput) (users.UserProfile, error)
	GetProfile(ctx context.Context, userID uuid.UUID) (users.UserProfile, error)
	FindUserIDByEmail(ctx context.Context, email string) (uuid.UUID, error)
}

// PasswordHasher hashes and verifies plaintext passwords.
type PasswordHasher interface {
	Hash(password string) (string, error)
	Verify(password, encoded string) (bool, error)
}

// TokenManager issues and verifies JWT access tokens.
type TokenManager interface {
	IssueAccessToken(userID uuid.UUID, now time.Time) (token string, expiresAt time.Time, err error)
	VerifyAccessToken(tokenStr string) (middleware.AccessClaims, error)
}

// OAuthClaims holds verified identity attributes extracted from an Apple or Google ID token.
type OAuthClaims struct {
	Provider      string
	Subject       string
	Email         string
	EmailVerified bool
	DisplayName   string
}

// OAuthVerifier verifies third-party OAuth ID tokens (real JWKS in prod, mockable in tests/CI).
type OAuthVerifier interface {
	VerifyIDToken(ctx context.Context, provider, idToken string) (OAuthClaims, error)
}

// PasswordResetEmail describes a password recovery email dispatch payload.
type PasswordResetEmail struct {
	ToEmail   string
	UserID    uuid.UUID
	RawToken  string
	ExpiresAt time.Time
}

// EmailSender abstracts transactional email delivery (SMTP/provider in prod, slog in dev/CI).
type EmailSender interface {
	SendPasswordReset(ctx context.Context, msg PasswordResetEmail) error
}

// Session matches #/components/schemas/AuthSessionResponse in /contracts/openapi.yaml.
type Session struct {
	AccessToken  string            `json:"access_token"`
	RefreshToken string            `json:"refresh_token"`
	ExpiresAtMs  int64             `json:"expires_at_ms"`
	User         users.UserProfile `json:"user"`
}
