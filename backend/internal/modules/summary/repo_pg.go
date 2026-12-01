package summary

import (
	"context"
	"errors"
	"fmt"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgtype"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/Javier0703/iron/backend/internal/modules/summary/internal/db"
	"github.com/Javier0703/iron/backend/internal/modules/summary/internal/repo"
	"github.com/Javier0703/iron/backend/internal/platform/database"
	"github.com/Javier0703/iron/backend/internal/platform/timeutil"
)

// PostgresRepository implements ActivityReader and SyncRepoPort using PostgreSQL and sqlc.
type PostgresRepository struct {
	store *repo.Store
}

// NewPostgresRepository constructs a summary PostgresRepository backed by pgx/v5 and sqlc.
func NewPostgresRepository(pool *pgxpool.Pool) *PostgresRepository {
	return &PostgresRepository{store: repo.NewStore(pool)}
}

// GetDailyActivity retrieves steps and non-workout burn for a user and UTC date.
func (r *PostgresRepository) GetDailyActivity(ctx context.Context, userID uuid.UUID, date time.Time) (DailyActivitySnapshot, error) {
	row, err := r.store.Queries(ctx).GetDailyActivityMetricsByDate(ctx, db.GetDailyActivityMetricsByDateParams{
		UserID:       userID,
		ActivityDate: pgtype.Date{Time: date.UTC(), Valid: true},
	})
	if err != nil {
		return DailyActivitySnapshot{}, fmt.Errorf("summary.GetDailyActivity: %w", err)
	}
	return DailyActivitySnapshot{
		StepsCount:    row.StepsCount,
		DistanceM:     row.DistanceM,
		StepsKcal:     row.StepsKcal,
		ActiveMinutes: row.ActiveMinutes,
	}, nil
}

// GetActivitySyncByID returns a daily activity metric row by primary key along with its owner user_id.
func (r *PostgresRepository) GetActivitySyncByID(ctx context.Context, id uuid.UUID) (ActivitySyncRecord, uuid.UUID, bool, error) {
	row, err := r.store.Queries(ctx).GetDailyActivityByID(ctx, id)
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return ActivitySyncRecord{}, uuid.Nil, false, nil
		}
		return ActivitySyncRecord{}, uuid.Nil, false, fmt.Errorf("summary.GetActivitySyncByID: %w", err)
	}
	return mapActivitySyncRow(row), row.UserID, true, nil
}

// UpsertActivitySync inserts or updates a daily_activity_metrics row for sync push.
func (r *PostgresRepository) UpsertActivitySync(ctx context.Context, userID uuid.UUID, rec ActivitySyncRecord, createdAt, updatedAt time.Time) (ActivitySyncRecord, error) {
	actDate, err := database.DateFromString(rec.ActivityDate)
	if err != nil {
		return ActivitySyncRecord{}, err
	}
	row, err := r.store.Queries(ctx).UpsertDailyActivitySync(ctx, db.UpsertDailyActivitySyncParams{
		ID:             rec.ID,
		UserID:         userID,
		ActivityDate:   actDate,
		StepsCount:     rec.StepsCount,
		DistanceM:      rec.DistanceM,
		StepsKcal:      rec.StepsKcal,
		ActiveMinutes:  rec.ActiveMinutes,
		ExternalSource: rec.ExternalSource,
		CreatedAt:      database.TimestamptzFromTime(createdAt),
		UpdatedAt:      database.TimestamptzFromTime(updatedAt),
	})
	if err != nil {
		return ActivitySyncRecord{}, fmt.Errorf("summary.UpsertActivitySync: %w", err)
	}
	return mapActivitySyncRow(row), nil
}

// SoftDeleteActivitySync marks a daily activity metric as deleted.
func (r *PostgresRepository) SoftDeleteActivitySync(ctx context.Context, id, userID uuid.UUID, ts time.Time) (ActivitySyncRecord, bool, error) {
	row, err := r.store.Queries(ctx).SoftDeleteDailyActivitySync(ctx, db.SoftDeleteDailyActivitySyncParams{
		ID:        id,
		UserID:    userID,
		DeletedAt: database.TimestamptzFromTime(ts),
		UpdatedAt: database.TimestamptzFromTime(ts),
	})
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return ActivitySyncRecord{}, false, nil
		}
		return ActivitySyncRecord{}, false, fmt.Errorf("summary.SoftDeleteActivitySync: %w", err)
	}
	return mapActivitySyncRow(row), true, nil
}

// PullActivityChanges lists daily activity deltas after the cursor.
func (r *PostgresRepository) PullActivityChanges(ctx context.Context, userID uuid.UUID, cursorTS time.Time, cursorID uuid.UUID, limit int32) ([]ActivitySyncRecord, error) {
	rows, err := r.store.Queries(ctx).PullDailyActivityChanges(ctx, db.PullDailyActivityChangesParams{
		UserID:   userID,
		CursorTs: database.TimestamptzFromTime(cursorTS),
		CursorID: cursorID,
		Lim:      limit,
	})
	if err != nil {
		return nil, fmt.Errorf("summary.PullActivityChanges: %w", err)
	}
	out := make([]ActivitySyncRecord, 0, len(rows))
	for _, row := range rows {
		out = append(out, mapActivitySyncRow(row))
	}
	return out, nil
}

func mapActivitySyncRow(row db.DailyActivityMetric) ActivitySyncRecord {
	return ActivitySyncRecord{
		ID:             row.ID,
		ActivityDate:   database.DateToString(row.ActivityDate),
		StepsCount:     row.StepsCount,
		DistanceM:      row.DistanceM,
		StepsKcal:      row.StepsKcal,
		ActiveMinutes:  row.ActiveMinutes,
		ExternalSource: row.ExternalSource,
		CreatedAtMs:    timeutil.ToUnixMilli(row.CreatedAt.Time),
		UpdatedAtMs:    timeutil.ToUnixMilli(row.UpdatedAt.Time),
		DeletedAtMs:    database.TimestamptzToMillisPtr(row.DeletedAt),
		Version:        row.Version,
	}
}
