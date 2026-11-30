package repo

import (
	"context"
	"fmt"

	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/Javier0703/iron/backend/internal/modules/auth"
	"github.com/Javier0703/iron/backend/internal/modules/auth/internal/db"
)

// Repository encapsulates PostgreSQL access for the auth module.
type Repository struct {
	queries *db.Queries
}

// New constructs an auth Repository backed by pgx/v5 and sqlc.
func New(pool *pgxpool.Pool) *Repository {
	return &Repository{queries: db.New(pool)}
}

// FindIdentity looks up an auth identity by provider and subject.
func (r *Repository) FindIdentity(ctx context.Context, provider, subject string) (auth.IdentityRecord, error) {
	row, err := r.queries.GetAuthIdentityByProvider(ctx, db.GetAuthIdentityByProviderParams{
		Provider:        provider,
		ProviderSubject: subject,
	})
	if err != nil {
		return auth.IdentityRecord{}, fmt.Errorf("auth.FindIdentity: %w", err)
	}
	return auth.IdentityRecord{
		ID:              row.ID,
		UserID:          row.UserID,
		Provider:        row.Provider,
		ProviderSubject: row.ProviderSubject,
	}, nil
}
