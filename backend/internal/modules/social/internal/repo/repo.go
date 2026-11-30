package repo

import (
	"context"
	"fmt"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/Javier0703/iron/backend/internal/modules/social/internal/db"
)

// Repository encapsulates PostgreSQL access for the decoupled social module.
type Repository struct {
	queries *db.Queries
}

// New constructs a social Repository backed by pgx/v5 and sqlc.
func New(pool *pgxpool.Pool) *Repository {
	return &Repository{queries: db.New(pool)}
}

// IsFollowing reports whether viewerID follows targetUserID.
func (r *Repository) IsFollowing(ctx context.Context, viewerID, targetUserID uuid.UUID) (bool, error) {
	following, err := r.queries.IsFollowingAthlete(ctx, db.IsFollowingAthleteParams{
		UserID:       viewerID,
		TargetUserID: targetUserID,
	})
	if err != nil {
		return false, fmt.Errorf("social.IsFollowing: %w", err)
	}
	return following, nil
}
