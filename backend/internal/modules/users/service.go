package users

import (
	"context"
	"crypto/rand"
	"encoding/hex"
	"errors"
	"fmt"
	"math"
	"regexp"
	"strings"
	"time"
	"unicode/utf8"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/Javier0703/iron/backend/internal/platform/database"
	"github.com/Javier0703/iron/backend/internal/platform/timeutil"
)

var (
	handleRegex      = regexp.MustCompile(`^[a-zA-Z0-9_]{3,24}$`)
	reminderTimeRx   = regexp.MustCompile(`^([01][0-9]|2[0-3]):[0-5][0-9]$`)
	reservedHandles  = map[string]struct{}{"admin": {}, "root": {}, "iron": {}, "support": {}, "system": {}, "api": {}, "official": {}, "staff": {}, "null": {}}
	validSpecialties = map[string]struct{}{"hypertrophy": {}, "strength": {}, "hybrid": {}, "general": {}}
	validSexes       = map[string]struct{}{"male": {}, "female": {}}
	validDietTypes   = map[string]struct{}{"balanced": {}, "high_protein": {}, "ketogenic": {}, "low_carb": {}, "custom": {}}
	validLockedMacro = map[string]struct{}{"protein": {}, "carbs": {}, "fats": {}}
	validContextTags = map[string]struct{}{"fasted": {}, "post_workout": {}, "morning": {}, "evening": {}, "other": {}}
)

// RepositoryPort abstracts PostgreSQL persistence for the users service.
type RepositoryPort interface {
	Pool() *pgxpool.Pool
	GetEntitlementQuota(ctx context.Context, userID uuid.UUID) (EntitlementQuota, error)
	GetEntitlements(ctx context.Context, userID uuid.UUID) (UserEntitlements, error)
	IsHandleAvailable(ctx context.Context, handle string) (bool, error)
	IsHandleTakenByOther(ctx context.Context, userID uuid.UUID, handle string) (bool, error)
	GetUserByID(ctx context.Context, userID uuid.UUID) (UserRecord, error)
	GetUserByIDIncludeDeleted(ctx context.Context, userID uuid.UUID) (UserRecord, error)
	GetUserByEmail(ctx context.Context, email string) (UserRecord, error)
	InsertUser(ctx context.Context, id uuid.UUID, email, handle, displayName string, now time.Time) (UserRecord, error)
	UpdateUserProfile(ctx context.Context, rec UserRecord, updatedAt time.Time) (UserRecord, error)
	UpdateUserHandle(ctx context.Context, userID uuid.UUID, handle string, updatedAt time.Time) (UserRecord, error)
	PullUserProfileChanges(ctx context.Context, userID uuid.UUID, cursorTS time.Time, cursorID uuid.UUID, limit int32) ([]UserRecord, error)
	InsertFreeEntitlement(ctx context.Context, id, userID uuid.UUID, now time.Time) (UserEntitlements, error)
	GetUserPreferencesByUserID(ctx context.Context, userID uuid.UUID) (UserPreferences, error)
	GetUserPreferencesByID(ctx context.Context, id uuid.UUID) (UserPreferences, uuid.UUID, error)
	UpsertUserPreferences(ctx context.Context, userID uuid.UUID, in UpsertUserPreferencesInput, updatedAt time.Time) (UserPreferences, error)
	SoftDeleteUserPreferences(ctx context.Context, id, userID uuid.UUID, ts time.Time) (int64, error)
	PullUserPreferencesChanges(ctx context.Context, userID uuid.UUID, cursorTS time.Time, cursorID uuid.UUID, limit int32) ([]UserPreferences, error)
	ListActiveMealSlots(ctx context.Context, userID uuid.UUID) ([]UserMealSlot, error)
	OwnsActiveMealSlot(ctx context.Context, userID, mealSlotID uuid.UUID) (bool, error)
	GetMealSlotByID(ctx context.Context, id uuid.UUID) (UserMealSlot, uuid.UUID, error)
	ReplaceMealSlots(ctx context.Context, userID uuid.UUID, items []UpsertMealSlotInput, now time.Time) ([]UserMealSlot, error)
	UpsertMealSlotSync(ctx context.Context, userID uuid.UUID, id uuid.UUID, slotIndex int, name string, createdAt, updatedAt time.Time) (UserMealSlot, error)
	SoftDeleteMealSlotSync(ctx context.Context, id, userID uuid.UUID, ts time.Time) (int64, error)
	PullMealSlotChanges(ctx context.Context, userID uuid.UUID, cursorTS time.Time, cursorID uuid.UUID, limit int32) ([]UserMealSlot, error)
	GetNutritionGoalsByUserID(ctx context.Context, userID uuid.UUID) (NutritionGoals, error)
	GetNutritionGoalByID(ctx context.Context, id uuid.UUID) (NutritionGoals, uuid.UUID, error)
	UpsertNutritionGoals(ctx context.Context, userID uuid.UUID, in UpsertNutritionGoalsInput, updatedAt time.Time) (NutritionGoals, error)
	SoftDeleteNutritionGoalSync(ctx context.Context, id, userID uuid.UUID, ts time.Time) (int64, error)
	PullNutritionGoalChanges(ctx context.Context, userID uuid.UUID, cursorTS time.Time, cursorID uuid.UUID, limit int32) ([]NutritionGoals, error)
	ListWeightEntries(ctx context.Context, userID uuid.UUID, fromDate, toDate time.Time) ([]WeightEntry, error)
	GetLatestWeightKg(ctx context.Context, userID uuid.UUID) (*float64, error)
	GetWeightEntryByID(ctx context.Context, id uuid.UUID) (WeightEntry, uuid.UUID, error)
	InsertWeightEntry(ctx context.Context, userID uuid.UUID, in UpsertWeightEntryInput, now time.Time) (WeightEntry, error)
	UpdateWeightEntry(ctx context.Context, userID, entryID uuid.UUID, in UpsertWeightEntryInput, updatedAt time.Time) (WeightEntry, error)
	SoftDeleteWeightEntry(ctx context.Context, userID, entryID uuid.UUID, ts time.Time) error
	UpsertWeightEntrySync(ctx context.Context, userID uuid.UUID, in UpsertWeightEntryInput, extSource string, createdAt, updatedAt time.Time) (WeightEntry, error)
	SoftDeleteWeightEntrySync(ctx context.Context, id, userID uuid.UUID, ts time.Time) (WeightEntry, error)
	PullWeightEntryChanges(ctx context.Context, userID uuid.UUID, cursorTS time.Time, cursorID uuid.UUID, limit int32) ([]WeightEntry, error)
}

// Service implements business rules for user profiles, preferences, meal slots, Mifflin-St Jeor goals, weight logs, and entitlements.
type Service struct {
	repo RepositoryPort
	now  func() time.Time
}

// NewService constructs a users Service.
func NewService(repo RepositoryPort) *Service {
	return &Service{
		repo: repo,
		now:  timeutil.NowUTC,
	}
}

// GetEntitlementQuota exposes server-side entitlement limits for cross-module checks.
func (s *Service) GetEntitlementQuota(ctx context.Context, userID uuid.UUID) (EntitlementQuota, error) {
	return s.repo.GetEntitlementQuota(ctx, userID)
}

// IsHandleAvailable implements EntitlementReader.
func (s *Service) IsHandleAvailable(ctx context.Context, handle string) (bool, error) {
	normalized := strings.ToLower(strings.TrimPrefix(strings.TrimSpace(handle), "@"))
	if !handleRegex.MatchString(normalized) {
		return false, nil
	}
	if _, reserved := reservedHandles[normalized]; reserved {
		return false, nil
	}
	return s.repo.IsHandleAvailable(ctx, normalized)
}

// OwnsActiveMealSlot implements MealSlotOwnershipChecker.
func (s *Service) OwnsActiveMealSlot(ctx context.Context, userID, mealSlotID uuid.UUID) (bool, error) {
	return s.repo.OwnsActiveMealSlot(ctx, userID, mealSlotID)
}

// FindUserIDByEmail implements Provisioner.
func (s *Service) FindUserIDByEmail(ctx context.Context, email string) (uuid.UUID, error) {
	rec, err := s.repo.GetUserByEmail(ctx, strings.ToLower(strings.TrimSpace(email)))
	if err != nil {
		return uuid.Nil, err
	}
	return rec.ID, nil
}

// ProvisionUser creates a new user along with default entitlements, preferences, 4 meal slots, and nutrition goals atomically.
func (s *Service) ProvisionUser(ctx context.Context, input ProvisionUserInput) (UserProfile, error) {
	email := strings.ToLower(strings.TrimSpace(input.Email))
	displayName := strings.TrimSpace(input.DisplayName)
	if displayName == "" {
		displayName = "Atleta IRON"
	}
	if utf8.RuneCountInString(displayName) < 2 {
		displayName = "Atleta IRON"
	}
	if utf8.RuneCountInString(displayName) > 60 {
		displayName = string([]rune(displayName)[:60])
	}

	userID := input.ID
	if userID == uuid.Nil {
		var err error
		userID, err = newUUIDv7()
		if err != nil {
			return UserProfile{}, fmt.Errorf("users.ProvisionUser uuid: %w", err)
		}
	}

	var profile UserProfile
	err := database.RunInTx(ctx, s.repo.Pool(), func(txCtx context.Context) error {
		now := timeutil.TruncateMillisUTC(s.now())

		handle, err := s.generateUniqueHandle(txCtx, email, displayName)
		if err != nil {
			return err
		}

		userRec, err := s.repo.InsertUser(txCtx, userID, email, handle, displayName, now)
		if err != nil {
			return err
		}

		entID, err := newUUIDv7()
		if err != nil {
			return err
		}
		entitlements, err := s.repo.InsertFreeEntitlement(txCtx, entID, userID, now)
		if err != nil {
			return err
		}

		prefID, err := newUUIDv7()
		if err != nil {
			return err
		}
		if _, err := s.repo.UpsertUserPreferences(txCtx, userID, UpsertUserPreferencesInput{
			ID:                   prefID,
			WeightUnit:           "kg",
			HeightUnit:           "cm",
			FoodUnit:             "g",
			EnergyUnit:           "kcal",
			WaterUnit:            "ml",
			TimeFormat:           "24h",
			WeekStart:            "monday",
			DecimalSeparator:     "comma",
			DefaultWaterStepMl:   250,
			MealReminderEnabled:  false,
			MealReminderTime:     "14:00",
			WaterReminderEnabled: false,
			HealthSyncEnabled:    false,
		}, now); err != nil {
			return err
		}

		defaultMeals := []string{"Desayuno", "Comida", "Merienda", "Cena"}
		slots := make([]UpsertMealSlotInput, 0, len(defaultMeals))
		for idx, name := range defaultMeals {
			slotID, idErr := newUUIDv7()
			if idErr != nil {
				return idErr
			}
			slots = append(slots, UpsertMealSlotInput{
				ID:        slotID,
				SlotIndex: idx,
				Name:      name,
			})
		}
		if _, err := s.repo.ReplaceMealSlots(txCtx, userID, slots, now); err != nil {
			return err
		}

		goalsID, err := newUUIDv7()
		if err != nil {
			return err
		}
		if _, err := s.repo.UpsertNutritionGoals(txCtx, userID, UpsertNutritionGoalsInput{
			ID:                  goalsID,
			TargetKcal:          2200,
			MaintenanceKcal:     2200,
			DietType:            "balanced",
			ProteinPct:          30,
			CarbsPct:            40,
			FatsPct:             30,
			LockedMacro:         nil,
			ExerciseDaysPerWeek: 4,
			GoalDeltaPct:        0,
			WaterGoalMl:         2500,
		}, now); err != nil {
			return err
		}

		profile = s.assembleUserProfile(userRec, entitlements, nil)
		return nil
	})
	if err != nil {
		return UserProfile{}, err
	}
	return profile, nil
}

// GetProfile returns the authenticated user's profile with server-side entitlements, current weight, age, and BMI.
func (s *Service) GetProfile(ctx context.Context, userID uuid.UUID) (UserProfile, error) {
	rec, err := s.repo.GetUserByID(ctx, userID)
	if err != nil {
		return UserProfile{}, err
	}
	entitlements, err := s.repo.GetEntitlements(ctx, userID)
	if err != nil {
		return UserProfile{}, err
	}
	latestWeight, err := s.repo.GetLatestWeightKg(ctx, userID)
	if err != nil {
		return UserProfile{}, err
	}
	return s.assembleUserProfile(rec, entitlements, latestWeight), nil
}

// UpdateProfile updates profile details, @handle, or SI body metrics.
func (s *Service) UpdateProfile(ctx context.Context, userID uuid.UUID, input UpdateUserProfileInput) (UserProfile, error) {
	var out UserProfile
	err := database.RunInTx(ctx, s.repo.Pool(), func(txCtx context.Context) error {
		rec, err := s.repo.GetUserByID(txCtx, userID)
		if err != nil {
			return err
		}

		if input.DisplayName != nil {
			name := strings.TrimSpace(*input.DisplayName)
			n := utf8.RuneCountInString(name)
			if n < 2 || n > 60 {
				return newValidationError("display_name must be between 2 and 60 characters", map[string]any{"field": "display_name"})
			}
			rec.DisplayName = name
		}

		if input.Handle != nil {
			normalized, valErr := validateHandle(*input.Handle)
			if valErr != nil {
				return valErr
			}
			taken, chkErr := s.repo.IsHandleTakenByOther(txCtx, userID, normalized)
			if chkErr != nil {
				return chkErr
			}
			if taken {
				return ErrHandleTaken
			}
			rec.Handle = normalized
		}

		if input.Bio != nil {
			bio := strings.TrimSpace(*input.Bio)
			if utf8.RuneCountInString(bio) > 180 {
				return newValidationError("bio must be at most 180 characters", map[string]any{"field": "bio"})
			}
			rec.Bio = bio
		}

		if input.Specialty != nil {
			spec := strings.TrimSpace(*input.Specialty)
			if _, ok := validSpecialties[spec]; !ok {
				return newValidationError("invalid specialty", map[string]any{"field": "specialty"})
			}
			rec.Specialty = spec
		}

		if input.ClearPreset {
			rec.AvatarPreset = nil
		} else if input.AvatarPreset != nil {
			v := strings.TrimSpace(*input.AvatarPreset)
			if utf8.RuneCountInString(v) > 64 {
				return newValidationError("avatar_preset must be at most 64 characters", map[string]any{"field": "avatar_preset"})
			}
			if v == "" {
				rec.AvatarPreset = nil
			} else {
				rec.AvatarPreset = &v
			}
		}

		if input.ClearBirth {
			rec.BirthDate = nil
		} else if input.BirthDate != nil {
			parsed, parseErr := time.Parse("2006-01-02", strings.TrimSpace(*input.BirthDate))
			if parseErr != nil {
				return newValidationError("birth_date must be YYYY-MM-DD", map[string]any{"field": "birth_date"})
			}
			age := ComputeAgeYears(parsed, s.now())
			if age < 13 || age > 120 {
				return newValidationError("age must be between 13 and 120 years", map[string]any{"field": "birth_date"})
			}
			formatted := parsed.UTC().Format("2006-01-02")
			rec.BirthDate = &formatted
		}

		if input.ClearSex {
			rec.BiologicalSex = nil
		} else if input.BiologicalSex != nil {
			sex := strings.TrimSpace(*input.BiologicalSex)
			if _, ok := validSexes[sex]; !ok {
				return newValidationError("biological_sex must be male or female", map[string]any{"field": "biological_sex"})
			}
			rec.BiologicalSex = &sex
		}

		if input.ClearHeight {
			rec.HeightCm = nil
		} else if input.HeightCm != nil {
			if *input.HeightCm < 80 || *input.HeightCm > 260 {
				return newValidationError("height_cm must be between 80 and 260", map[string]any{"field": "height_cm"})
			}
			v := roundTo2(*input.HeightCm)
			rec.HeightCm = &v
		}

		if input.ClearStartWt {
			rec.StartWeightKg = nil
		} else if input.StartWeightKg != nil {
			if *input.StartWeightKg < 20 || *input.StartWeightKg > 400 {
				return newValidationError("start_weight_kg must be between 20 and 400", map[string]any{"field": "start_weight_kg"})
			}
			v := roundTo2(*input.StartWeightKg)
			rec.StartWeightKg = &v
		}

		if input.ClearGoalWt {
			rec.GoalWeightKg = nil
		} else if input.GoalWeightKg != nil {
			if *input.GoalWeightKg < 20 || *input.GoalWeightKg > 400 {
				return newValidationError("goal_weight_kg must be between 20 and 400", map[string]any{"field": "goal_weight_kg"})
			}
			v := roundTo2(*input.GoalWeightKg)
			rec.GoalWeightKg = &v
		}

		updated, err := s.repo.UpdateUserProfile(txCtx, rec, timeutil.TruncateMillisUTC(s.now()))
		if err != nil {
			return err
		}
		entitlements, err := s.repo.GetEntitlements(txCtx, userID)
		if err != nil {
			return err
		}
		latestWeight, err := s.repo.GetLatestWeightKg(txCtx, userID)
		if err != nil {
			return err
		}
		out = s.assembleUserProfile(updated, entitlements, latestWeight)
		return nil
	})
	if err != nil {
		return UserProfile{}, err
	}
	return out, nil
}

// CheckHandleAvailability checks live case-insensitive availability of rawHandle for userID.
func (s *Service) CheckHandleAvailability(ctx context.Context, userID uuid.UUID, rawHandle string) (HandleAvailability, error) {
	trimmed := strings.TrimPrefix(strings.TrimSpace(rawHandle), "@")
	normalized := strings.ToLower(trimmed)
	if !handleRegex.MatchString(normalized) {
		return HandleAvailability{}, newValidationError("handle must match ^[a-zA-Z0-9_]{3,24}$", map[string]any{"field": "handle"})
	}
	if _, reserved := reservedHandles[normalized]; reserved {
		reason := "reserved_handle"
		return HandleAvailability{
			Handle:           trimmed,
			NormalizedHandle: normalized,
			Available:        false,
			Reason:           &reason,
		}, nil
	}

	takenByOther, err := s.repo.IsHandleTakenByOther(ctx, userID, normalized)
	if err != nil {
		return HandleAvailability{}, err
	}
	if takenByOther {
		reason := "already_taken"
		return HandleAvailability{
			Handle:           trimmed,
			NormalizedHandle: normalized,
			Available:        false,
			Reason:           &reason,
		}, nil
	}

	return HandleAvailability{
		Handle:           trimmed,
		NormalizedHandle: normalized,
		Available:        true,
		Reason:           nil,
	}, nil
}

// UpdateHandle updates the authenticated user's unique case-insensitive @handle.
func (s *Service) UpdateHandle(ctx context.Context, userID uuid.UUID, rawHandle string) (UserProfile, error) {
	normalized, err := validateHandle(rawHandle)
	if err != nil {
		return UserProfile{}, err
	}
	var out UserProfile
	err = database.RunInTx(ctx, s.repo.Pool(), func(txCtx context.Context) error {
		taken, chkErr := s.repo.IsHandleTakenByOther(txCtx, userID, normalized)
		if chkErr != nil {
			return chkErr
		}
		if taken {
			return ErrHandleTaken
		}
		updated, updErr := s.repo.UpdateUserHandle(txCtx, userID, normalized, timeutil.TruncateMillisUTC(s.now()))
		if updErr != nil {
			return updErr
		}
		entitlements, entErr := s.repo.GetEntitlements(txCtx, userID)
		if entErr != nil {
			return entErr
		}
		latestWeight, wtErr := s.repo.GetLatestWeightKg(txCtx, userID)
		if wtErr != nil {
			return wtErr
		}
		out = s.assembleUserProfile(updated, entitlements, latestWeight)
		return nil
	})
	if err != nil {
		return UserProfile{}, err
	}
	return out, nil
}

// ListMealSlots returns active configurable daily meal slots for userID.
func (s *Service) ListMealSlots(ctx context.Context, userID uuid.UUID) ([]UserMealSlot, error) {
	return s.repo.ListActiveMealSlots(ctx, userID)
}

// ReplaceMealSlots validates and replaces the user's 2..8 daily meal slots atomically.
func (s *Service) ReplaceMealSlots(ctx context.Context, userID uuid.UUID, items []UpsertMealSlotInput) ([]UserMealSlot, error) {
	if len(items) < 2 || len(items) > 8 {
		return nil, newValidationError("meal slots must contain between 2 and 8 items", map[string]any{"field": "items"})
	}
	seenIDs := make(map[uuid.UUID]struct{}, len(items))
	seenIndices := make(map[int]struct{}, len(items))
	cleaned := make([]UpsertMealSlotInput, 0, len(items))
	for _, item := range items {
		if item.ID == uuid.Nil {
			return nil, newValidationError("meal slot id is required", map[string]any{"field": "items.id"})
		}
		if _, dup := seenIDs[item.ID]; dup {
			return nil, newValidationError("duplicate meal slot id", map[string]any{"field": "items.id"})
		}
		seenIDs[item.ID] = struct{}{}

		if item.SlotIndex < 0 || item.SlotIndex > 7 {
			return nil, newValidationError("slot_index must be between 0 and 7", map[string]any{"field": "items.slot_index"})
		}
		if _, dup := seenIndices[item.SlotIndex]; dup {
			return nil, newValidationError("duplicate slot_index", map[string]any{"field": "items.slot_index"})
		}
		seenIndices[item.SlotIndex] = struct{}{}

		name := strings.TrimSpace(item.Name)
		n := utf8.RuneCountInString(name)
		if n < 1 || n > 40 {
			return nil, newValidationError("meal slot name must be between 1 and 40 characters", map[string]any{"field": "items.name"})
		}
		cleaned = append(cleaned, UpsertMealSlotInput{
			ID:        item.ID,
			SlotIndex: item.SlotIndex,
			Name:      name,
		})
	}

	var result []UserMealSlot
	err := database.RunInTx(ctx, s.repo.Pool(), func(txCtx context.Context) error {
		var repErr error
		result, repErr = s.repo.ReplaceMealSlots(txCtx, userID, cleaned, timeutil.TruncateMillisUTC(s.now()))
		return repErr
	})
	if err != nil {
		return nil, err
	}
	return result, nil
}

// GetNutritionGoals returns the user's active caloric, macro, water, and Mifflin-St Jeor targets.
func (s *Service) GetNutritionGoals(ctx context.Context, userID uuid.UUID) (NutritionGoals, error) {
	goals, err := s.repo.GetNutritionGoalsByUserID(ctx, userID)
	if err != nil {
		return NutritionGoals{}, err
	}
	goals.BMRKcal = s.computeUserBMR(ctx, userID)
	return goals, nil
}

// UpsertNutritionGoals validates and saves nutrition and hydration goals.
func (s *Service) UpsertNutritionGoals(ctx context.Context, userID uuid.UUID, in UpsertNutritionGoalsInput) (NutritionGoals, error) {
	if err := ValidateNutritionGoalsInput(in); err != nil {
		return NutritionGoals{}, err
	}
	goals, err := s.repo.UpsertNutritionGoals(ctx, userID, in, timeutil.TruncateMillisUTC(s.now()))
	if err != nil {
		return NutritionGoals{}, err
	}
	goals.BMRKcal = s.computeUserBMR(ctx, userID)
	return goals, nil
}

// ValidateNutritionGoalsInput validates Mifflin-St Jeor and macro sum invariants.
func ValidateNutritionGoalsInput(in UpsertNutritionGoalsInput) error {
	if in.ID == uuid.Nil {
		return newValidationError("id is required", map[string]any{"field": "id"})
	}
	if in.TargetKcal < 800 || in.TargetKcal > 10000 {
		return newValidationError("target_kcal must be between 800 and 10000", map[string]any{"field": "target_kcal"})
	}
	if in.MaintenanceKcal < 800 || in.MaintenanceKcal > 10000 {
		return newValidationError("maintenance_kcal must be between 800 and 10000", map[string]any{"field": "maintenance_kcal"})
	}
	if _, ok := validDietTypes[in.DietType]; !ok {
		return newValidationError("invalid diet_type", map[string]any{"field": "diet_type"})
	}
	if in.ProteinPct < 0 || in.ProteinPct > 100 || in.CarbsPct < 0 || in.CarbsPct > 100 || in.FatsPct < 0 || in.FatsPct > 100 {
		return newValidationError("macro percentages must be between 0 and 100", map[string]any{"field": "macros"})
	}
	if in.ProteinPct+in.CarbsPct+in.FatsPct != 100 {
		return newValidationError("protein_pct + carbs_pct + fats_pct must equal 100", map[string]any{"field": "macros"})
	}
	if in.LockedMacro != nil {
		if _, ok := validLockedMacro[*in.LockedMacro]; !ok {
			return newValidationError("invalid locked_macro", map[string]any{"field": "locked_macro"})
		}
	}
	if in.ExerciseDaysPerWeek < 1 || in.ExerciseDaysPerWeek > 7 {
		return newValidationError("exercise_days_per_week must be between 1 and 7", map[string]any{"field": "exercise_days_per_week"})
	}
	if in.GoalDeltaPct < -25 || in.GoalDeltaPct > 25 {
		return newValidationError("goal_delta_pct must be between -25 and 25", map[string]any{"field": "goal_delta_pct"})
	}
	if in.WaterGoalMl < 500 || in.WaterGoalMl > 10000 {
		return newValidationError("water_goal_ml must be between 500 and 10000", map[string]any{"field": "water_goal_ml"})
	}
	return nil
}

// ListWeightEntries lists historical weight entries in kg and computes min/avg/max summary stats.
func (s *Service) ListWeightEntries(ctx context.Context, userID uuid.UUID, fromDate, toDate *time.Time) (WeightHistory, error) {
	now := s.now().UTC()
	from := time.Date(1970, 1, 1, 0, 0, 0, 0, time.UTC)
	to := time.Date(now.Year()+1, 12, 31, 0, 0, 0, 0, time.UTC)
	if fromDate != nil {
		from = fromDate.UTC()
	}
	if toDate != nil {
		to = toDate.UTC()
	}
	if to.Before(from) {
		return WeightHistory{}, newValidationError("to date must be on or after from date", map[string]any{"field": "to"})
	}

	items, err := s.repo.ListWeightEntries(ctx, userID, from, to)
	if err != nil {
		return WeightHistory{}, err
	}

	hist := WeightHistory{Items: items}
	if len(items) == 0 {
		return hist, nil
	}

	minV := items[0].WeightKg
	maxV := items[0].WeightKg
	sum := 0.0
	for _, it := range items {
		if it.WeightKg < minV {
			minV = it.WeightKg
		}
		if it.WeightKg > maxV {
			maxV = it.WeightKg
		}
		sum += it.WeightKg
	}
	avgV := roundTo2(sum / float64(len(items)))
	minR := roundTo2(minV)
	maxR := roundTo2(maxV)
	hist.MinKg = &minR
	hist.AvgKg = &avgV
	hist.MaxKg = &maxR
	return hist, nil
}

// CreateWeightEntry logs a new body weight entry in kg.
func (s *Service) CreateWeightEntry(ctx context.Context, userID uuid.UUID, in UpsertWeightEntryInput) (WeightEntry, error) {
	cleaned, err := ValidateWeightEntryInput(in)
	if err != nil {
		return WeightEntry{}, err
	}
	return s.repo.InsertWeightEntry(ctx, userID, cleaned, timeutil.TruncateMillisUTC(s.now()))
}

// UpdateWeightEntry updates an existing weight entry owned by userID.
func (s *Service) UpdateWeightEntry(ctx context.Context, userID, entryID uuid.UUID, in UpsertWeightEntryInput) (WeightEntry, error) {
	if entryID == uuid.Nil {
		return WeightEntry{}, newValidationError("entryId is required", map[string]any{"field": "entryId"})
	}
	if in.ID == uuid.Nil {
		in.ID = entryID
	}
	if in.ID != entryID {
		return WeightEntry{}, newValidationError("payload id must match path entryId", map[string]any{"field": "id"})
	}
	cleaned, err := ValidateWeightEntryInput(in)
	if err != nil {
		return WeightEntry{}, err
	}
	return s.repo.UpdateWeightEntry(ctx, userID, entryID, cleaned, timeutil.TruncateMillisUTC(s.now()))
}

// DeleteWeightEntry soft-deletes a weight entry owned by userID.
func (s *Service) DeleteWeightEntry(ctx context.Context, userID, entryID uuid.UUID) error {
	return s.repo.SoftDeleteWeightEntry(ctx, userID, entryID, timeutil.TruncateMillisUTC(s.now()))
}

// ValidateWeightEntryInput validates SI weight bounds, date, context tag, and note length.
func ValidateWeightEntryInput(in UpsertWeightEntryInput) (UpsertWeightEntryInput, error) {
	if in.ID == uuid.Nil {
		return UpsertWeightEntryInput{}, newValidationError("id is required", map[string]any{"field": "id"})
	}
	if math.IsNaN(in.WeightKg) || math.IsInf(in.WeightKg, 0) || in.WeightKg < 20 || in.WeightKg > 400 {
		return UpsertWeightEntryInput{}, newValidationError("weight_kg must be between 20 and 400", map[string]any{"field": "weight_kg"})
	}
	if _, err := time.Parse("2006-01-02", strings.TrimSpace(in.LoggedDate)); err != nil {
		return UpsertWeightEntryInput{}, newValidationError("logged_date must be YYYY-MM-DD", map[string]any{"field": "logged_date"})
	}
	if in.RecordedAtMs <= 0 {
		return UpsertWeightEntryInput{}, newValidationError("recorded_at_ms must be positive", map[string]any{"field": "recorded_at_ms"})
	}
	if _, ok := validContextTags[in.ContextTag]; !ok {
		return UpsertWeightEntryInput{}, newValidationError("invalid context_tag", map[string]any{"field": "context_tag"})
	}
	var note *string
	if in.Note != nil {
		trimmed := strings.TrimSpace(*in.Note)
		if utf8.RuneCountInString(trimmed) > 200 {
			return UpsertWeightEntryInput{}, newValidationError("note must be at most 200 characters", map[string]any{"field": "note"})
		}
		if trimmed != "" {
			note = &trimmed
		}
	}
	in.WeightKg = roundTo2(in.WeightKg)
	in.LoggedDate = strings.TrimSpace(in.LoggedDate)
	in.Note = note
	return in, nil
}

// GetPreferences returns UI display unit preferences and reminder settings.
func (s *Service) GetPreferences(ctx context.Context, userID uuid.UUID) (UserPreferences, error) {
	return s.repo.GetUserPreferencesByUserID(ctx, userID)
}

// UpsertPreferences validates and saves UI display preferences and reminders.
func (s *Service) UpsertPreferences(ctx context.Context, userID uuid.UUID, in UpsertUserPreferencesInput) (UserPreferences, error) {
	if err := ValidateUserPreferencesInput(in); err != nil {
		return UserPreferences{}, err
	}
	return s.repo.UpsertUserPreferences(ctx, userID, in, timeutil.TruncateMillisUTC(s.now()))
}

// ValidateUserPreferencesInput validates unit presentation enums and reminder settings.
func ValidateUserPreferencesInput(in UpsertUserPreferencesInput) error {
	if in.ID == uuid.Nil {
		return newValidationError("id is required", map[string]any{"field": "id"})
	}
	checks := []struct {
		field string
		val   string
		allow []string
	}{
		{"weight_unit", in.WeightUnit, []string{"kg", "lb"}},
		{"height_unit", in.HeightUnit, []string{"cm", "ft_in"}},
		{"food_unit", in.FoodUnit, []string{"g", "oz"}},
		{"energy_unit", in.EnergyUnit, []string{"kcal", "kj"}},
		{"water_unit", in.WaterUnit, []string{"ml", "fl_oz"}},
		{"time_format", in.TimeFormat, []string{"24h", "12h"}},
		{"week_start", in.WeekStart, []string{"monday", "sunday"}},
		{"decimal_separator", in.DecimalSeparator, []string{"comma", "dot"}},
	}
	for _, c := range checks {
		matched := false
		for _, opt := range c.allow {
			if c.val == opt {
				matched = true
				break
			}
		}
		if !matched {
			return newValidationError("invalid value for "+c.field, map[string]any{"field": c.field})
		}
	}
	if in.DefaultWaterStepMl < 10 || in.DefaultWaterStepMl > 2000 {
		return newValidationError("default_water_step_ml must be between 10 and 2000", map[string]any{"field": "default_water_step_ml"})
	}
	if !reminderTimeRx.MatchString(in.MealReminderTime) {
		return newValidationError("meal_reminder_time must match HH:MM", map[string]any{"field": "meal_reminder_time"})
	}
	return nil
}

func (s *Service) assembleUserProfile(rec UserRecord, entitlements UserEntitlements, latestWeight *float64) UserProfile {
	var ageYears *int
	if rec.BirthDate != nil {
		if parsed, err := time.Parse("2006-01-02", *rec.BirthDate); err == nil {
			age := ComputeAgeYears(parsed, s.now())
			ageYears = &age
		}
	}

	currentWeight := latestWeight
	if currentWeight == nil && rec.StartWeightKg != nil {
		w := *rec.StartWeightKg
		currentWeight = &w
	}

	var bmiPtr *float64
	if currentWeight != nil && rec.HeightCm != nil {
		if bmi, ok := ComputeBMI(*currentWeight, *rec.HeightCm); ok {
			bmiPtr = &bmi
		}
	}

	return UserProfile{
		ID:              rec.ID,
		Email:           rec.Email,
		DisplayName:     rec.DisplayName,
		Handle:          rec.Handle,
		Bio:             rec.Bio,
		Specialty:       rec.Specialty,
		AvatarPreset:    rec.AvatarPreset,
		AvatarURL:       rec.AvatarURL,
		BirthDate:       rec.BirthDate,
		AgeYears:        ageYears,
		BiologicalSex:   rec.BiologicalSex,
		HeightCm:        rec.HeightCm,
		StartWeightKg:   rec.StartWeightKg,
		GoalWeightKg:    rec.GoalWeightKg,
		CurrentWeightKg: currentWeight,
		BMI:             bmiPtr,
		Entitlements:    entitlements,
		Version:         rec.Version,
		CreatedAtMs:     timeutil.ToUnixMilli(rec.CreatedAt),
		UpdatedAtMs:     timeutil.ToUnixMilli(rec.UpdatedAt),
	}
}

func (s *Service) computeUserBMR(ctx context.Context, userID uuid.UUID) *int {
	rec, err := s.repo.GetUserByID(ctx, userID)
	if err != nil || rec.BirthDate == nil || rec.BiologicalSex == nil || rec.HeightCm == nil {
		return nil
	}
	birth, err := time.Parse("2006-01-02", *rec.BirthDate)
	if err != nil {
		return nil
	}
	wt, err := s.repo.GetLatestWeightKg(ctx, userID)
	if err != nil {
		return nil
	}
	if wt == nil {
		wt = rec.StartWeightKg
	}
	if wt == nil {
		return nil
	}
	bmr, ok := CalculateMifflinStJeorBMR(*wt, *rec.HeightCm, ComputeAgeYears(birth, s.now()), *rec.BiologicalSex)
	if !ok {
		return nil
	}
	return &bmr
}

func (s *Service) generateUniqueHandle(ctx context.Context, email, displayName string) (string, error) {
	base := sanitizeHandleBase(strings.Split(email, "@")[0])
	if len(base) < 3 {
		base = sanitizeHandleBase(displayName)
	}
	if len(base) < 3 {
		base = "iron_athlete"
	}
	if len(base) > 16 {
		base = base[:16]
	}

	if _, reserved := reservedHandles[base]; !reserved {
		avail, err := s.repo.IsHandleAvailable(ctx, base)
		if err != nil {
			return "", err
		}
		if avail {
			return base, nil
		}
	}

	for attempt := 0; attempt < 8; attempt++ {
		suffix, err := randomHexSuffix(3)
		if err != nil {
			return "", err
		}
		prefix := base
		if len(prefix) > 17 {
			prefix = prefix[:17]
		}
		candidate := prefix + "_" + suffix
		if _, reserved := reservedHandles[candidate]; reserved {
			continue
		}
		avail, err := s.repo.IsHandleAvailable(ctx, candidate)
		if err != nil {
			return "", err
		}
		if avail {
			return candidate, nil
		}
	}
	return "", errors.New("users.generateUniqueHandle: exhausted handle candidates")
}

func sanitizeHandleBase(raw string) string {
	var b strings.Builder
	for _, ch := range strings.ToLower(strings.TrimSpace(raw)) {
		if (ch >= 'a' && ch <= 'z') || (ch >= '0' && ch <= '9') || ch == '_' {
			b.WriteRune(ch)
		} else if ch == '-' || ch == '.' || ch == ' ' {
			b.WriteByte('_')
		}
	}
	res := strings.Trim(b.String(), "_")
	for strings.Contains(res, "__") {
		res = strings.ReplaceAll(res, "__", "_")
	}
	return res
}

func validateHandle(raw string) (string, error) {
	trimmed := strings.TrimPrefix(strings.TrimSpace(raw), "@")
	normalized := strings.ToLower(trimmed)
	if !handleRegex.MatchString(normalized) {
		return "", newValidationError("handle must be 3-24 characters using letters, numbers, or underscore", map[string]any{"field": "handle"})
	}
	if _, reserved := reservedHandles[normalized]; reserved {
		return "", newValidationError("this @handle is reserved", map[string]any{"field": "handle"})
	}
	return normalized, nil
}

func randomHexSuffix(numBytes int) (string, error) {
	buf := make([]byte, numBytes)
	if _, err := rand.Read(buf); err != nil {
		return "", fmt.Errorf("users.randomHexSuffix: %w", err)
	}
	return hex.EncodeToString(buf), nil
}

func newUUIDv7() (uuid.UUID, error) {
	id, err := uuid.NewV7()
	if err != nil {
		return uuid.Nil, fmt.Errorf("uuid.NewV7: %w", err)
	}
	return id, nil
}

func roundTo2(v float64) float64 {
	return math.Round(v*100) / 100
}
