package auth

import (
	"context"
	"errors"
	"fmt"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/Javier0703/iron/backend/internal/modules/auth/internal/db"
	"github.com/Javier0703/iron/backend/internal/modules/auth/internal/repo"
	"github.com/Javier0703/iron/backend/internal/platform/database"
	"github.com/Javier0703/iron/backend/internal/platform/timeutil"
)

// PostgresRepository implements RepositoryPort using PostgreSQL and sqlc.
type PostgresRepository struct {
	store *repo.Store
}

// NewPostgresRepository constructs an auth PostgresRepository backed by pgx/v5 and sqlc.
func NewPostgresRepository(pool *pgxpool.Pool) *PostgresRepository {
	return &PostgresRepository{store: repo.NewStore(pool)}
}

// Pool returns the underlying pgxpool.Pool for transaction management.
func (r *PostgresRepository) Pool() *pgxpool.Pool {
	return r.store.Pool()
}

// FindIdentity looks up an auth identity by provider and subject.
func (r *PostgresRepository) FindIdentity(ctx context.Context, provider, subject string) (IdentityRecord, error) {
	row, err := r.store.Queries(ctx).GetAuthIdentityByProvider(ctx, db.GetAuthIdentityByProviderParams{
		Provider:        provider,
		ProviderSubject: subject,
	})
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return IdentityRecord{}, ErrInvalidCredentials
		}
		return IdentityRecord{}, fmt.Errorf("auth.FindIdentity: %w", err)
	}
	return IdentityRecord{
		ID:              row.ID,
		UserID:          row.UserID,
		Provider:        row.Provider,
		ProviderSubject: row.ProviderSubject,
		PasswordHash:    database.TextToPtr(row.PasswordHash),
	}, nil
}

// FindIdentityByUserAndProvider looks up a user's identity for a specific provider.
func (r *PostgresRepository) FindIdentityByUserAndProvider(ctx context.Context, userID uuid.UUID, provider string) (IdentityRecord, error) {
	row, err := r.store.Queries(ctx).GetAuthIdentityByUserAndProvider(ctx, db.GetAuthIdentityByUserAndProviderParams{
		UserID:   userID,
		Provider: provider,
	})
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return IdentityRecord{}, ErrInvalidCredentials
		}
		return IdentityRecord{}, fmt.Errorf("auth.FindIdentityByUserAndProvider: %w", err)
	}
	return IdentityRecord{
		ID:              row.ID,
		UserID:          row.UserID,
		Provider:        row.Provider,
		ProviderSubject: row.ProviderSubject,
		PasswordHash:    database.TextToPtr(row.PasswordHash),
	}, nil
}

// InsertIdentity creates a new auth identity record.
func (r *PostgresRepository) InsertIdentity(ctx context.Context, id, userID uuid.UUID, provider, subject string, passwordHash *string, now time.Time) (IdentityRecord, error) {
	row, err := r.store.Queries(ctx).InsertAuthIdentity(ctx, db.InsertAuthIdentityParams{
		ID:              id,
		UserID:          userID,
		Provider:        provider,
		ProviderSubject: subject,
		PasswordHash:    database.TextFromPtr(passwordHash),
		NowTs:           database.TimestamptzFromTime(now),
	})
	if err != nil {
		if _, ok := database.IsUniqueViolation(err); ok {
			return IdentityRecord{}, ErrEmailAlreadyExists
		}
		return IdentityRecord{}, fmt.Errorf("auth.InsertIdentity: %w", err)
	}
	return IdentityRecord{
		ID:              row.ID,
		UserID:          row.UserID,
		Provider:        row.Provider,
		ProviderSubject: row.ProviderSubject,
		PasswordHash:    database.TextToPtr(row.PasswordHash),
	}, nil
}

// UpdatePasswordHash updates the user's password identity hash and returns rows updated.
func (r *PostgresRepository) UpdatePasswordHash(ctx context.Context, userID uuid.UUID, passwordHash string, now time.Time) (int64, error) {
	n, err := r.store.Queries(ctx).UpdatePasswordHashByUser(ctx, db.UpdatePasswordHashByUserParams{
		UserID:       userID,
		PasswordHash: database.TextFromPtr(&passwordHash),
		NowTs:        database.TimestamptzFromTime(now),
	})
	if err != nil {
		return 0, fmt.Errorf("auth.UpdatePasswordHash: %w", err)
	}
	return n, nil
}

// InsertRefreshToken stores a hashed refresh token in refresh_tokens.
func (r *PostgresRepository) InsertRefreshToken(ctx context.Context, rec RefreshTokenRecord, now time.Time) (RefreshTokenRecord, error) {
	row, err := r.store.Queries(ctx).InsertRefreshToken(ctx, db.InsertRefreshTokenParams{
		ID:        rec.ID,
		UserID:    rec.UserID,
		FamilyID:  rec.FamilyID,
		TokenHash: rec.TokenHash,
		ExpiresAt: database.TimestamptzFromTime(rec.ExpiresAt),
		UserAgent: database.TextFromPtr(rec.UserAgent),
		IpAddress: database.TextFromPtr(rec.IPAddress),
		NowTs:     database.TimestamptzFromTime(now),
	})
	if err != nil {
		return RefreshTokenRecord{}, fmt.Errorf("auth.InsertRefreshToken: %w", err)
	}
	return RefreshTokenRecord{
		ID:        row.ID,
		UserID:    row.UserID,
		FamilyID:  row.FamilyID,
		TokenHash: row.TokenHash,
		ExpiresAt: timeutil.TruncateMillisUTC(row.ExpiresAt.Time),
		UserAgent: database.TextToPtr(row.UserAgent),
		IPAddress: database.TextToPtr(row.IpAddress),
		CreatedAt: timeutil.TruncateMillisUTC(row.CreatedAt.Time),
	}, nil
}

// GetRefreshTokenByHash looks up any refresh token (active or revoked) by SHA-256 hash.
func (r *PostgresRepository) GetRefreshTokenByHash(ctx context.Context, tokenHash string) (RefreshTokenRecord, error) {
	row, err := r.store.Queries(ctx).GetRefreshTokenByHash(ctx, tokenHash)
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return RefreshTokenRecord{}, ErrTokenInvalid
		}
		return RefreshTokenRecord{}, fmt.Errorf("auth.GetRefreshTokenByHash: %w", err)
	}
	var revokedAt *time.Time
	if row.RevokedAt.Valid {
		t := timeutil.TruncateMillisUTC(row.RevokedAt.Time)
		revokedAt = &t
	}
	return RefreshTokenRecord{
		ID:           row.ID,
		UserID:       row.UserID,
		FamilyID:     row.FamilyID,
		TokenHash:    row.TokenHash,
		ExpiresAt:    timeutil.TruncateMillisUTC(row.ExpiresAt.Time),
		RevokedAt:    revokedAt,
		ReplacedByID: database.UUIDToPtr(row.ReplacedByID),
		UserAgent:    database.TextToPtr(row.UserAgent),
		IPAddress:    database.TextToPtr(row.IpAddress),
		CreatedAt:    timeutil.TruncateMillisUTC(row.CreatedAt.Time),
	}, nil
}

// MarkRefreshTokenRotated atomically marks an active refresh token as rotated.
func (r *PostgresRepository) MarkRefreshTokenRotated(ctx context.Context, id, replacedByID uuid.UUID, revokedAt time.Time) (int64, error) {
	n, err := r.store.Queries(ctx).MarkRefreshTokenRotated(ctx, db.MarkRefreshTokenRotatedParams{
		ID:           id,
		ReplacedByID: database.UUIDFromPtr(&replacedByID),
		RevokedAt:    database.TimestamptzFromTime(revokedAt),
	})
	if err != nil {
		return 0, fmt.Errorf("auth.MarkRefreshTokenRotated: %w", err)
	}
	return n, nil
}

// RevokeRefreshTokenFamily revokes all active tokens belonging to familyID.
func (r *PostgresRepository) RevokeRefreshTokenFamily(ctx context.Context, familyID uuid.UUID, revokedAt time.Time) error {
	if err := r.store.Queries(ctx).RevokeRefreshTokenFamily(ctx, db.RevokeRefreshTokenFamilyParams{
		FamilyID:  familyID,
		RevokedAt: database.TimestamptzFromTime(revokedAt),
	}); err != nil {
		return fmt.Errorf("auth.RevokeRefreshTokenFamily: %w", err)
	}
	return nil
}

// RevokeAllUserRefreshTokens revokes all active refresh tokens for userID.
func (r *PostgresRepository) RevokeAllUserRefreshTokens(ctx context.Context, userID uuid.UUID, revokedAt time.Time) error {
	if err := r.store.Queries(ctx).RevokeAllUserRefreshTokens(ctx, db.RevokeAllUserRefreshTokensParams{
		UserID:    userID,
		RevokedAt: database.TimestamptzFromTime(revokedAt),
	}); err != nil {
		return fmt.Errorf("auth.RevokeAllUserRefreshTokens: %w", err)
	}
	return nil
}

// InvalidateUserPasswordResetTokens marks any outstanding reset tokens for userID as consumed.
func (r *PostgresRepository) InvalidateUserPasswordResetTokens(ctx context.Context, userID uuid.UUID, now time.Time) error {
	if err := r.store.Queries(ctx).InvalidateUserPasswordResetTokens(ctx, db.InvalidateUserPasswordResetTokensParams{
		UserID:     userID,
		ConsumedAt: database.TimestamptzFromTime(now),
	}); err != nil {
		return fmt.Errorf("auth.InvalidateUserPasswordResetTokens: %w", err)
	}
	return nil
}

// InsertPasswordResetToken stores a hashed single-use password reset token.
func (r *PostgresRepository) InsertPasswordResetToken(ctx context.Context, id, userID uuid.UUID, tokenHash string, expiresAt, now time.Time) (PasswordResetRecord, error) {
	row, err := r.store.Queries(ctx).InsertPasswordResetToken(ctx, db.InsertPasswordResetTokenParams{
		ID:        id,
		UserID:    userID,
		TokenHash: tokenHash,
		ExpiresAt: database.TimestamptzFromTime(expiresAt),
		NowTs:     database.TimestamptzFromTime(now),
	})
	if err != nil {
		return PasswordResetRecord{}, fmt.Errorf("auth.InsertPasswordResetToken: %w", err)
	}
	return PasswordResetRecord{
		ID:        row.ID,
		UserID:    row.UserID,
		TokenHash: row.TokenHash,
		ExpiresAt: timeutil.TruncateMillisUTC(row.ExpiresAt.Time),
		CreatedAt: timeutil.TruncateMillisUTC(row.CreatedAt.Time),
	}, nil
}

// GetPasswordResetTokenByHash fetches a password reset token by SHA-256 hash.
func (r *PostgresRepository) GetPasswordResetTokenByHash(ctx context.Context, tokenHash string) (PasswordResetRecord, error) {
	row, err := r.store.Queries(ctx).GetPasswordResetTokenByHash(ctx, tokenHash)
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return PasswordResetRecord{}, ErrResetTokenInvalid
		}
		return PasswordResetRecord{}, fmt.Errorf("auth.GetPasswordResetTokenByHash: %w", err)
	}
	var consumedAt *time.Time
	if row.ConsumedAt.Valid {
		t := timeutil.TruncateMillisUTC(row.ConsumedAt.Time)
		consumedAt = &t
	}
	return PasswordResetRecord{
		ID:         row.ID,
		UserID:     row.UserID,
		TokenHash:  row.TokenHash,
		ExpiresAt:  timeutil.TruncateMillisUTC(row.ExpiresAt.Time),
		ConsumedAt: consumedAt,
		CreatedAt:  timeutil.TruncateMillisUTC(row.CreatedAt.Time),
	}, nil
}

// ConsumePasswordResetToken atomically marks a valid unconsumed reset token as consumed.
func (r *PostgresRepository) ConsumePasswordResetToken(ctx context.Context, id uuid.UUID, now time.Time) (int64, error) {
	n, err := r.store.Queries(ctx).ConsumePasswordResetToken(ctx, db.ConsumePasswordResetTokenParams{
		ID:         id,
		ConsumedAt: database.TimestamptzFromTime(now),
	})
	if err != nil {
		return 0, fmt.Errorf("auth.ConsumePasswordResetToken: %w", err)
	}
	return n, nil
}
