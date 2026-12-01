package auth

import (
	"context"
	"errors"
	"fmt"
	"net/mail"
	"strings"
	"time"
	"unicode/utf8"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/Javier0703/iron/backend/internal/modules/users"
	"github.com/Javier0703/iron/backend/internal/platform/database"
	"github.com/Javier0703/iron/backend/internal/platform/timeutil"
)

// RepositoryPort abstracts PostgreSQL persistence for the auth service.
type RepositoryPort interface {
	Pool() *pgxpool.Pool
	FindIdentity(ctx context.Context, provider, subject string) (IdentityRecord, error)
	FindIdentityByUserAndProvider(ctx context.Context, userID uuid.UUID, provider string) (IdentityRecord, error)
	InsertIdentity(ctx context.Context, id, userID uuid.UUID, provider, subject string, passwordHash *string, now time.Time) (IdentityRecord, error)
	UpdatePasswordHash(ctx context.Context, userID uuid.UUID, passwordHash string, now time.Time) (int64, error)
	InsertRefreshToken(ctx context.Context, rec RefreshTokenRecord, now time.Time) (RefreshTokenRecord, error)
	GetRefreshTokenByHash(ctx context.Context, tokenHash string) (RefreshTokenRecord, error)
	MarkRefreshTokenRotated(ctx context.Context, id, replacedByID uuid.UUID, revokedAt time.Time) (int64, error)
	RevokeRefreshTokenFamily(ctx context.Context, familyID uuid.UUID, revokedAt time.Time) error
	RevokeAllUserRefreshTokens(ctx context.Context, userID uuid.UUID, revokedAt time.Time) error
	InvalidateUserPasswordResetTokens(ctx context.Context, userID uuid.UUID, now time.Time) error
	InsertPasswordResetToken(ctx context.Context, id, userID uuid.UUID, tokenHash string, expiresAt, now time.Time) (PasswordResetRecord, error)
	GetPasswordResetTokenByHash(ctx context.Context, tokenHash string) (PasswordResetRecord, error)
	ConsumePasswordResetToken(ctx context.Context, id uuid.UUID, now time.Time) (int64, error)
}

// ServiceConfig tunes token lifetimes for the auth service.
type ServiceConfig struct {
	RefreshTTL       time.Duration
	PasswordResetTTL time.Duration
}

// Authenticator implements registration, login, rotating refresh tokens, OAuth2, and password recovery.
type Authenticator struct {
	repo      RepositoryPort
	users     UserProvisioner
	hasher    PasswordHasher
	tokens    TokenManager
	oauth     OAuthVerifier
	mailer    EmailSender
	cfg       ServiceConfig
	dummyHash string
	now       func() time.Time
}

// NewAuthenticator constructs an Authenticator with its injected ports.
func NewAuthenticator(
	repo RepositoryPort,
	usersPort UserProvisioner,
	hasher PasswordHasher,
	tokens TokenManager,
	oauth OAuthVerifier,
	mailer EmailSender,
	cfg ServiceConfig,
) (*Authenticator, error) {
	if cfg.RefreshTTL <= 0 {
		cfg.RefreshTTL = 30 * 24 * time.Hour
	}
	if cfg.PasswordResetTTL <= 0 {
		cfg.PasswordResetTTL = 30 * time.Minute
	}
	dummy, err := hasher.Hash("iron-constant-time-dummy-password")
	if err != nil {
		return nil, fmt.Errorf("auth.NewAuthenticator dummy hash: %w", err)
	}
	return &Authenticator{
		repo:      repo,
		users:     usersPort,
		hasher:    hasher,
		tokens:    tokens,
		oauth:     oauth,
		mailer:    mailer,
		cfg:       cfg,
		dummyHash: dummy,
		now:       timeutil.NowUTC,
	}, nil
}

// FindIdentity exposes identity lookup satisfying the auth.Service port.
func (s *Authenticator) FindIdentity(ctx context.Context, provider, subject string) (IdentityRecord, error) {
	return s.repo.FindIdentity(ctx, provider, subject)
}

// Register creates a new email/password account and issues an initial JWT + refresh token pair.
func (s *Authenticator) Register(ctx context.Context, displayName, rawEmail, password string, acceptLegal bool, userAgent, ip string) (Session, error) {
	name := strings.TrimSpace(displayName)
	if n := utf8.RuneCountInString(name); n < 2 || n > 60 {
		return Session{}, newValidationError("display_name must be between 2 and 60 characters", map[string]any{"field": "display_name"})
	}
	email, err := normalizeEmail(rawEmail)
	if err != nil {
		return Session{}, err
	}
	if err := validatePassword(password, "password"); err != nil {
		return Session{}, err
	}
	if !acceptLegal {
		return Session{}, newValidationError("accept_legal must be true", map[string]any{"field": "accept_legal"})
	}

	pwHash, err := s.hasher.Hash(password)
	if err != nil {
		return Session{}, fmt.Errorf("auth.Register hash: %w", err)
	}

	var session Session
	err = database.RunInTx(ctx, s.repo.Pool(), func(txCtx context.Context) error {
		now := timeutil.TruncateMillisUTC(s.now())
		userID, idErr := uuid.NewV7()
		if idErr != nil {
			return idErr
		}

		profile, provErr := s.users.ProvisionUser(txCtx, users.ProvisionUserInput{
			ID:          userID,
			Email:       email,
			DisplayName: name,
		})
		if provErr != nil {
			if errors.Is(provErr, users.ErrEmailTaken) {
				return ErrEmailAlreadyExists
			}
			return provErr
		}

		identID, idErr := uuid.NewV7()
		if idErr != nil {
			return idErr
		}
		if _, insErr := s.repo.InsertIdentity(txCtx, identID, profile.ID, ProviderPassword, email, &pwHash, now); insErr != nil {
			return insErr
		}

		var sessErr error
		session, sessErr = s.issueSession(txCtx, profile, uuid.Nil, userAgent, ip, now)
		return sessErr
	})
	if err != nil {
		return Session{}, err
	}
	return session, nil
}

// Login authenticates an email/password account and issues a JWT + refresh token pair.
func (s *Authenticator) Login(ctx context.Context, rawEmail, password, userAgent, ip string) (Session, error) {
	email, err := normalizeEmail(rawEmail)
	if err != nil {
		return Session{}, err
	}
	if password == "" {
		return Session{}, newValidationError("password is required", map[string]any{"field": "password"})
	}
	if utf8.RuneCountInString(password) > 128 {
		return Session{}, newValidationError("password must be at most 128 characters", map[string]any{"field": "password"})
	}

	ident, err := s.repo.FindIdentity(ctx, ProviderPassword, email)
	if err != nil {
		if errors.Is(err, ErrInvalidCredentials) {
			if _, verErr := s.hasher.Verify(password, s.dummyHash); verErr != nil {
				return Session{}, fmt.Errorf("auth.Login dummy verify: %w", verErr)
			}
			return Session{}, ErrInvalidCredentials
		}
		return Session{}, err
	}
	if ident.PasswordHash == nil {
		if _, verErr := s.hasher.Verify(password, s.dummyHash); verErr != nil {
			return Session{}, fmt.Errorf("auth.Login dummy verify: %w", verErr)
		}
		return Session{}, ErrInvalidCredentials
	}

	ok, err := s.hasher.Verify(password, *ident.PasswordHash)
	if err != nil || !ok {
		return Session{}, ErrInvalidCredentials
	}

	profile, err := s.users.GetProfile(ctx, ident.UserID)
	if err != nil {
		if errors.Is(err, users.ErrNotFound) {
			return Session{}, ErrInvalidCredentials
		}
		return Session{}, err
	}

	now := timeutil.TruncateMillisUTC(s.now())
	var session Session
	err = database.RunInTx(ctx, s.repo.Pool(), func(txCtx context.Context) error {
		var sessErr error
		session, sessErr = s.issueSession(txCtx, profile, uuid.Nil, userAgent, ip, now)
		return sessErr
	})
	if err != nil {
		return Session{}, err
	}
	return session, nil
}

// Refresh rotates a refresh token and revokes the entire token family if replay/reuse is detected.
func (s *Authenticator) Refresh(ctx context.Context, rawRefreshToken, userAgent, ip string) (Session, error) {
	trimmed := strings.TrimSpace(rawRefreshToken)
	if len(trimmed) < 32 {
		return Session{}, ErrTokenInvalid
	}
	digest := HashToken(trimmed)
	now := timeutil.TruncateMillisUTC(s.now())

	existing, err := s.repo.GetRefreshTokenByHash(ctx, digest)
	if err != nil {
		return Session{}, err
	}

	// Reuse detection: any previously revoked or replaced token immediately revokes the whole family.
	if existing.RevokedAt != nil || existing.ReplacedByID != nil {
		if revErr := s.repo.RevokeRefreshTokenFamily(ctx, existing.FamilyID, now); revErr != nil {
			return Session{}, revErr
		}
		return Session{}, ErrTokenReuseDetected
	}

	if !existing.ExpiresAt.After(now) {
		if revErr := s.repo.RevokeRefreshTokenFamily(ctx, existing.FamilyID, now); revErr != nil {
			return Session{}, revErr
		}
		return Session{}, ErrTokenInvalid
	}

	profile, err := s.users.GetProfile(ctx, existing.UserID)
	if err != nil {
		if errors.Is(err, users.ErrNotFound) {
			return Session{}, ErrTokenInvalid
		}
		return Session{}, err
	}

	var session Session
	var raceReuseDetected bool
	err = database.RunInTx(ctx, s.repo.Pool(), func(txCtx context.Context) error {
		newTokenID, idErr := uuid.NewV7()
		if idErr != nil {
			return idErr
		}
		rawNew, newHash, tokErr := GenerateOpaqueToken(32)
		if tokErr != nil {
			return tokErr
		}
		if _, insErr := s.repo.InsertRefreshToken(txCtx, RefreshTokenRecord{
			ID:        newTokenID,
			UserID:    existing.UserID,
			FamilyID:  existing.FamilyID,
			TokenHash: newHash,
			ExpiresAt: timeutil.TruncateMillisUTC(now.Add(s.cfg.RefreshTTL)),
			UserAgent: nonEmptyPtr(userAgent),
			IPAddress: nonEmptyPtr(ip),
		}, now); insErr != nil {
			return insErr
		}

		rotated, rotErr := s.repo.MarkRefreshTokenRotated(txCtx, existing.ID, newTokenID, now)
		if rotErr != nil {
			return rotErr
		}
		if rotated == 0 {
			raceReuseDetected = true
			return ErrTokenReuseDetected
		}

		accessTok, exp, jwtErr := s.tokens.IssueAccessToken(profile.ID, now)
		if jwtErr != nil {
			return jwtErr
		}

		session = Session{
			AccessToken:  accessTok,
			RefreshToken: rawNew,
			ExpiresAtMs:  timeutil.ToUnixMilli(exp),
			User:         profile,
		}
		return nil
	})
	if raceReuseDetected {
		// Commit family revocation outside the rolled-back tx!
		if revErr := s.repo.RevokeRefreshTokenFamily(ctx, existing.FamilyID, now); revErr != nil {
			return Session{}, errors.Join(ErrTokenReuseDetected, revErr)
		}
		return Session{}, ErrTokenReuseDetected
	}
	if err != nil {
		return Session{}, err
	}
	return session, nil
}

// Logout revokes the specified refresh token family (only if owned by authUserID) or all sessions of authUserID.
func (s *Authenticator) Logout(ctx context.Context, authUserID uuid.UUID, rawRefreshToken string) error {
	now := timeutil.TruncateMillisUTC(s.now())
	trimmed := strings.TrimSpace(rawRefreshToken)
	if trimmed == "" {
		return s.repo.RevokeAllUserRefreshTokens(ctx, authUserID, now)
	}

	rec, err := s.repo.GetRefreshTokenByHash(ctx, HashToken(trimmed))
	if err != nil {
		if errors.Is(err, ErrTokenInvalid) {
			return nil
		}
		return err
	}
	// Anti-IDOR: never revoke a token family owned by another user.
	if rec.UserID != authUserID {
		return nil
	}
	return s.repo.RevokeRefreshTokenFamily(ctx, rec.FamilyID, now)
}

// OAuthSignIn verifies an Apple or Google ID token and provisions or signs into the linked account.
func (s *Authenticator) OAuthSignIn(ctx context.Context, provider, idToken string, displayName *string, userAgent, ip string) (Session, error) {
	if provider != ProviderGoogle && provider != ProviderApple {
		return Session{}, newValidationError("provider must be google or apple", map[string]any{"field": "provider"})
	}
	if len(strings.TrimSpace(idToken)) < 20 {
		return Session{}, newValidationError("id_token must be at least 20 characters", map[string]any{"field": "id_token"})
	}
	if s.oauth == nil {
		return Session{}, ErrOAuthFailed
	}

	claims, err := s.oauth.VerifyIDToken(ctx, provider, idToken)
	if err != nil {
		return Session{}, ErrOAuthFailed
	}
	if strings.TrimSpace(claims.Subject) == "" {
		return Session{}, ErrOAuthFailed
	}

	now := timeutil.TruncateMillisUTC(s.now())
	var session Session
	err = database.RunInTx(ctx, s.repo.Pool(), func(txCtx context.Context) error {
		ident, findErr := s.repo.FindIdentity(txCtx, provider, claims.Subject)
		var profile users.UserProfile

		if findErr == nil {
			var getErr error
			profile, getErr = s.users.GetProfile(txCtx, ident.UserID)
			if getErr != nil {
				return getErr
			}
		} else if errors.Is(findErr, ErrInvalidCredentials) {
			email := strings.ToLower(strings.TrimSpace(claims.Email))
			if email == "" {
				email = fmt.Sprintf("%s_%s@oauth.iron.local", provider, sanitizeSubjectForEmail(claims.Subject))
			}

			var existingUserID uuid.UUID
			if claims.EmailVerified && claims.Email != "" {
				uid, lookupErr := s.users.FindUserIDByEmail(txCtx, email)
				if lookupErr == nil {
					existingUserID = uid
				} else if !errors.Is(lookupErr, users.ErrNotFound) {
					return lookupErr
				}
			}

			if existingUserID != uuid.Nil {
				var getErr error
				profile, getErr = s.users.GetProfile(txCtx, existingUserID)
				if getErr != nil {
					return getErr
				}
			} else {
				chosenName := claims.DisplayName
				if displayName != nil && strings.TrimSpace(*displayName) != "" {
					chosenName = strings.TrimSpace(*displayName)
				}
				if utf8.RuneCountInString(chosenName) < 2 {
					chosenName = "Atleta IRON"
				}
				uid, idErr := uuid.NewV7()
				if idErr != nil {
					return idErr
				}
				var provErr error
				profile, provErr = s.users.ProvisionUser(txCtx, users.ProvisionUserInput{
					ID:          uid,
					Email:       email,
					DisplayName: chosenName,
				})
				if provErr != nil {
					return provErr
				}
			}

			identID, idErr := uuid.NewV7()
			if idErr != nil {
				return idErr
			}
			if _, insErr := s.repo.InsertIdentity(txCtx, identID, profile.ID, provider, claims.Subject, nil, now); insErr != nil {
				return insErr
			}
		} else {
			return findErr
		}

		var sessErr error
		session, sessErr = s.issueSession(txCtx, profile, uuid.Nil, userAgent, ip, now)
		return sessErr
	})
	if err != nil {
		return Session{}, err
	}
	return session, nil
}

// ForgotPassword persists a single-use password reset token and dispatches an email if the account exists.
func (s *Authenticator) ForgotPassword(ctx context.Context, rawEmail string) error {
	email, err := normalizeEmail(rawEmail)
	if err != nil {
		return err
	}

	userID, err := s.users.FindUserIDByEmail(ctx, email)
	if err != nil {
		if errors.Is(err, users.ErrNotFound) {
			return nil
		}
		return err
	}

	rawToken, tokenHash, err := GenerateOpaqueToken(32)
	if err != nil {
		return err
	}
	now := timeutil.TruncateMillisUTC(s.now())
	expiresAt := timeutil.TruncateMillisUTC(now.Add(s.cfg.PasswordResetTTL))

	err = database.RunInTx(ctx, s.repo.Pool(), func(txCtx context.Context) error {
		if invErr := s.repo.InvalidateUserPasswordResetTokens(txCtx, userID, now); invErr != nil {
			return invErr
		}
		tokID, idErr := uuid.NewV7()
		if idErr != nil {
			return idErr
		}
		if _, insErr := s.repo.InsertPasswordResetToken(txCtx, tokID, userID, tokenHash, expiresAt, now); insErr != nil {
			return insErr
		}
		return nil
	})
	if err != nil {
		return err
	}

	if s.mailer != nil {
		if mailErr := s.mailer.SendPasswordReset(ctx, PasswordResetEmail{
			ToEmail:   email,
			UserID:    userID,
			RawToken:  rawToken,
			ExpiresAt: expiresAt,
		}); mailErr != nil {
			return mailErr
		}
	}
	return nil
}

// ResetPassword validates a single-use reset token, updates the Argon2id password, and revokes all refresh tokens.
func (s *Authenticator) ResetPassword(ctx context.Context, rawToken, newPassword string) error {
	trimmed := strings.TrimSpace(rawToken)
	if len(trimmed) < 24 {
		return ErrResetTokenInvalid
	}
	if err := validatePassword(newPassword, "new_password"); err != nil {
		return err
	}

	pwHash, err := s.hasher.Hash(newPassword)
	if err != nil {
		return fmt.Errorf("auth.ResetPassword hash: %w", err)
	}

	now := timeutil.TruncateMillisUTC(s.now())
	tokenHash := HashToken(trimmed)

	return database.RunInTx(ctx, s.repo.Pool(), func(txCtx context.Context) error {
		rec, err := s.repo.GetPasswordResetTokenByHash(txCtx, tokenHash)
		if err != nil {
			return err
		}
		if rec.ConsumedAt != nil || !rec.ExpiresAt.After(now) {
			return ErrResetTokenInvalid
		}

		consumed, err := s.repo.ConsumePasswordResetToken(txCtx, rec.ID, now)
		if err != nil {
			return err
		}
		if consumed == 0 {
			return ErrResetTokenInvalid
		}

		updated, err := s.repo.UpdatePasswordHash(txCtx, rec.UserID, pwHash, now)
		if err != nil {
			return err
		}
		if updated == 0 {
			profile, profErr := s.users.GetProfile(txCtx, rec.UserID)
			if profErr != nil {
				return profErr
			}
			identID, idErr := uuid.NewV7()
			if idErr != nil {
				return idErr
			}
			if _, insErr := s.repo.InsertIdentity(txCtx, identID, rec.UserID, ProviderPassword, strings.ToLower(profile.Email), &pwHash, now); insErr != nil {
				return insErr
			}
		}

		return s.repo.RevokeAllUserRefreshTokens(txCtx, rec.UserID, now)
	})
}

func (s *Authenticator) issueSession(ctx context.Context, profile users.UserProfile, familyID uuid.UUID, userAgent, ip string, now time.Time) (Session, error) {
	if familyID == uuid.Nil {
		var err error
		familyID, err = uuid.NewV7()
		if err != nil {
			return Session{}, err
		}
	}
	tokenID, err := uuid.NewV7()
	if err != nil {
		return Session{}, err
	}
	rawRefresh, refreshHash, err := GenerateOpaqueToken(32)
	if err != nil {
		return Session{}, err
	}

	if _, err := s.repo.InsertRefreshToken(ctx, RefreshTokenRecord{
		ID:        tokenID,
		UserID:    profile.ID,
		FamilyID:  familyID,
		TokenHash: refreshHash,
		ExpiresAt: timeutil.TruncateMillisUTC(now.Add(s.cfg.RefreshTTL)),
		UserAgent: nonEmptyPtr(userAgent),
		IPAddress: nonEmptyPtr(ip),
	}, now); err != nil {
		return Session{}, err
	}

	accessToken, expiresAt, err := s.tokens.IssueAccessToken(profile.ID, now)
	if err != nil {
		return Session{}, err
	}

	return Session{
		AccessToken:  accessToken,
		RefreshToken: rawRefresh,
		ExpiresAtMs:  timeutil.ToUnixMilli(expiresAt),
		User:         profile,
	}, nil
}

func normalizeEmail(raw string) (string, error) {
	trimmed := strings.TrimSpace(raw)
	if len(trimmed) == 0 || len(trimmed) > 254 {
		return "", newValidationError("email must be between 1 and 254 characters", map[string]any{"field": "email"})
	}
	parsed, err := mail.ParseAddress(trimmed)
	if err != nil || !strings.Contains(parsed.Address, "@") {
		return "", newValidationError("invalid email format", map[string]any{"field": "email"})
	}
	return strings.ToLower(strings.TrimSpace(parsed.Address)), nil
}

func validatePassword(password, field string) error {
	n := utf8.RuneCountInString(password)
	if n < 8 || n > 128 {
		return newValidationError(field+" must be between 8 and 128 characters", map[string]any{"field": field})
	}
	return nil
}

func nonEmptyPtr(s string) *string {
	trimmed := strings.TrimSpace(s)
	if trimmed == "" {
		return nil
	}
	return &trimmed
}

func sanitizeSubjectForEmail(sub string) string {
	var b strings.Builder
	for _, ch := range strings.ToLower(sub) {
		if (ch >= 'a' && ch <= 'z') || (ch >= '0' && ch <= '9') {
			b.WriteRune(ch)
		}
		if b.Len() >= 24 {
			break
		}
	}
	if b.Len() == 0 {
		return "user"
	}
	return b.String()
}
