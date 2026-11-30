package repo

import (
	"context"
	"fmt"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgtype"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/Javier0703/iron/backend/internal/modules/training/internal/db"
)

// Repository encapsulates PostgreSQL access for the training module.
type Repository struct {
	queries *db.Queries
}

// New constructs a training Repository backed by pgx/v5 and sqlc.
func New(pool *pgxpool.Pool) *Repository {
	return &Repository{queries: db.New(pool)}
}

// CountUserCustomExercises counts active user-created exercises.
func (r *Repository) CountUserCustomExercises(ctx context.Context, userID uuid.UUID) (int64, error) {
	count, err := r.queries.CountActiveUserCustomExercises(ctx, pgtype.UUID{Bytes: userID, Valid: true})
	if err != nil {
		return 0, fmt.Errorf("training.CountUserCustomExercises: %w", err)
	}
	return count, nil
}

// CountUserWorkoutTemplates counts active user-created workout templates.
func (r *Repository) CountUserWorkoutTemplates(ctx context.Context, userID uuid.UUID) (int64, error) {
	count, err := r.queries.CountActiveUserWorkoutTemplates(ctx, userID)
	if err != nil {
		return 0, fmt.Errorf("training.CountUserWorkoutTemplates: %w", err)
	}
	return count, nil
}
