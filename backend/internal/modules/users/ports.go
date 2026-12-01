package users

import (
	"context"
	"errors"
	"fmt"
	"time"

	"github.com/google/uuid"
)

const (
	// PlanTierFree identifies the default free entitlement tier.
	PlanTierFree = "free"
	// PlanTierVIP identifies the IRON VIP unlimited entitlement tier.
	PlanTierVIP = "vip"

	// FreeMaxCustomExercises is the mandatory server-enforced limit on custom exercises for free users.
	FreeMaxCustomExercises = 6
	// FreeMaxCustomWorkouts is the mandatory server-enforced limit on custom workout templates for free users.
	FreeMaxCustomWorkouts = 4
)

var (
	// ErrEntitlementLimitReached is returned when a free-tier user exceeds their server quota.
	ErrEntitlementLimitReached = errors.New("entitlement limit reached for current plan tier")
	// ErrNotFound indicates the requested user resource does not exist or is soft-deleted.
	ErrNotFound = errors.New("user resource not found")
	// ErrForbidden indicates an ownership or authorization violation.
	ErrForbidden = errors.New("forbidden user resource access")
	// ErrHandleTaken indicates the requested @handle is already in use case-insensitively.
	ErrHandleTaken = errors.New("handle already taken")
	// ErrEmailTaken indicates the requested email is already registered.
	ErrEmailTaken = errors.New("email already taken")
	// ErrValidation indicates domain input validation failed.
	ErrValidation = errors.New("user validation error")
)

// ValidationError wraps a user validation failure with optional field details.
type ValidationError struct {
	Message string
	Details map[string]any
}

// Error implements error.
func (e *ValidationError) Error() string {
	return e.Message
}

// Unwrap allows errors.Is(err, ErrValidation).
func (e *ValidationError) Unwrap() error {
	return ErrValidation
}

func newValidationError(msg string, details map[string]any) error {
	return fmt.Errorf("%w: %w", ErrValidation, &ValidationError{Message: msg, Details: details})
}

// EntitlementQuota models server-enforced creation limits for a user.
type EntitlementQuota struct {
	UserID             uuid.UUID
	PlanTier           string
	MaxCustomExercises *int32
	MaxCustomWorkouts  *int32
}

// ValidateCustomExerciseCreation enforces the server-side custom exercise limit.
func (q EntitlementQuota) ValidateCustomExerciseCreation(currentCount int64) error {
	if q.PlanTier == PlanTierVIP {
		return nil
	}
	limit := int64(FreeMaxCustomExercises)
	if q.MaxCustomExercises != nil {
		limit = int64(*q.MaxCustomExercises)
	}
	if currentCount >= limit {
		return ErrEntitlementLimitReached
	}
	return nil
}

// ValidateCustomWorkoutCreation enforces the server-side custom workout template limit.
func (q EntitlementQuota) ValidateCustomWorkoutCreation(currentCount int64) error {
	if q.PlanTier == PlanTierVIP {
		return nil
	}
	limit := int64(FreeMaxCustomWorkouts)
	if q.MaxCustomWorkouts != nil {
		limit = int64(*q.MaxCustomWorkouts)
	}
	if currentCount >= limit {
		return ErrEntitlementLimitReached
	}
	return nil
}

// EntitlementReader exposes read-only entitlement checks to other modules (e.g. training, social).
type EntitlementReader interface {
	GetEntitlementQuota(ctx context.Context, userID uuid.UUID) (EntitlementQuota, error)
	IsHandleAvailable(ctx context.Context, handle string) (bool, error)
}

// MealSlotOwnershipChecker verifies whether a meal_slot_id belongs to a given user.
type MealSlotOwnershipChecker interface {
	OwnsActiveMealSlot(ctx context.Context, userID, mealSlotID uuid.UUID) (bool, error)
}

// ProvisionUserInput contains initial account fields required when creating a user via auth.
type ProvisionUserInput struct {
	ID          uuid.UUID
	Email       string
	DisplayName string
}

// Provisioner exposes transactional user creation and lookup to the auth module.
type Provisioner interface {
	ProvisionUser(ctx context.Context, input ProvisionUserInput) (UserProfile, error)
	GetProfile(ctx context.Context, userID uuid.UUID) (UserProfile, error)
	FindUserIDByEmail(ctx context.Context, email string) (uuid.UUID, error)
}

// UserEntitlements matches #/components/schemas/UserEntitlements in /contracts/openapi.yaml.
type UserEntitlements struct {
	PlanTier           string `json:"plan_tier"`
	MaxCustomExercises *int   `json:"max_custom_exercises"`
	MaxCustomWorkouts  *int   `json:"max_custom_workouts"`
	ValidUntilMs       *int64 `json:"valid_until_ms"`
}

// UserProfile matches #/components/schemas/UserProfile in /contracts/openapi.yaml.
type UserProfile struct {
	ID              uuid.UUID        `json:"id"`
	Email           string           `json:"email"`
	DisplayName     string           `json:"display_name"`
	Handle          string           `json:"handle"`
	Bio             string           `json:"bio"`
	Specialty       string           `json:"specialty"`
	AvatarPreset    *string          `json:"avatar_preset"`
	AvatarURL       *string          `json:"avatar_url"`
	BirthDate       *string          `json:"birth_date"`
	AgeYears        *int             `json:"age_years"`
	BiologicalSex   *string          `json:"biological_sex"`
	HeightCm        *float64         `json:"height_cm"`
	StartWeightKg   *float64         `json:"start_weight_kg"`
	GoalWeightKg    *float64         `json:"goal_weight_kg"`
	CurrentWeightKg *float64         `json:"current_weight_kg"`
	BMI             *float64         `json:"bmi"`
	Entitlements    UserEntitlements `json:"entitlements"`
	Version         int32            `json:"version"`
	CreatedAtMs     int64            `json:"created_at_ms"`
	UpdatedAtMs     int64            `json:"updated_at_ms"`
}

// UpdateUserProfileInput models partial updates to a user's profile.
type UpdateUserProfileInput struct {
	DisplayName   *string
	Handle        *string
	Bio           *string
	Specialty     *string
	AvatarPreset  *string
	ClearPreset   bool
	BirthDate     *string
	ClearBirth    bool
	BiologicalSex *string
	ClearSex      bool
	HeightCm      *float64
	ClearHeight   bool
	StartWeightKg *float64
	ClearStartWt  bool
	GoalWeightKg  *float64
	ClearGoalWt   bool
}

// HandleAvailability matches #/components/schemas/HandleAvailabilityResponse.
type HandleAvailability struct {
	Handle           string  `json:"handle"`
	NormalizedHandle string  `json:"normalized_handle"`
	Available        bool    `json:"available"`
	Reason           *string `json:"reason"`
}

// UserMealSlot matches #/components/schemas/UserMealSlot.
type UserMealSlot struct {
	ID          uuid.UUID `json:"id"`
	SlotIndex   int       `json:"slot_index"`
	Name        string    `json:"name"`
	Version     int32     `json:"version"`
	CreatedAtMs int64     `json:"created_at_ms"`
	UpdatedAtMs int64     `json:"updated_at_ms"`
	DeletedAtMs *int64    `json:"deleted_at_ms"`
}

// UpsertMealSlotInput matches #/components/schemas/UpsertMealSlotInput.
type UpsertMealSlotInput struct {
	ID        uuid.UUID `json:"id"`
	SlotIndex int       `json:"slot_index"`
	Name      string    `json:"name"`
}

// NutritionGoals matches #/components/schemas/NutritionGoals.
type NutritionGoals struct {
	ID                  uuid.UUID `json:"id"`
	TargetKcal          int32     `json:"target_kcal"`
	MaintenanceKcal     int32     `json:"maintenance_kcal"`
	DietType            string    `json:"diet_type"`
	ProteinPct          int       `json:"protein_pct"`
	CarbsPct            int       `json:"carbs_pct"`
	FatsPct             int       `json:"fats_pct"`
	LockedMacro         *string   `json:"locked_macro"`
	ExerciseDaysPerWeek int       `json:"exercise_days_per_week"`
	GoalDeltaPct        float64   `json:"goal_delta_pct"`
	WaterGoalMl         int32     `json:"water_goal_ml"`
	BMRKcal             *int      `json:"bmr_kcal,omitempty"`
	Version             int32     `json:"version"`
	CreatedAtMs         int64     `json:"created_at_ms"`
	UpdatedAtMs         int64     `json:"updated_at_ms"`
	DeletedAtMs         *int64    `json:"deleted_at_ms"`
}

// UpsertNutritionGoalsInput matches #/components/schemas/UpsertNutritionGoalsRequest.
type UpsertNutritionGoalsInput struct {
	ID                  uuid.UUID `json:"id"`
	TargetKcal          int32     `json:"target_kcal"`
	MaintenanceKcal     int32     `json:"maintenance_kcal"`
	DietType            string    `json:"diet_type"`
	ProteinPct          int       `json:"protein_pct"`
	CarbsPct            int       `json:"carbs_pct"`
	FatsPct             int       `json:"fats_pct"`
	LockedMacro         *string   `json:"locked_macro"`
	ExerciseDaysPerWeek int       `json:"exercise_days_per_week"`
	GoalDeltaPct        float64   `json:"goal_delta_pct"`
	WaterGoalMl         int32     `json:"water_goal_ml"`
}

// WeightEntry matches #/components/schemas/WeightEntry.
type WeightEntry struct {
	ID             uuid.UUID `json:"id"`
	WeightKg       float64   `json:"weight_kg"`
	LoggedDate     string    `json:"logged_date"`
	RecordedAtMs   int64     `json:"recorded_at_ms"`
	ContextTag     string    `json:"context_tag"`
	Note           *string   `json:"note"`
	ExternalSource *string   `json:"external_source"`
	Version        int32     `json:"version"`
	CreatedAtMs    int64     `json:"created_at_ms"`
	UpdatedAtMs    int64     `json:"updated_at_ms"`
	DeletedAtMs    *int64    `json:"deleted_at_ms"`
}

// UpsertWeightEntryInput matches #/components/schemas/UpsertWeightEntryRequest.
type UpsertWeightEntryInput struct {
	ID           uuid.UUID `json:"id"`
	WeightKg     float64   `json:"weight_kg"`
	LoggedDate   string    `json:"logged_date"`
	RecordedAtMs int64     `json:"recorded_at_ms"`
	ContextTag   string    `json:"context_tag"`
	Note         *string   `json:"note"`
}

// WeightHistory matches #/components/schemas/WeightHistoryResponse.
type WeightHistory struct {
	Items []WeightEntry `json:"items"`
	MinKg *float64      `json:"min_kg"`
	AvgKg *float64      `json:"avg_kg"`
	MaxKg *float64      `json:"max_kg"`
}

// UserPreferences matches #/components/schemas/UserPreferences.
type UserPreferences struct {
	ID                   uuid.UUID `json:"id"`
	WeightUnit           string    `json:"weight_unit"`
	HeightUnit           string    `json:"height_unit"`
	FoodUnit             string    `json:"food_unit"`
	EnergyUnit           string    `json:"energy_unit"`
	WaterUnit            string    `json:"water_unit"`
	TimeFormat           string    `json:"time_format"`
	WeekStart            string    `json:"week_start"`
	DecimalSeparator     string    `json:"decimal_separator"`
	DefaultWaterStepMl   int32     `json:"default_water_step_ml"`
	MealReminderEnabled  bool      `json:"meal_reminder_enabled"`
	MealReminderTime     string    `json:"meal_reminder_time"`
	WaterReminderEnabled bool      `json:"water_reminder_enabled"`
	HealthSyncEnabled    bool      `json:"health_sync_enabled"`
	Version              int32     `json:"version"`
	CreatedAtMs          int64     `json:"created_at_ms"`
	UpdatedAtMs          int64     `json:"updated_at_ms"`
	DeletedAtMs          *int64    `json:"deleted_at_ms"`
}

// UpsertUserPreferencesInput matches #/components/schemas/UpsertUserPreferencesRequest.
type UpsertUserPreferencesInput struct {
	ID                   uuid.UUID `json:"id"`
	WeightUnit           string    `json:"weight_unit"`
	HeightUnit           string    `json:"height_unit"`
	FoodUnit             string    `json:"food_unit"`
	EnergyUnit           string    `json:"energy_unit"`
	WaterUnit            string    `json:"water_unit"`
	TimeFormat           string    `json:"time_format"`
	WeekStart            string    `json:"week_start"`
	DecimalSeparator     string    `json:"decimal_separator"`
	DefaultWaterStepMl   int32     `json:"default_water_step_ml"`
	MealReminderEnabled  bool      `json:"meal_reminder_enabled"`
	MealReminderTime     string    `json:"meal_reminder_time"`
	WaterReminderEnabled bool      `json:"water_reminder_enabled"`
	HealthSyncEnabled    bool      `json:"health_sync_enabled"`
}

// UserRecord represents an internal domain user row returned by the users repository.
type UserRecord struct {
	ID            uuid.UUID
	Email         string
	Handle        string
	DisplayName   string
	Bio           string
	Specialty     string
	AvatarPreset  *string
	AvatarURL     *string
	BirthDate     *string
	BiologicalSex *string
	HeightCm      *float64
	StartWeightKg *float64
	GoalWeightKg  *float64
	CreatedAt     time.Time
	UpdatedAt     time.Time
	DeletedAt     *time.Time
	Version       int32
}
