package training

import (
	"context"
	"errors"
	"time"

	"github.com/google/uuid"
)

var (
	// ErrNotFound indicates the requested exercise or training entity was not found.
	ErrNotFound = errors.New("training resource not found")
	// ErrValidation indicates invalid query or request parameters in training.
	ErrValidation = errors.New("training validation error")
)

// QuotaCounter exposes user-owned custom resource counts for server-side entitlement checks.
type QuotaCounter interface {
	CountUserCustomExercises(ctx context.Context, userID uuid.UUID) (int64, error)
	CountUserWorkoutTemplates(ctx context.Context, userID uuid.UUID) (int64, error)
}

// Exercise matches #/components/schemas/Exercise in /contracts/openapi.yaml.
type Exercise struct {
	ID                uuid.UUID  `json:"id"`
	OwnerUserID       *uuid.UUID `json:"owner_user_id"`
	WgerID            *int32     `json:"wger_id"`
	Name              string     `json:"name"`
	NameES            *string    `json:"name_es"`
	NameEN            *string    `json:"name_en"`
	Category          *string    `json:"category"`
	Source            string     `json:"source"`
	Equipment         string     `json:"equipment"`
	PrimaryMuscle     string     `json:"primary_muscle"`
	SecondaryMuscles  []string   `json:"secondary_muscles"`
	FrontAnatomyZones []string   `json:"front_anatomy_zones"`
	BackAnatomyZones  []string   `json:"back_anatomy_zones"`
	TrackingType      string     `json:"tracking_type"`
	Notes             *string    `json:"notes"`
	CachedImagePath   *string    `json:"cached_image_path"`
	VisualRefs        []string   `json:"visual_refs"`
	Version           int32      `json:"version"`
	CreatedAtMs       int64      `json:"created_at_ms"`
	UpdatedAtMs       int64      `json:"updated_at_ms"`
	DeletedAtMs       *int64     `json:"deleted_at_ms"`
}

// WgerExerciseUpsert holds normalized wger catalog fields for idempotent ingestion.
type WgerExerciseUpsert struct {
	ID                uuid.UUID
	WgerID            int32
	Name              string
	NameES            *string
	NameEN            *string
	Category          string
	Equipment         string
	PrimaryMuscle     string
	SecondaryMuscles  []string
	FrontAnatomyZones []string
	BackAnatomyZones  []string
	TrackingType      string
	Notes             *string
	CachedImagePath   *string
	VisualRefs        []string
}

// CatalogFilter filters exercise catalog listings.
type CatalogFilter struct {
	Query         string
	PrimaryMuscle string
	Equipment     string
	Source        string
	CursorTS      time.Time
	CursorID      uuid.UUID
	Limit         int
}

// CatalogSummary aggregates catalog cardinality and latest modification timestamp for ETag generation.
type CatalogSummary struct {
	TotalCount   int64
	MaxUpdatedAt time.Time
}

// ExerciseListResponse matches paginated GET /training/exercises responses.
type ExerciseListResponse struct {
	Items        []Exercise `json:"items"`
	NextCursorTS *string    `json:"next_cursor_ts,omitempty"`
	NextCursorID *uuid.UUID `json:"next_cursor_id,omitempty"`
	HasMore      bool       `json:"has_more"`
	TotalCount   int64      `json:"total_count"`
}

// ExerciseCatalogResponse matches #/components/schemas/ExerciseCatalogResponse in /contracts/openapi.yaml.
type ExerciseCatalogResponse struct {
	Items        []Exercise `json:"items"`
	NextCursorTS *string    `json:"next_cursor_ts"`
	NextCursorID *uuid.UUID `json:"next_cursor_id"`
	HasMore      bool       `json:"has_more"`
	TotalCount   int64      `json:"total_count"`
	ETag         string     `json:"etag"`
}

// PlanDaySync models a day entry inside a training_plan sync aggregate.
type PlanDaySync struct {
	ID                   uuid.UUID  `json:"id"`
	DayOfWeek            int        `json:"day_of_week"`
	IsRestDay            bool       `json:"is_rest_day"`
	FocusTitle           *string    `json:"focus_title"`
	EstimatedDurationMin *int       `json:"estimated_duration_min"`
	WorkoutTemplateID    *uuid.UUID `json:"workout_template_id"`
}

// PlanSyncRecord models a synced training_plan aggregate.
type PlanSyncRecord struct {
	ID          uuid.UUID     `json:"id"`
	OwnerUserID *uuid.UUID    `json:"owner_user_id"`
	Name        string        `json:"name"`
	Source      string        `json:"source"`
	Goal        string        `json:"goal"`
	Level       string        `json:"level"`
	IsActive    bool          `json:"is_active"`
	Days        []PlanDaySync `json:"days"`
	Version     int32         `json:"version"`
	CreatedAtMs int64         `json:"created_at_ms"`
	UpdatedAtMs int64         `json:"updated_at_ms"`
	DeletedAtMs *int64        `json:"deleted_at_ms"`
}

// WorkoutTemplateExerciseSync models a child exercise entry inside workout_template.
type WorkoutTemplateExerciseSync struct {
	ID            uuid.UUID `json:"id"`
	ExerciseID    uuid.UUID `json:"exercise_id"`
	Position      int       `json:"position"`
	TargetSets    int       `json:"target_sets"`
	TargetRepsMin *int      `json:"target_reps_min"`
	TargetRepsMax *int      `json:"target_reps_max"`
	RestSeconds   int       `json:"rest_seconds"`
}

// WorkoutTemplateSyncRecord models a synced workout_template aggregate.
type WorkoutTemplateSyncRecord struct {
	ID                   uuid.UUID                     `json:"id"`
	Name                 string                        `json:"name"`
	Focus                string                        `json:"focus"`
	EstimatedDurationMin int32                         `json:"estimated_duration_min"`
	ClonedFromPostID     *uuid.UUID                    `json:"cloned_from_post_id"`
	Exercises            []WorkoutTemplateExerciseSync `json:"exercises"`
	Version              int32                         `json:"version"`
	CreatedAtMs          int64                         `json:"created_at_ms"`
	UpdatedAtMs          int64                         `json:"updated_at_ms"`
	DeletedAtMs          *int64                        `json:"deleted_at_ms"`
}

// WorkoutSessionSyncRecord models a synced workout_session.
type WorkoutSessionSyncRecord struct {
	ID                uuid.UUID  `json:"id"`
	Title             string     `json:"title"`
	Mode              string     `json:"mode"`
	Status            string     `json:"status"`
	PlanID            *uuid.UUID `json:"plan_id"`
	WorkoutTemplateID *uuid.UUID `json:"workout_template_id"`
	StartedAtMs       int64      `json:"started_at_ms"`
	EndedAtMs         *int64     `json:"ended_at_ms"`
	DurationSec       *int32     `json:"duration_sec"`
	TotalVolumeKg     float64    `json:"total_volume_kg"`
	EstimatedKcal     *int32     `json:"estimated_kcal"`
	PrCount           int32      `json:"pr_count"`
	Notes             *string    `json:"notes"`
	Version           int32      `json:"version"`
	CreatedAtMs       int64      `json:"created_at_ms"`
	UpdatedAtMs       int64      `json:"updated_at_ms"`
	DeletedAtMs       *int64     `json:"deleted_at_ms"`
}

// WorkoutSetSyncRecord models a synced workout_set.
type WorkoutSetSyncRecord struct {
	ID             uuid.UUID `json:"id"`
	SessionID      uuid.UUID `json:"session_id"`
	ExerciseID     uuid.UUID `json:"exercise_id"`
	ExerciseOrder  int       `json:"exercise_order"`
	SetNumber      int       `json:"set_number"`
	WeightKg       *float64  `json:"weight_kg"`
	Reps           *int32    `json:"reps"`
	DurationSec    *int32    `json:"duration_sec"`
	RestPlannedSec *int32    `json:"rest_planned_sec"`
	Rpe            *float64  `json:"rpe"`
	IsWarmup       bool      `json:"is_warmup"`
	IsCompleted    bool      `json:"is_completed"`
	IsPr           bool      `json:"is_pr"`
	Version        int32     `json:"version"`
	CreatedAtMs    int64     `json:"created_at_ms"`
	UpdatedAtMs    int64     `json:"updated_at_ms"`
	DeletedAtMs    *int64    `json:"deleted_at_ms"`
}

// PersonalRecordSyncRecord models a synced personal_record.
type PersonalRecordSyncRecord struct {
	ID           uuid.UUID `json:"id"`
	ExerciseID   uuid.UUID `json:"exercise_id"`
	SessionID    uuid.UUID `json:"session_id"`
	RecordType   string    `json:"record_type"`
	ValueKg      float64   `json:"value_kg"`
	AchievedAtMs int64     `json:"achieved_at_ms"`
	Version      int32     `json:"version"`
	CreatedAtMs  int64     `json:"created_at_ms"`
	UpdatedAtMs  int64     `json:"updated_at_ms"`
	DeletedAtMs  *int64    `json:"deleted_at_ms"`
}

// RepositoryPort abstracts training PostgreSQL operations.
type RepositoryPort interface {
	QuotaCounter

	UpsertWgerExercise(ctx context.Context, item WgerExerciseUpsert, now time.Time) (bool, error)
	ExecuteSeedSQL(ctx context.Context, sqlText string) error
	GetCatalogSummary(ctx context.Context, filter CatalogFilter) (CatalogSummary, error)
	ListCatalogExercises(ctx context.Context, filter CatalogFilter, limit int32) ([]Exercise, error)
	CountExercisesForUser(ctx context.Context, userID uuid.UUID, filter CatalogFilter) (int64, error)
	ListExercisesForUser(ctx context.Context, userID uuid.UUID, filter CatalogFilter, limit int32) ([]Exercise, error)
	GetExerciseByIDForUser(ctx context.Context, id, userID uuid.UUID) (Exercise, error)

	GetExerciseByID(ctx context.Context, id uuid.UUID) (Exercise, bool, error)
	UpsertCustomExerciseSync(ctx context.Context, userID uuid.UUID, rec Exercise, createdAt, updatedAt time.Time) (Exercise, error)
	SoftDeleteCustomExerciseSync(ctx context.Context, id, userID uuid.UUID, ts time.Time) (Exercise, bool, error)
	PullUserExerciseChanges(ctx context.Context, userID uuid.UUID, cursorTS time.Time, cursorID uuid.UUID, limit int32) ([]Exercise, error)

	GetTrainingPlanByID(ctx context.Context, id uuid.UUID) (PlanSyncRecord, bool, error)
	UpsertTrainingPlanSync(ctx context.Context, userID uuid.UUID, rec PlanSyncRecord, createdAt, updatedAt time.Time) (PlanSyncRecord, error)
	SoftDeleteTrainingPlanSync(ctx context.Context, id, userID uuid.UUID, ts time.Time) (PlanSyncRecord, bool, error)
	PullTrainingPlanChanges(ctx context.Context, userID uuid.UUID, cursorTS time.Time, cursorID uuid.UUID, limit int32) ([]PlanSyncRecord, error)

	GetWorkoutTemplateByID(ctx context.Context, id uuid.UUID) (WorkoutTemplateSyncRecord, uuid.UUID, bool, error)
	UpsertWorkoutTemplateSync(ctx context.Context, userID uuid.UUID, rec WorkoutTemplateSyncRecord, createdAt, updatedAt time.Time) (WorkoutTemplateSyncRecord, error)
	SoftDeleteWorkoutTemplateSync(ctx context.Context, id, userID uuid.UUID, ts time.Time) (WorkoutTemplateSyncRecord, bool, error)
	PullWorkoutTemplateChanges(ctx context.Context, userID uuid.UUID, cursorTS time.Time, cursorID uuid.UUID, limit int32) ([]WorkoutTemplateSyncRecord, error)

	GetWorkoutSessionByID(ctx context.Context, id uuid.UUID) (WorkoutSessionSyncRecord, uuid.UUID, bool, error)
	UpsertWorkoutSessionSync(ctx context.Context, userID uuid.UUID, rec WorkoutSessionSyncRecord, createdAt, updatedAt time.Time) (WorkoutSessionSyncRecord, error)
	SoftDeleteWorkoutSessionSync(ctx context.Context, id, userID uuid.UUID, ts time.Time) (WorkoutSessionSyncRecord, bool, error)
	PullWorkoutSessionChanges(ctx context.Context, userID uuid.UUID, cursorTS time.Time, cursorID uuid.UUID, limit int32) ([]WorkoutSessionSyncRecord, error)

	GetWorkoutSetByID(ctx context.Context, id uuid.UUID) (WorkoutSetSyncRecord, uuid.UUID, bool, error)
	UpsertWorkoutSetSync(ctx context.Context, userID uuid.UUID, rec WorkoutSetSyncRecord, createdAt, updatedAt time.Time) (WorkoutSetSyncRecord, error)
	SoftDeleteWorkoutSetSync(ctx context.Context, id, userID uuid.UUID, ts time.Time) (WorkoutSetSyncRecord, bool, error)
	PullWorkoutSetChanges(ctx context.Context, userID uuid.UUID, cursorTS time.Time, cursorID uuid.UUID, limit int32) ([]WorkoutSetSyncRecord, error)

	GetPersonalRecordByID(ctx context.Context, id uuid.UUID) (PersonalRecordSyncRecord, uuid.UUID, bool, error)
	UpsertPersonalRecordSync(ctx context.Context, userID uuid.UUID, rec PersonalRecordSyncRecord, createdAt, updatedAt time.Time) (PersonalRecordSyncRecord, error)
	SoftDeletePersonalRecordSync(ctx context.Context, id, userID uuid.UUID, ts time.Time) (PersonalRecordSyncRecord, bool, error)
	PullPersonalRecordChanges(ctx context.Context, userID uuid.UUID, cursorTS time.Time, cursorID uuid.UUID, limit int32) ([]PersonalRecordSyncRecord, error)
}
