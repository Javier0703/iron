package training

import (
	"context"
	"errors"
	"fmt"
	"math"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgtype"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/Javier0703/iron/backend/internal/modules/training/internal/db"
	"github.com/Javier0703/iron/backend/internal/modules/training/internal/repo"
	"github.com/Javier0703/iron/backend/internal/platform/database"
	"github.com/Javier0703/iron/backend/internal/platform/timeutil"
)

// PostgresRepository implements RepositoryPort and QuotaCounter using PostgreSQL and sqlc.
type PostgresRepository struct {
	store *repo.Store
}

// NewPostgresRepository constructs a training PostgresRepository backed by pgx/v5 and sqlc.
func NewPostgresRepository(pool *pgxpool.Pool) *PostgresRepository {
	return &PostgresRepository{store: repo.NewStore(pool)}
}

// CountUserCustomExercises counts active user-created exercises.
func (r *PostgresRepository) CountUserCustomExercises(ctx context.Context, userID uuid.UUID) (int64, error) {
	count, err := r.store.Queries(ctx).CountActiveUserCustomExercises(ctx, pgtype.UUID{Bytes: userID, Valid: true})
	if err != nil {
		return 0, fmt.Errorf("training.CountUserCustomExercises: %w", err)
	}
	return count, nil
}

// CountUserWorkoutTemplates counts active user-created workout templates.
func (r *PostgresRepository) CountUserWorkoutTemplates(ctx context.Context, userID uuid.UUID) (int64, error) {
	count, err := r.store.Queries(ctx).CountActiveUserWorkoutTemplates(ctx, userID)
	if err != nil {
		return 0, fmt.Errorf("training.CountUserWorkoutTemplates: %w", err)
	}
	return count, nil
}

// UpsertWgerExercise idempotently inserts or updates a system wger exercise and returns whether a write occurred.
func (r *PostgresRepository) UpsertWgerExercise(ctx context.Context, item WgerExerciseUpsert, now time.Time) (bool, error) {
	affected, err := r.store.Queries(ctx).UpsertWgerExercise(ctx, db.UpsertWgerExerciseParams{
		ID:                item.ID,
		WgerID:            database.Int4FromPtr(&item.WgerID),
		Name:              item.Name,
		NameEs:            database.TextFromPtr(item.NameES),
		NameEn:            database.TextFromPtr(item.NameEN),
		Category:          item.Category,
		Equipment:         item.Equipment,
		PrimaryMuscle:     item.PrimaryMuscle,
		SecondaryMuscles:  nonNilSlice(item.SecondaryMuscles),
		FrontAnatomyZones: nonNilSlice(item.FrontAnatomyZones),
		BackAnatomyZones:  nonNilSlice(item.BackAnatomyZones),
		TrackingType:      item.TrackingType,
		Notes:             database.TextFromPtr(item.Notes),
		CachedImagePath:   database.TextFromPtr(item.CachedImagePath),
		VisualRefs:        nonNilSlice(item.VisualRefs),
		NowTs:             database.TimestamptzFromTime(now),
	})
	if err != nil {
		return false, fmt.Errorf("training.UpsertWgerExercise wger_id=%d: %w", item.WgerID, err)
	}
	return affected > 0, nil
}

// ExecuteSeedSQL runs an idempotent static seed SQL script inside a transaction.
func (r *PostgresRepository) ExecuteSeedSQL(ctx context.Context, sqlText string) error {
	return r.store.ExecuteSeedSQL(ctx, sqlText)
}

// GetCatalogSummary returns total matching wger exercises and max updated_at for ETag generation.
func (r *PostgresRepository) GetCatalogSummary(ctx context.Context, filter CatalogFilter) (CatalogSummary, error) {
	row, err := r.store.Queries(ctx).GetCatalogSummary(ctx, db.GetCatalogSummaryParams{
		Q:             database.TextFromNonEmpty(filter.Query),
		PrimaryMuscle: database.TextFromNonEmpty(filter.PrimaryMuscle),
		Equipment:     database.TextFromNonEmpty(filter.Equipment),
	})
	if err != nil {
		return CatalogSummary{}, fmt.Errorf("training.GetCatalogSummary: %w", err)
	}
	maxTS := time.Unix(0, 0).UTC()
	if row.MaxUpdatedAt.Valid {
		maxTS = timeutil.TruncateMillisUTC(row.MaxUpdatedAt.Time)
	}
	return CatalogSummary{
		TotalCount:   row.TotalCount,
		MaxUpdatedAt: maxTS,
	}, nil
}

// ListCatalogExercises returns paginated wger exercises ordered deterministically by (updated_at, id).
func (r *PostgresRepository) ListCatalogExercises(ctx context.Context, filter CatalogFilter, limit int32) ([]Exercise, error) {
	rows, err := r.store.Queries(ctx).ListCatalogExercises(ctx, db.ListCatalogExercisesParams{
		Q:             database.TextFromNonEmpty(filter.Query),
		PrimaryMuscle: database.TextFromNonEmpty(filter.PrimaryMuscle),
		Equipment:     database.TextFromNonEmpty(filter.Equipment),
		CursorTs:      database.TimestamptzFromTime(filter.CursorTS),
		CursorID:      filter.CursorID,
		Lim:           limit,
	})
	if err != nil {
		return nil, fmt.Errorf("training.ListCatalogExercises: %w", err)
	}
	out := make([]Exercise, 0, len(rows))
	for _, row := range rows {
		out = append(out, mapExerciseRow(row))
	}
	return out, nil
}

// CountExercisesForUser counts system + user exercises matching filter.
func (r *PostgresRepository) CountExercisesForUser(ctx context.Context, userID uuid.UUID, filter CatalogFilter) (int64, error) {
	src := ""
	if filter.Source != "" && filter.Source != "all" {
		src = filter.Source
	}
	cnt, err := r.store.Queries(ctx).CountExercisesForUser(ctx, db.CountExercisesForUserParams{
		UserID:        database.UUIDFromPtr(&userID),
		Source:        database.TextFromNonEmpty(src),
		Q:             database.TextFromNonEmpty(filter.Query),
		PrimaryMuscle: database.TextFromNonEmpty(filter.PrimaryMuscle),
		Equipment:     database.TextFromNonEmpty(filter.Equipment),
	})
	if err != nil {
		return 0, fmt.Errorf("training.CountExercisesForUser: %w", err)
	}
	return cnt, nil
}

// ListExercisesForUser lists system wger exercises and user's own custom exercises.
func (r *PostgresRepository) ListExercisesForUser(ctx context.Context, userID uuid.UUID, filter CatalogFilter, limit int32) ([]Exercise, error) {
	src := ""
	if filter.Source != "" && filter.Source != "all" {
		src = filter.Source
	}
	rows, err := r.store.Queries(ctx).ListExercisesForUser(ctx, db.ListExercisesForUserParams{
		UserID:        database.UUIDFromPtr(&userID),
		Source:        database.TextFromNonEmpty(src),
		Q:             database.TextFromNonEmpty(filter.Query),
		PrimaryMuscle: database.TextFromNonEmpty(filter.PrimaryMuscle),
		Equipment:     database.TextFromNonEmpty(filter.Equipment),
		CursorTs:      database.TimestamptzFromTime(filter.CursorTS),
		CursorID:      filter.CursorID,
		Lim:           limit,
	})
	if err != nil {
		return nil, fmt.Errorf("training.ListExercisesForUser: %w", err)
	}
	out := make([]Exercise, 0, len(rows))
	for _, row := range rows {
		out = append(out, mapExerciseRow(row))
	}
	return out, nil
}

// GetExerciseByIDForUser returns an exercise visible to userID (system or owned).
func (r *PostgresRepository) GetExerciseByIDForUser(ctx context.Context, id, userID uuid.UUID) (Exercise, error) {
	row, err := r.store.Queries(ctx).GetExerciseByIDForUser(ctx, db.GetExerciseByIDForUserParams{
		ID:     id,
		UserID: database.UUIDFromPtr(&userID),
	})
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return Exercise{}, ErrNotFound
		}
		return Exercise{}, fmt.Errorf("training.GetExerciseByIDForUser: %w", err)
	}
	return mapExerciseRow(row), nil
}

// GetExerciseByID retrieves an exercise by ID regardless of deleted state.
func (r *PostgresRepository) GetExerciseByID(ctx context.Context, id uuid.UUID) (Exercise, bool, error) {
	row, err := r.store.Queries(ctx).GetExerciseByID(ctx, id)
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return Exercise{}, false, nil
		}
		return Exercise{}, false, fmt.Errorf("training.GetExerciseByID: %w", err)
	}
	return mapExerciseRow(row), true, nil
}

// UpsertCustomExerciseSync inserts or updates a user-owned exercise.
func (r *PostgresRepository) UpsertCustomExerciseSync(ctx context.Context, userID uuid.UUID, rec Exercise, createdAt, updatedAt time.Time) (Exercise, error) {
	cat := "other"
	if rec.Category != nil && *rec.Category != "" {
		cat = *rec.Category
	}
	row, err := r.store.Queries(ctx).UpsertCustomExerciseSync(ctx, db.UpsertCustomExerciseSyncParams{
		ID:                rec.ID,
		OwnerUserID:       database.UUIDFromPtr(&userID),
		Name:              rec.Name,
		NameEs:            database.TextFromPtr(rec.NameES),
		NameEn:            database.TextFromPtr(rec.NameEN),
		Category:          cat,
		Equipment:         rec.Equipment,
		PrimaryMuscle:     rec.PrimaryMuscle,
		SecondaryMuscles:  nonNilSlice(rec.SecondaryMuscles),
		FrontAnatomyZones: nonNilSlice(rec.FrontAnatomyZones),
		BackAnatomyZones:  nonNilSlice(rec.BackAnatomyZones),
		TrackingType:      rec.TrackingType,
		Notes:             database.TextFromPtr(rec.Notes),
		CreatedAt:         database.TimestamptzFromTime(createdAt),
		UpdatedAt:         database.TimestamptzFromTime(updatedAt),
	})
	if err != nil {
		return Exercise{}, fmt.Errorf("training.UpsertCustomExerciseSync: %w", err)
	}
	return mapExerciseRow(row), nil
}

// SoftDeleteCustomExerciseSync soft-deletes a user-owned exercise.
func (r *PostgresRepository) SoftDeleteCustomExerciseSync(ctx context.Context, id, userID uuid.UUID, ts time.Time) (Exercise, bool, error) {
	row, err := r.store.Queries(ctx).SoftDeleteCustomExerciseSync(ctx, db.SoftDeleteCustomExerciseSyncParams{
		ID:          id,
		OwnerUserID: database.UUIDFromPtr(&userID),
		DeletedAt:   database.TimestamptzFromTime(ts),
		UpdatedAt:   database.TimestamptzFromTime(ts),
	})
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return Exercise{}, false, nil
		}
		return Exercise{}, false, fmt.Errorf("training.SoftDeleteCustomExerciseSync: %w", err)
	}
	return mapExerciseRow(row), true, nil
}

// PullUserExerciseChanges lists user-owned exercise deltas after cursor.
func (r *PostgresRepository) PullUserExerciseChanges(ctx context.Context, userID uuid.UUID, cursorTS time.Time, cursorID uuid.UUID, limit int32) ([]Exercise, error) {
	rows, err := r.store.Queries(ctx).PullUserExerciseChanges(ctx, db.PullUserExerciseChangesParams{
		UserID:   database.UUIDFromPtr(&userID),
		CursorTs: database.TimestamptzFromTime(cursorTS),
		CursorID: cursorID,
		Lim:      limit,
	})
	if err != nil {
		return nil, fmt.Errorf("training.PullUserExerciseChanges: %w", err)
	}
	out := make([]Exercise, 0, len(rows))
	for _, row := range rows {
		out = append(out, mapExerciseRow(row))
	}
	return out, nil
}

// GetTrainingPlanByID looks up a training plan and its active days.
func (r *PostgresRepository) GetTrainingPlanByID(ctx context.Context, id uuid.UUID) (PlanSyncRecord, bool, error) {
	row, err := r.store.Queries(ctx).GetTrainingPlanByID(ctx, id)
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return PlanSyncRecord{}, false, nil
		}
		return PlanSyncRecord{}, false, fmt.Errorf("training.GetTrainingPlanByID: %w", err)
	}
	days, err := r.listPlanDays(ctx, row.ID)
	if err != nil {
		return PlanSyncRecord{}, false, err
	}
	return mapTrainingPlanRow(row, days), true, nil
}

// UpsertTrainingPlanSync inserts or updates a user-owned training plan and its 7 days atomically.
func (r *PostgresRepository) UpsertTrainingPlanSync(ctx context.Context, userID uuid.UUID, rec PlanSyncRecord, createdAt, updatedAt time.Time) (PlanSyncRecord, error) {
	if rec.IsActive {
		if err := r.store.Queries(ctx).DeactivateOtherUserTrainingPlans(ctx, db.DeactivateOtherUserTrainingPlansParams{
			OwnerUserID: database.UUIDFromPtr(&userID),
			ExceptID:    rec.ID,
			UpdatedAt:   database.TimestamptzFromTime(updatedAt),
		}); err != nil {
			return PlanSyncRecord{}, fmt.Errorf("training.UpsertTrainingPlanSync deactivate others: %w", err)
		}
	}

	row, err := r.store.Queries(ctx).UpsertTrainingPlanSync(ctx, db.UpsertTrainingPlanSyncParams{
		ID:          rec.ID,
		OwnerUserID: database.UUIDFromPtr(&userID),
		Name:        rec.Name,
		Goal:        rec.Goal,
		Level:       rec.Level,
		IsActive:    rec.IsActive,
		CreatedAt:   database.TimestamptzFromTime(createdAt),
		UpdatedAt:   database.TimestamptzFromTime(updatedAt),
	})
	if err != nil {
		return PlanSyncRecord{}, fmt.Errorf("training.UpsertTrainingPlanSync: %w", err)
	}

	if err := r.store.Queries(ctx).SoftDeleteTrainingPlanDaysByPlan(ctx, db.SoftDeleteTrainingPlanDaysByPlanParams{
		PlanID:    row.ID,
		DeletedAt: database.TimestamptzFromTime(updatedAt),
		UpdatedAt: database.TimestamptzFromTime(updatedAt),
	}); err != nil {
		return PlanSyncRecord{}, fmt.Errorf("training.UpsertTrainingPlanSync clear days: %w", err)
	}

	for _, d := range rec.Days {
		if d.DayOfWeek < 1 || d.DayOfWeek > 7 {
			return PlanSyncRecord{}, fmt.Errorf("invalid day_of_week %d", d.DayOfWeek)
		}
		dur, durErr := database.Int4FromIntPtr(d.EstimatedDurationMin)
		if durErr != nil {
			return PlanSyncRecord{}, durErr
		}
		if err := r.store.Queries(ctx).UpsertTrainingPlanDaySync(ctx, db.UpsertTrainingPlanDaySyncParams{
			ID:                   d.ID,
			PlanID:               row.ID,
			DayOfWeek:            int16(d.DayOfWeek), //nolint:gosec // bounded 1..7
			IsRestDay:            d.IsRestDay,
			FocusTitle:           database.TextFromPtr(d.FocusTitle),
			EstimatedDurationMin: dur,
			WorkoutTemplateID:    database.UUIDFromPtr(d.WorkoutTemplateID),
			CreatedAt:            database.TimestamptzFromTime(createdAt),
			UpdatedAt:            database.TimestamptzFromTime(updatedAt),
		}); err != nil {
			return PlanSyncRecord{}, fmt.Errorf("training.UpsertTrainingPlanSync day: %w", err)
		}
	}

	days, err := r.listPlanDays(ctx, row.ID)
	if err != nil {
		return PlanSyncRecord{}, err
	}
	return mapTrainingPlanRow(row, days), nil
}

// SoftDeleteTrainingPlanSync soft-deletes a user-owned training plan and its days.
func (r *PostgresRepository) SoftDeleteTrainingPlanSync(ctx context.Context, id, userID uuid.UUID, ts time.Time) (PlanSyncRecord, bool, error) {
	row, err := r.store.Queries(ctx).SoftDeleteTrainingPlanSync(ctx, db.SoftDeleteTrainingPlanSyncParams{
		ID:          id,
		OwnerUserID: database.UUIDFromPtr(&userID),
		DeletedAt:   database.TimestamptzFromTime(ts),
		UpdatedAt:   database.TimestamptzFromTime(ts),
	})
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return PlanSyncRecord{}, false, nil
		}
		return PlanSyncRecord{}, false, fmt.Errorf("training.SoftDeleteTrainingPlanSync: %w", err)
	}
	if childErr := r.store.Queries(ctx).SoftDeleteTrainingPlanDaysByPlan(ctx, db.SoftDeleteTrainingPlanDaysByPlanParams{
		PlanID:    id,
		DeletedAt: database.TimestamptzFromTime(ts),
		UpdatedAt: database.TimestamptzFromTime(ts),
	}); childErr != nil {
		return PlanSyncRecord{}, false, fmt.Errorf("training.SoftDeleteTrainingPlanSync days: %w", childErr)
	}
	return mapTrainingPlanRow(row, nil), true, nil
}

// PullTrainingPlanChanges lists user-owned training plan deltas after cursor.
func (r *PostgresRepository) PullTrainingPlanChanges(ctx context.Context, userID uuid.UUID, cursorTS time.Time, cursorID uuid.UUID, limit int32) ([]PlanSyncRecord, error) {
	rows, err := r.store.Queries(ctx).PullTrainingPlanChanges(ctx, db.PullTrainingPlanChangesParams{
		UserID:   database.UUIDFromPtr(&userID),
		CursorTs: database.TimestamptzFromTime(cursorTS),
		CursorID: cursorID,
		Lim:      limit,
	})
	if err != nil {
		return nil, fmt.Errorf("training.PullTrainingPlanChanges: %w", err)
	}
	out := make([]PlanSyncRecord, 0, len(rows))
	for _, row := range rows {
		var days []PlanDaySync
		if !row.DeletedAt.Valid {
			var dErr error
			days, dErr = r.listPlanDays(ctx, row.ID)
			if dErr != nil {
				return nil, dErr
			}
		}
		out = append(out, mapTrainingPlanRow(row, days))
	}
	return out, nil
}

func (r *PostgresRepository) listPlanDays(ctx context.Context, planID uuid.UUID) ([]PlanDaySync, error) {
	rows, err := r.store.Queries(ctx).ListActiveTrainingPlanDaysByPlan(ctx, planID)
	if err != nil {
		return nil, fmt.Errorf("training.listPlanDays: %w", err)
	}
	out := make([]PlanDaySync, 0, len(rows))
	for _, row := range rows {
		out = append(out, PlanDaySync{
			ID:                   row.ID,
			DayOfWeek:            int(row.DayOfWeek),
			IsRestDay:            row.IsRestDay,
			FocusTitle:           database.TextToPtr(row.FocusTitle),
			EstimatedDurationMin: database.Int4ToIntPtr(row.EstimatedDurationMin),
			WorkoutTemplateID:    database.UUIDToPtr(row.WorkoutTemplateID),
		})
	}
	return out, nil
}

// GetWorkoutTemplateByID looks up a workout template and its exercises.
func (r *PostgresRepository) GetWorkoutTemplateByID(ctx context.Context, id uuid.UUID) (WorkoutTemplateSyncRecord, uuid.UUID, bool, error) {
	row, err := r.store.Queries(ctx).GetWorkoutTemplateByID(ctx, id)
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return WorkoutTemplateSyncRecord{}, uuid.Nil, false, nil
		}
		return WorkoutTemplateSyncRecord{}, uuid.Nil, false, fmt.Errorf("training.GetWorkoutTemplateByID: %w", err)
	}
	exs, err := r.listTemplateExercises(ctx, row.ID)
	if err != nil {
		return WorkoutTemplateSyncRecord{}, uuid.Nil, false, err
	}
	return mapWorkoutTemplateRow(row, exs), row.UserID, true, nil
}

// UpsertWorkoutTemplateSync inserts or updates a workout template and its child exercises atomically.
func (r *PostgresRepository) UpsertWorkoutTemplateSync(ctx context.Context, userID uuid.UUID, rec WorkoutTemplateSyncRecord, createdAt, updatedAt time.Time) (WorkoutTemplateSyncRecord, error) {
	row, err := r.store.Queries(ctx).UpsertWorkoutTemplateSync(ctx, db.UpsertWorkoutTemplateSyncParams{
		ID:                   rec.ID,
		UserID:               userID,
		Name:                 rec.Name,
		Focus:                rec.Focus,
		EstimatedDurationMin: rec.EstimatedDurationMin,
		ClonedFromPostID:     database.UUIDFromPtr(rec.ClonedFromPostID),
		CreatedAt:            database.TimestamptzFromTime(createdAt),
		UpdatedAt:            database.TimestamptzFromTime(updatedAt),
	})
	if err != nil {
		return WorkoutTemplateSyncRecord{}, fmt.Errorf("training.UpsertWorkoutTemplateSync: %w", err)
	}

	if err := r.store.Queries(ctx).SoftDeleteWorkoutTemplateExercisesByTemplate(ctx, db.SoftDeleteWorkoutTemplateExercisesByTemplateParams{
		WorkoutTemplateID: row.ID,
		DeletedAt:         database.TimestamptzFromTime(updatedAt),
		UpdatedAt:         database.TimestamptzFromTime(updatedAt),
	}); err != nil {
		return WorkoutTemplateSyncRecord{}, fmt.Errorf("training.UpsertWorkoutTemplateSync clear exercises: %w", err)
	}

	for _, ex := range rec.Exercises {
		if ex.Position < 0 || ex.Position > math.MaxInt16 || ex.TargetSets < 1 || ex.TargetSets > 20 {
			return WorkoutTemplateSyncRecord{}, fmt.Errorf("invalid template exercise bounds")
		}
		minReps, err := database.Int2FromIntPtr(ex.TargetRepsMin)
		if err != nil {
			return WorkoutTemplateSyncRecord{}, err
		}
		maxReps, err := database.Int2FromIntPtr(ex.TargetRepsMax)
		if err != nil {
			return WorkoutTemplateSyncRecord{}, err
		}
		if ex.RestSeconds < 0 || ex.RestSeconds > 900 {
			return WorkoutTemplateSyncRecord{}, fmt.Errorf("rest_seconds out of range")
		}
		if err := r.store.Queries(ctx).UpsertWorkoutTemplateExerciseSync(ctx, db.UpsertWorkoutTemplateExerciseSyncParams{
			ID:                ex.ID,
			WorkoutTemplateID: row.ID,
			ExerciseID:        ex.ExerciseID,
			Position:          int16(ex.Position),   //nolint:gosec // bounded 0..MaxInt16
			TargetSets:        int16(ex.TargetSets), //nolint:gosec // bounded 1..20
			TargetRepsMin:     minReps,
			TargetRepsMax:     maxReps,
			RestSeconds:       int32(ex.RestSeconds), //nolint:gosec // bounded 0..900
			CreatedAt:         database.TimestamptzFromTime(createdAt),
			UpdatedAt:         database.TimestamptzFromTime(updatedAt),
		}); err != nil {
			return WorkoutTemplateSyncRecord{}, fmt.Errorf("training.UpsertWorkoutTemplateSync exercise: %w", err)
		}
	}

	exs, err := r.listTemplateExercises(ctx, row.ID)
	if err != nil {
		return WorkoutTemplateSyncRecord{}, err
	}
	return mapWorkoutTemplateRow(row, exs), nil
}

// SoftDeleteWorkoutTemplateSync soft-deletes a workout template and its child exercises.
func (r *PostgresRepository) SoftDeleteWorkoutTemplateSync(ctx context.Context, id, userID uuid.UUID, ts time.Time) (WorkoutTemplateSyncRecord, bool, error) {
	row, err := r.store.Queries(ctx).SoftDeleteWorkoutTemplateSync(ctx, db.SoftDeleteWorkoutTemplateSyncParams{
		ID:        id,
		UserID:    userID,
		DeletedAt: database.TimestamptzFromTime(ts),
		UpdatedAt: database.TimestamptzFromTime(ts),
	})
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return WorkoutTemplateSyncRecord{}, false, nil
		}
		return WorkoutTemplateSyncRecord{}, false, fmt.Errorf("training.SoftDeleteWorkoutTemplateSync: %w", err)
	}
	if childErr := r.store.Queries(ctx).SoftDeleteWorkoutTemplateExercisesByTemplate(ctx, db.SoftDeleteWorkoutTemplateExercisesByTemplateParams{
		WorkoutTemplateID: id,
		DeletedAt:         database.TimestamptzFromTime(ts),
		UpdatedAt:         database.TimestamptzFromTime(ts),
	}); childErr != nil {
		return WorkoutTemplateSyncRecord{}, false, fmt.Errorf("training.SoftDeleteWorkoutTemplateSync exercises: %w", childErr)
	}
	return mapWorkoutTemplateRow(row, nil), true, nil
}

// PullWorkoutTemplateChanges lists workout template deltas after cursor.
func (r *PostgresRepository) PullWorkoutTemplateChanges(ctx context.Context, userID uuid.UUID, cursorTS time.Time, cursorID uuid.UUID, limit int32) ([]WorkoutTemplateSyncRecord, error) {
	rows, err := r.store.Queries(ctx).PullWorkoutTemplateChanges(ctx, db.PullWorkoutTemplateChangesParams{
		UserID:   userID,
		CursorTs: database.TimestamptzFromTime(cursorTS),
		CursorID: cursorID,
		Lim:      limit,
	})
	if err != nil {
		return nil, fmt.Errorf("training.PullWorkoutTemplateChanges: %w", err)
	}
	out := make([]WorkoutTemplateSyncRecord, 0, len(rows))
	for _, row := range rows {
		var exs []WorkoutTemplateExerciseSync
		if !row.DeletedAt.Valid {
			var exErr error
			exs, exErr = r.listTemplateExercises(ctx, row.ID)
			if exErr != nil {
				return nil, exErr
			}
		}
		out = append(out, mapWorkoutTemplateRow(row, exs))
	}
	return out, nil
}

func (r *PostgresRepository) listTemplateExercises(ctx context.Context, templateID uuid.UUID) ([]WorkoutTemplateExerciseSync, error) {
	rows, err := r.store.Queries(ctx).ListActiveWorkoutTemplateExercises(ctx, templateID)
	if err != nil {
		return nil, fmt.Errorf("training.listTemplateExercises: %w", err)
	}
	out := make([]WorkoutTemplateExerciseSync, 0, len(rows))
	for _, row := range rows {
		out = append(out, WorkoutTemplateExerciseSync{
			ID:            row.ID,
			ExerciseID:    row.ExerciseID,
			Position:      int(row.Position),
			TargetSets:    int(row.TargetSets),
			TargetRepsMin: database.Int2ToIntPtr(row.TargetRepsMin),
			TargetRepsMax: database.Int2ToIntPtr(row.TargetRepsMax),
			RestSeconds:   int(row.RestSeconds),
		})
	}
	return out, nil
}

// GetWorkoutSessionByID looks up a workout session by ID.
func (r *PostgresRepository) GetWorkoutSessionByID(ctx context.Context, id uuid.UUID) (WorkoutSessionSyncRecord, uuid.UUID, bool, error) {
	row, err := r.store.Queries(ctx).GetWorkoutSessionByID(ctx, id)
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return WorkoutSessionSyncRecord{}, uuid.Nil, false, nil
		}
		return WorkoutSessionSyncRecord{}, uuid.Nil, false, fmt.Errorf("training.GetWorkoutSessionByID: %w", err)
	}
	return mapWorkoutSessionRow(row), row.UserID, true, nil
}

// UpsertWorkoutSessionSync inserts or updates a workout session.
func (r *PostgresRepository) UpsertWorkoutSessionSync(ctx context.Context, userID uuid.UUID, rec WorkoutSessionSyncRecord, createdAt, updatedAt time.Time) (WorkoutSessionSyncRecord, error) {
	volNum, err := database.Float64ToNumeric(rec.TotalVolumeKg, 2)
	if err != nil {
		return WorkoutSessionSyncRecord{}, err
	}
	row, err := r.store.Queries(ctx).UpsertWorkoutSessionSync(ctx, db.UpsertWorkoutSessionSyncParams{
		ID:                rec.ID,
		UserID:            userID,
		Title:             rec.Title,
		Mode:              rec.Mode,
		Status:            rec.Status,
		PlanID:            database.UUIDFromPtr(rec.PlanID),
		WorkoutTemplateID: database.UUIDFromPtr(rec.WorkoutTemplateID),
		StartedAt:         database.TimestamptzFromMillis(rec.StartedAtMs),
		EndedAt:           database.TimestamptzFromMillisPtr(rec.EndedAtMs),
		DurationSec:       database.Int4FromPtr(rec.DurationSec),
		TotalVolumeKg:     volNum,
		EstimatedKcal:     database.Int4FromPtr(rec.EstimatedKcal),
		PrCount:           rec.PrCount,
		Notes:             database.TextFromPtr(rec.Notes),
		CreatedAt:         database.TimestamptzFromTime(createdAt),
		UpdatedAt:         database.TimestamptzFromTime(updatedAt),
	})
	if err != nil {
		return WorkoutSessionSyncRecord{}, fmt.Errorf("training.UpsertWorkoutSessionSync: %w", err)
	}
	return mapWorkoutSessionRow(row), nil
}

// SoftDeleteWorkoutSessionSync soft-deletes a workout session.
func (r *PostgresRepository) SoftDeleteWorkoutSessionSync(ctx context.Context, id, userID uuid.UUID, ts time.Time) (WorkoutSessionSyncRecord, bool, error) {
	row, err := r.store.Queries(ctx).SoftDeleteWorkoutSessionSync(ctx, db.SoftDeleteWorkoutSessionSyncParams{
		ID:        id,
		UserID:    userID,
		DeletedAt: database.TimestamptzFromTime(ts),
		UpdatedAt: database.TimestamptzFromTime(ts),
	})
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return WorkoutSessionSyncRecord{}, false, nil
		}
		return WorkoutSessionSyncRecord{}, false, fmt.Errorf("training.SoftDeleteWorkoutSessionSync: %w", err)
	}
	return mapWorkoutSessionRow(row), true, nil
}

// PullWorkoutSessionChanges lists workout session deltas after cursor.
func (r *PostgresRepository) PullWorkoutSessionChanges(ctx context.Context, userID uuid.UUID, cursorTS time.Time, cursorID uuid.UUID, limit int32) ([]WorkoutSessionSyncRecord, error) {
	rows, err := r.store.Queries(ctx).PullWorkoutSessionChanges(ctx, db.PullWorkoutSessionChangesParams{
		UserID:   userID,
		CursorTs: database.TimestamptzFromTime(cursorTS),
		CursorID: cursorID,
		Lim:      limit,
	})
	if err != nil {
		return nil, fmt.Errorf("training.PullWorkoutSessionChanges: %w", err)
	}
	out := make([]WorkoutSessionSyncRecord, 0, len(rows))
	for _, row := range rows {
		out = append(out, mapWorkoutSessionRow(row))
	}
	return out, nil
}

// GetWorkoutSetByID looks up a workout set by ID.
func (r *PostgresRepository) GetWorkoutSetByID(ctx context.Context, id uuid.UUID) (WorkoutSetSyncRecord, uuid.UUID, bool, error) {
	row, err := r.store.Queries(ctx).GetWorkoutSetByID(ctx, id)
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return WorkoutSetSyncRecord{}, uuid.Nil, false, nil
		}
		return WorkoutSetSyncRecord{}, uuid.Nil, false, fmt.Errorf("training.GetWorkoutSetByID: %w", err)
	}
	return mapWorkoutSetRow(row), row.UserID, true, nil
}

// UpsertWorkoutSetSync inserts or updates a workout set.
func (r *PostgresRepository) UpsertWorkoutSetSync(ctx context.Context, userID uuid.UUID, rec WorkoutSetSyncRecord, createdAt, updatedAt time.Time) (WorkoutSetSyncRecord, error) {
	if rec.ExerciseOrder < 0 || rec.ExerciseOrder > math.MaxInt16 || rec.SetNumber < 1 || rec.SetNumber > math.MaxInt16 {
		return WorkoutSetSyncRecord{}, fmt.Errorf("invalid set order/number")
	}
	wNum, err := database.Float64PtrToNumeric(rec.WeightKg, 2)
	if err != nil {
		return WorkoutSetSyncRecord{}, err
	}
	rpeNum, err := database.Float64PtrToNumeric(rec.Rpe, 1)
	if err != nil {
		return WorkoutSetSyncRecord{}, err
	}
	row, err := r.store.Queries(ctx).UpsertWorkoutSetSync(ctx, db.UpsertWorkoutSetSyncParams{
		ID:             rec.ID,
		UserID:         userID,
		SessionID:      rec.SessionID,
		ExerciseID:     rec.ExerciseID,
		ExerciseOrder:  int16(rec.ExerciseOrder), //nolint:gosec // bounded 0..MaxInt16
		SetNumber:      int16(rec.SetNumber),     //nolint:gosec // bounded 1..MaxInt16
		WeightKg:       wNum,
		Reps:           database.Int4FromPtr(rec.Reps),
		DurationSec:    database.Int4FromPtr(rec.DurationSec),
		RestPlannedSec: database.Int4FromPtr(rec.RestPlannedSec),
		Rpe:            rpeNum,
		IsWarmup:       rec.IsWarmup,
		IsCompleted:    rec.IsCompleted,
		IsPr:           rec.IsPr,
		CreatedAt:      database.TimestamptzFromTime(createdAt),
		UpdatedAt:      database.TimestamptzFromTime(updatedAt),
	})
	if err != nil {
		return WorkoutSetSyncRecord{}, fmt.Errorf("training.UpsertWorkoutSetSync: %w", err)
	}
	return mapWorkoutSetRow(row), nil
}

// SoftDeleteWorkoutSetSync soft-deletes a workout set.
func (r *PostgresRepository) SoftDeleteWorkoutSetSync(ctx context.Context, id, userID uuid.UUID, ts time.Time) (WorkoutSetSyncRecord, bool, error) {
	row, err := r.store.Queries(ctx).SoftDeleteWorkoutSetSync(ctx, db.SoftDeleteWorkoutSetSyncParams{
		ID:        id,
		UserID:    userID,
		DeletedAt: database.TimestamptzFromTime(ts),
		UpdatedAt: database.TimestamptzFromTime(ts),
	})
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return WorkoutSetSyncRecord{}, false, nil
		}
		return WorkoutSetSyncRecord{}, false, fmt.Errorf("training.SoftDeleteWorkoutSetSync: %w", err)
	}
	return mapWorkoutSetRow(row), true, nil
}

// PullWorkoutSetChanges lists workout set deltas after cursor.
func (r *PostgresRepository) PullWorkoutSetChanges(ctx context.Context, userID uuid.UUID, cursorTS time.Time, cursorID uuid.UUID, limit int32) ([]WorkoutSetSyncRecord, error) {
	rows, err := r.store.Queries(ctx).PullWorkoutSetChanges(ctx, db.PullWorkoutSetChangesParams{
		UserID:   userID,
		CursorTs: database.TimestamptzFromTime(cursorTS),
		CursorID: cursorID,
		Lim:      limit,
	})
	if err != nil {
		return nil, fmt.Errorf("training.PullWorkoutSetChanges: %w", err)
	}
	out := make([]WorkoutSetSyncRecord, 0, len(rows))
	for _, row := range rows {
		out = append(out, mapWorkoutSetRow(row))
	}
	return out, nil
}

// GetPersonalRecordByID looks up a personal record by ID.
func (r *PostgresRepository) GetPersonalRecordByID(ctx context.Context, id uuid.UUID) (PersonalRecordSyncRecord, uuid.UUID, bool, error) {
	row, err := r.store.Queries(ctx).GetPersonalRecordByID(ctx, id)
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return PersonalRecordSyncRecord{}, uuid.Nil, false, nil
		}
		return PersonalRecordSyncRecord{}, uuid.Nil, false, fmt.Errorf("training.GetPersonalRecordByID: %w", err)
	}
	return mapPersonalRecordRow(row), row.UserID, true, nil
}

// UpsertPersonalRecordSync inserts or updates a personal record.
func (r *PostgresRepository) UpsertPersonalRecordSync(ctx context.Context, userID uuid.UUID, rec PersonalRecordSyncRecord, createdAt, updatedAt time.Time) (PersonalRecordSyncRecord, error) {
	valNum, err := database.Float64ToNumeric(rec.ValueKg, 2)
	if err != nil {
		return PersonalRecordSyncRecord{}, err
	}
	row, err := r.store.Queries(ctx).UpsertPersonalRecordSync(ctx, db.UpsertPersonalRecordSyncParams{
		ID:         rec.ID,
		UserID:     userID,
		ExerciseID: rec.ExerciseID,
		SessionID:  rec.SessionID,
		RecordType: rec.RecordType,
		ValueKg:    valNum,
		AchievedAt: database.TimestamptzFromMillis(rec.AchievedAtMs),
		CreatedAt:  database.TimestamptzFromTime(createdAt),
		UpdatedAt:  database.TimestamptzFromTime(updatedAt),
	})
	if err != nil {
		return PersonalRecordSyncRecord{}, fmt.Errorf("training.UpsertPersonalRecordSync: %w", err)
	}
	return mapPersonalRecordRow(row), nil
}

// SoftDeletePersonalRecordSync soft-deletes a personal record.
func (r *PostgresRepository) SoftDeletePersonalRecordSync(ctx context.Context, id, userID uuid.UUID, ts time.Time) (PersonalRecordSyncRecord, bool, error) {
	row, err := r.store.Queries(ctx).SoftDeletePersonalRecordSync(ctx, db.SoftDeletePersonalRecordSyncParams{
		ID:        id,
		UserID:    userID,
		DeletedAt: database.TimestamptzFromTime(ts),
		UpdatedAt: database.TimestamptzFromTime(ts),
	})
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return PersonalRecordSyncRecord{}, false, nil
		}
		return PersonalRecordSyncRecord{}, false, fmt.Errorf("training.SoftDeletePersonalRecordSync: %w", err)
	}
	return mapPersonalRecordRow(row), true, nil
}

// PullPersonalRecordChanges lists personal record deltas after cursor.
func (r *PostgresRepository) PullPersonalRecordChanges(ctx context.Context, userID uuid.UUID, cursorTS time.Time, cursorID uuid.UUID, limit int32) ([]PersonalRecordSyncRecord, error) {
	rows, err := r.store.Queries(ctx).PullPersonalRecordChanges(ctx, db.PullPersonalRecordChangesParams{
		UserID:   userID,
		CursorTs: database.TimestamptzFromTime(cursorTS),
		CursorID: cursorID,
		Lim:      limit,
	})
	if err != nil {
		return nil, fmt.Errorf("training.PullPersonalRecordChanges: %w", err)
	}
	out := make([]PersonalRecordSyncRecord, 0, len(rows))
	for _, row := range rows {
		out = append(out, mapPersonalRecordRow(row))
	}
	return out, nil
}

func mapExerciseRow(row db.Exercise) Exercise {
	cat := row.Category
	return Exercise{
		ID:                row.ID,
		OwnerUserID:       database.UUIDToPtr(row.OwnerUserID),
		WgerID:            database.Int4ToInt32Ptr(row.WgerID),
		Name:              row.Name,
		NameES:            database.TextToPtr(row.NameEs),
		NameEN:            database.TextToPtr(row.NameEn),
		Category:          &cat,
		Source:            row.Source,
		Equipment:         row.Equipment,
		PrimaryMuscle:     row.PrimaryMuscle,
		SecondaryMuscles:  nonNilSlice(row.SecondaryMuscles),
		FrontAnatomyZones: nonNilSlice(row.FrontAnatomyZones),
		BackAnatomyZones:  nonNilSlice(row.BackAnatomyZones),
		TrackingType:      row.TrackingType,
		Notes:             database.TextToPtr(row.Notes),
		CachedImagePath:   database.TextToPtr(row.CachedImagePath),
		VisualRefs:        nonNilSlice(row.VisualRefs),
		Version:           row.Version,
		CreatedAtMs:       timeutil.ToUnixMilli(row.CreatedAt.Time),
		UpdatedAtMs:       timeutil.ToUnixMilli(row.UpdatedAt.Time),
		DeletedAtMs:       database.TimestamptzToMillisPtr(row.DeletedAt),
	}
}

func mapTrainingPlanRow(row db.TrainingPlan, days []PlanDaySync) PlanSyncRecord {
	if days == nil {
		days = []PlanDaySync{}
	}
	return PlanSyncRecord{
		ID:          row.ID,
		OwnerUserID: database.UUIDToPtr(row.OwnerUserID),
		Name:        row.Name,
		Source:      row.Source,
		Goal:        row.Goal,
		Level:       row.Level,
		IsActive:    row.IsActive,
		Days:        days,
		Version:     row.Version,
		CreatedAtMs: timeutil.ToUnixMilli(row.CreatedAt.Time),
		UpdatedAtMs: timeutil.ToUnixMilli(row.UpdatedAt.Time),
		DeletedAtMs: database.TimestamptzToMillisPtr(row.DeletedAt),
	}
}

func mapWorkoutTemplateRow(row db.WorkoutTemplate, exs []WorkoutTemplateExerciseSync) WorkoutTemplateSyncRecord {
	if exs == nil {
		exs = []WorkoutTemplateExerciseSync{}
	}
	return WorkoutTemplateSyncRecord{
		ID:                   row.ID,
		Name:                 row.Name,
		Focus:                row.Focus,
		EstimatedDurationMin: row.EstimatedDurationMin,
		ClonedFromPostID:     database.UUIDToPtr(row.ClonedFromPostID),
		Exercises:            exs,
		Version:              row.Version,
		CreatedAtMs:          timeutil.ToUnixMilli(row.CreatedAt.Time),
		UpdatedAtMs:          timeutil.ToUnixMilli(row.UpdatedAt.Time),
		DeletedAtMs:          database.TimestamptzToMillisPtr(row.DeletedAt),
	}
}

func mapWorkoutSessionRow(row db.WorkoutSession) WorkoutSessionSyncRecord {
	return WorkoutSessionSyncRecord{
		ID:                row.ID,
		Title:             row.Title,
		Mode:              row.Mode,
		Status:            row.Status,
		PlanID:            database.UUIDToPtr(row.PlanID),
		WorkoutTemplateID: database.UUIDToPtr(row.WorkoutTemplateID),
		StartedAtMs:       timeutil.ToUnixMilli(row.StartedAt.Time),
		EndedAtMs:         database.TimestamptzToMillisPtr(row.EndedAt),
		DurationSec:       database.Int4ToInt32Ptr(row.DurationSec),
		TotalVolumeKg:     database.NumericToFloat64(row.TotalVolumeKg),
		EstimatedKcal:     database.Int4ToInt32Ptr(row.EstimatedKcal),
		PrCount:           row.PrCount,
		Notes:             database.TextToPtr(row.Notes),
		Version:           row.Version,
		CreatedAtMs:       timeutil.ToUnixMilli(row.CreatedAt.Time),
		UpdatedAtMs:       timeutil.ToUnixMilli(row.UpdatedAt.Time),
		DeletedAtMs:       database.TimestamptzToMillisPtr(row.DeletedAt),
	}
}

func mapWorkoutSetRow(row db.WorkoutSet) WorkoutSetSyncRecord {
	return WorkoutSetSyncRecord{
		ID:             row.ID,
		SessionID:      row.SessionID,
		ExerciseID:     row.ExerciseID,
		ExerciseOrder:  int(row.ExerciseOrder),
		SetNumber:      int(row.SetNumber),
		WeightKg:       database.NumericToFloat64Ptr(row.WeightKg),
		Reps:           database.Int4ToInt32Ptr(row.Reps),
		DurationSec:    database.Int4ToInt32Ptr(row.DurationSec),
		RestPlannedSec: database.Int4ToInt32Ptr(row.RestPlannedSec),
		Rpe:            database.NumericToFloat64Ptr(row.Rpe),
		IsWarmup:       row.IsWarmup,
		IsCompleted:    row.IsCompleted,
		IsPr:           row.IsPr,
		Version:        row.Version,
		CreatedAtMs:    timeutil.ToUnixMilli(row.CreatedAt.Time),
		UpdatedAtMs:    timeutil.ToUnixMilli(row.UpdatedAt.Time),
		DeletedAtMs:    database.TimestamptzToMillisPtr(row.DeletedAt),
	}
}

func mapPersonalRecordRow(row db.PersonalRecord) PersonalRecordSyncRecord {
	return PersonalRecordSyncRecord{
		ID:           row.ID,
		ExerciseID:   row.ExerciseID,
		SessionID:    row.SessionID,
		RecordType:   row.RecordType,
		ValueKg:      database.NumericToFloat64(row.ValueKg),
		AchievedAtMs: timeutil.ToUnixMilli(row.AchievedAt.Time),
		Version:      row.Version,
		CreatedAtMs:  timeutil.ToUnixMilli(row.CreatedAt.Time),
		UpdatedAtMs:  timeutil.ToUnixMilli(row.UpdatedAt.Time),
		DeletedAtMs:  database.TimestamptzToMillisPtr(row.DeletedAt),
	}
}

func nonNilSlice(s []string) []string {
	if s == nil {
		return []string{}
	}
	return s
}
