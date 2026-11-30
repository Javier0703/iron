package repo

import (
	"context"
	"fmt"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgtype"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/Javier0703/iron/backend/internal/modules/nutrition/internal/db"
)

// Repository encapsulates PostgreSQL access for the nutrition module.
type Repository struct {
	queries *db.Queries
}

// New constructs a nutrition Repository backed by pgx/v5 and sqlc.
func New(pool *pgxpool.Pool) *Repository {
	return &Repository{queries: db.New(pool)}
}

// GetDailyWaterTotalMl returns total hydration in milliliters for a user and UTC date.
func (r *Repository) GetDailyWaterTotalMl(ctx context.Context, userID uuid.UUID, date time.Time) (int64, error) {
	total, err := r.queries.SumDailyWaterMl(ctx, db.SumDailyWaterMlParams{
		UserID:    userID,
		DiaryDate: pgtype.Date{Time: date.UTC(), Valid: true},
	})
	if err != nil {
		return 0, fmt.Errorf("nutrition.GetDailyWaterTotalMl: %w", err)
	}
	return total, nil
}
