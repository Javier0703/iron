package repo

import (
	"context"
	"fmt"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/Javier0703/iron/backend/internal/modules/users"
	"github.com/Javier0703/iron/backend/internal/modules/users/internal/db"
)

// Repository encapsulates PostgreSQL access for the users module.
type Repository struct {
	queries *db.Queries
}

// New constructs a users Repository backed by pgx/v5 and sqlc.
func New(pool *pgxpool.Pool) *Repository {
	return &Repository{queries: db.New(pool)}
}

// GetEntitlementQuota fetches a user's active plan tier and limits.
func (r *Repository) GetEntitlementQuota(ctx context.Context, userID uuid.UUID) (users.EntitlementQuota, error) {
	row, err := r.queries.GetUserEntitlementByUserID(ctx, userID)
	if err != nil {
		return users.EntitlementQuota{}, fmt.Errorf("users.GetEntitlementQuota: %w", err)
	}

	var maxEx *int32
	if row.MaxCustomExercises.Valid {
		v := row.MaxCustomExercises.Int32
		maxEx = &v
	}
	var maxWk *int32
	if row.MaxCustomWorkouts.Valid {
		v := row.MaxCustomWorkouts.Int32
		maxWk = &v
	}

	return users.EntitlementQuota{
		UserID:             row.UserID,
		PlanTier:           row.PlanTier,
		MaxCustomExercises: maxEx,
		MaxCustomWorkouts:  maxWk,
	}, nil
}

// IsHandleAvailable checks case-insensitive @handle availability.
func (r *Repository) IsHandleAvailable(ctx context.Context, handle string) (bool, error) {
	taken, err := r.queries.CheckHandleTaken(ctx, handle)
	if err != nil {
		return false, fmt.Errorf("users.IsHandleAvailable: %w", err)
	}
	return !taken, nil
}
