package repo

import (
	"context"
	"fmt"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgtype"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/Javier0703/iron/backend/internal/modules/summary"
	"github.com/Javier0703/iron/backend/internal/modules/summary/internal/db"
)

// Repository encapsulates PostgreSQL access for the summary module.
type Repository struct {
	queries *db.Queries
}

// New constructs a summary Repository backed by pgx/v5 and sqlc.
func New(pool *pgxpool.Pool) *Repository {
	return &Repository{queries: db.New(pool)}
}

// GetDailyActivity retrieves steps and non-workout burn for a user and UTC date.
func (r *Repository) GetDailyActivity(ctx context.Context, userID uuid.UUID, date time.Time) (summary.DailyActivitySnapshot, error) {
	row, err := r.queries.GetDailyActivityMetricsByDate(ctx, db.GetDailyActivityMetricsByDateParams{
		UserID:       userID,
		ActivityDate: pgtype.Date{Time: date.UTC(), Valid: true},
	})
	if err != nil {
		return summary.DailyActivitySnapshot{}, fmt.Errorf("summary.GetDailyActivity: %w", err)
	}
	return summary.DailyActivitySnapshot{
		StepsCount:    row.StepsCount,
		DistanceM:     row.DistanceM,
		StepsKcal:     row.StepsKcal,
		ActiveMinutes: row.ActiveMinutes,
	}, nil
}
