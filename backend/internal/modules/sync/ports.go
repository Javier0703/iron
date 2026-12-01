package sync

import (
	"context"
	"encoding/json"
	"errors"
	"time"

	"github.com/google/uuid"
)

const (
	// EntityUserProfile identifies the user_profile sync entity.
	EntityUserProfile = "user_profile"
	// EntityUserPreferences identifies the user_preferences sync entity.
	EntityUserPreferences = "user_preferences"
	// EntityUserMealSlot identifies the user_meal_slot sync entity.
	EntityUserMealSlot = "user_meal_slot"
	// EntityNutritionGoal identifies the nutrition_goal sync entity.
	EntityNutritionGoal = "nutrition_goal"
	// EntityWeightEntry identifies the weight_entry sync entity.
	EntityWeightEntry = "weight_entry"
	// EntityFoodItem identifies the food_item sync entity.
	EntityFoodItem = "food_item"
	// EntityRecipe identifies the recipe sync entity.
	EntityRecipe = "recipe"
	// EntityDiaryEntry identifies the diary_entry sync entity.
	EntityDiaryEntry = "diary_entry"
	// EntityWaterLog identifies the water_log sync entity.
	EntityWaterLog = "water_log"
	// EntityExercise identifies the exercise sync entity.
	EntityExercise = "exercise"
	// EntityTrainingPlan identifies the training_plan sync entity.
	EntityTrainingPlan = "training_plan"
	// EntityWorkoutTemplate identifies the workout_template sync entity.
	EntityWorkoutTemplate = "workout_template"
	// EntityWorkoutSession identifies the workout_session sync entity.
	EntityWorkoutSession = "workout_session"
	// EntityWorkoutSet identifies the workout_set sync entity.
	EntityWorkoutSet = "workout_set"
	// EntityPersonalRecord identifies the personal_record sync entity.
	EntityPersonalRecord = "personal_record"
	// EntityDailyActivityMetric identifies the daily_activity_metric sync entity.
	EntityDailyActivityMetric = "daily_activity_metric"

	// OpUpsert applies a create or update mutation.
	OpUpsert = "UPSERT"
	// OpDelete applies a soft-delete tombstone mutation.
	OpDelete = "DELETE"

	// StatusApplied indicates the mutation was persisted.
	StatusApplied = "applied"
	// StatusDuplicateIgnored indicates the operation_id was already processed earlier for this user.
	StatusDuplicateIgnored = "duplicate_ignored"
	// StatusStaleConflict indicates the server holds a newer version under Last-Write-Wins.
	StatusStaleConflict = "stale_conflict"
	// StatusRejected indicates domain validation, ownership, or entitlement rejection.
	StatusRejected = "rejected"
)

var (
	// ErrValidation indicates malformed sync push or pull parameters.
	ErrValidation = errors.New("sync validation error")
)

// OperationReceipt represents an idempotency record for /api/v1/sync/push.
type OperationReceipt struct {
	OperationID   uuid.UUID
	UserID        uuid.UUID
	EntityType    string
	EntityID      uuid.UUID
	OpType        string
	Status        string
	ServerVersion int32
	ProcessedAt   time.Time
}

// IdempotencyStore manages deduplication of offline client operations.
type IdempotencyStore interface {
	RecordOperation(ctx context.Context, receipt OperationReceipt) error
}

// PushOperation matches #/components/schemas/SyncPushOperation in /contracts/openapi.yaml.
type PushOperation struct {
	OperationID       uuid.UUID       `json:"operation_id"`
	EntityType        string          `json:"entity_type"`
	EntityID          uuid.UUID       `json:"entity_id"`
	OpType            string          `json:"op_type"`
	BaseVersion       int             `json:"base_version"`
	ClientUpdatedAtMs int64           `json:"client_updated_at_ms"`
	Payload           json.RawMessage `json:"payload"`
}

// PushResultItem matches #/components/schemas/SyncPushResultItem in /contracts/openapi.yaml.
type PushResultItem struct {
	OperationID       uuid.UUID      `json:"operation_id"`
	EntityID          uuid.UUID      `json:"entity_id"`
	Status            string         `json:"status"`
	ServerVersion     int32          `json:"server_version"`
	ServerUpdatedAtMs int64          `json:"server_updated_at_ms"`
	ErrorCode         *string        `json:"error_code"`
	ServerSnapshot    map[string]any `json:"server_snapshot"`
}

// PushResponse matches #/components/schemas/SyncPushResponse in /contracts/openapi.yaml.
type PushResponse struct {
	Results      []PushResultItem `json:"results"`
	ServerTimeMs int64            `json:"server_time_ms"`
}

// ChangeRecord matches #/components/schemas/SyncChangeRecord in /contracts/openapi.yaml.
type ChangeRecord struct {
	EntityType  string         `json:"entity_type"`
	EntityID    uuid.UUID      `json:"entity_id"`
	Version     int32          `json:"version"`
	UpdatedAt   string         `json:"updated_at"`
	UpdatedAtMs int64          `json:"updated_at_ms"`
	DeletedAtMs *int64         `json:"deleted_at_ms"`
	IsDeleted   bool           `json:"is_deleted"`
	Data        map[string]any `json:"data"`
}

// PullResponse matches #/components/schemas/SyncPullResponse in /contracts/openapi.yaml.
type PullResponse struct {
	Changes      []ChangeRecord `json:"changes"`
	NextCursorTS *string        `json:"next_cursor_ts"`
	NextCursorID *uuid.UUID     `json:"next_cursor_id"`
	HasMore      bool           `json:"has_more"`
	ServerTimeMs int64          `json:"server_time_ms"`
}

// EntitySyncHandler decouples the sync orchestrator from module-internal SQL tables.
type EntitySyncHandler interface {
	EntityType() string
	ApplyOperation(ctx context.Context, userID uuid.UUID, op PushOperation) (PushResultItem, error)
	PullChanges(ctx context.Context, userID uuid.UUID, cursorTS time.Time, cursorID uuid.UUID, limit int) ([]ChangeRecord, error)
}
