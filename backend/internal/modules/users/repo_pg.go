package users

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

	"github.com/Javier0703/iron/backend/internal/modules/users/internal/db"
	"github.com/Javier0703/iron/backend/internal/modules/users/internal/repo"
	"github.com/Javier0703/iron/backend/internal/platform/database"
	"github.com/Javier0703/iron/backend/internal/platform/timeutil"
)

// PostgresRepository implements RepositoryPort using PostgreSQL and sqlc.
type PostgresRepository struct {
	store *repo.Store
}

// NewPostgresRepository constructs a users PostgresRepository backed by pgx/v5 and sqlc.
func NewPostgresRepository(pool *pgxpool.Pool) *PostgresRepository {
	return &PostgresRepository{store: repo.NewStore(pool)}
}

// Pool returns the underlying pgxpool.Pool for transaction orchestration.
func (r *PostgresRepository) Pool() *pgxpool.Pool {
	return r.store.Pool()
}

// GetEntitlementQuota fetches a user's active plan tier and limits.
func (r *PostgresRepository) GetEntitlementQuota(ctx context.Context, userID uuid.UUID) (EntitlementQuota, error) {
	row, err := r.store.Queries(ctx).GetUserEntitlementByUserID(ctx, userID)
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return EntitlementQuota{}, ErrNotFound
		}
		return EntitlementQuota{}, fmt.Errorf("users.GetEntitlementQuota: %w", err)
	}

	return EntitlementQuota{
		UserID:             row.UserID,
		PlanTier:           row.PlanTier,
		MaxCustomExercises: database.Int4ToInt32Ptr(row.MaxCustomExercises),
		MaxCustomWorkouts:  database.Int4ToInt32Ptr(row.MaxCustomWorkouts),
	}, nil
}

// GetEntitlements fetches the API representation of user_entitlements.
func (r *PostgresRepository) GetEntitlements(ctx context.Context, userID uuid.UUID) (UserEntitlements, error) {
	row, err := r.store.Queries(ctx).GetUserEntitlementByUserID(ctx, userID)
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return UserEntitlements{}, ErrNotFound
		}
		return UserEntitlements{}, fmt.Errorf("users.GetEntitlements: %w", err)
	}
	return UserEntitlements{
		PlanTier:           row.PlanTier,
		MaxCustomExercises: database.Int4ToIntPtr(row.MaxCustomExercises),
		MaxCustomWorkouts:  database.Int4ToIntPtr(row.MaxCustomWorkouts),
		ValidUntilMs:       database.TimestamptzToMillisPtr(row.ValidUntil),
	}, nil
}

// IsHandleAvailable checks case-insensitive @handle availability.
func (r *PostgresRepository) IsHandleAvailable(ctx context.Context, handle string) (bool, error) {
	taken, err := r.store.Queries(ctx).CheckHandleTaken(ctx, handle)
	if err != nil {
		return false, fmt.Errorf("users.IsHandleAvailable: %w", err)
	}
	return !taken, nil
}

// IsHandleTakenByOther reports whether another active user owns handle case-insensitively.
func (r *PostgresRepository) IsHandleTakenByOther(ctx context.Context, userID uuid.UUID, handle string) (bool, error) {
	taken, err := r.store.Queries(ctx).CheckHandleTakenByOther(ctx, db.CheckHandleTakenByOtherParams{
		Handle: handle,
		UserID: userID,
	})
	if err != nil {
		return false, fmt.Errorf("users.IsHandleTakenByOther: %w", err)
	}
	return taken, nil
}

// GetUserByID retrieves an active user record.
func (r *PostgresRepository) GetUserByID(ctx context.Context, userID uuid.UUID) (UserRecord, error) {
	row, err := r.store.Queries(ctx).GetUserByID(ctx, userID)
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return UserRecord{}, ErrNotFound
		}
		return UserRecord{}, fmt.Errorf("users.GetUserByID: %w", err)
	}
	return mapUserByIDRow(row), nil
}

// GetUserByIDIncludeDeleted retrieves a user record including soft-deleted state for sync LWW.
func (r *PostgresRepository) GetUserByIDIncludeDeleted(ctx context.Context, userID uuid.UUID) (UserRecord, error) {
	row, err := r.store.Queries(ctx).GetUserByIDIncludeDeleted(ctx, userID)
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return UserRecord{}, ErrNotFound
		}
		return UserRecord{}, fmt.Errorf("users.GetUserByIDIncludeDeleted: %w", err)
	}
	return UserRecord{
		ID:            row.ID,
		Email:         row.Email,
		Handle:        row.Handle,
		DisplayName:   row.DisplayName,
		Bio:           row.Bio,
		Specialty:     row.Specialty,
		AvatarPreset:  database.TextToPtr(row.AvatarPreset),
		AvatarURL:     database.TextToPtr(row.AvatarUrl),
		BirthDate:     database.DateToStringPtr(row.BirthDate),
		BiologicalSex: database.TextToPtr(row.BiologicalSex),
		HeightCm:      database.NumericToFloat64Ptr(row.HeightCm),
		StartWeightKg: database.NumericToFloat64Ptr(row.StartWeightKg),
		GoalWeightKg:  database.NumericToFloat64Ptr(row.GoalWeightKg),
		CreatedAt:     timeutil.TruncateMillisUTC(row.CreatedAt.Time),
		UpdatedAt:     timeutil.TruncateMillisUTC(row.UpdatedAt.Time),
		DeletedAt:     ptrTimeFromPg(row.DeletedAt),
		Version:       row.Version,
	}, nil
}

// GetUserByEmail looks up an active user by case-insensitive email.
func (r *PostgresRepository) GetUserByEmail(ctx context.Context, email string) (UserRecord, error) {
	row, err := r.store.Queries(ctx).GetUserByEmail(ctx, email)
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return UserRecord{}, ErrNotFound
		}
		return UserRecord{}, fmt.Errorf("users.GetUserByEmail: %w", err)
	}
	return UserRecord{
		ID:            row.ID,
		Email:         row.Email,
		Handle:        row.Handle,
		DisplayName:   row.DisplayName,
		Bio:           row.Bio,
		Specialty:     row.Specialty,
		AvatarPreset:  database.TextToPtr(row.AvatarPreset),
		AvatarURL:     database.TextToPtr(row.AvatarUrl),
		BirthDate:     database.DateToStringPtr(row.BirthDate),
		BiologicalSex: database.TextToPtr(row.BiologicalSex),
		HeightCm:      database.NumericToFloat64Ptr(row.HeightCm),
		StartWeightKg: database.NumericToFloat64Ptr(row.StartWeightKg),
		GoalWeightKg:  database.NumericToFloat64Ptr(row.GoalWeightKg),
		CreatedAt:     timeutil.TruncateMillisUTC(row.CreatedAt.Time),
		UpdatedAt:     timeutil.TruncateMillisUTC(row.UpdatedAt.Time),
		Version:       row.Version,
	}, nil
}

// InsertUser creates a new user row.
func (r *PostgresRepository) InsertUser(ctx context.Context, id uuid.UUID, email, handle, displayName string, now time.Time) (UserRecord, error) {
	row, err := r.store.Queries(ctx).InsertUser(ctx, db.InsertUserParams{
		ID:          id,
		Email:       email,
		Handle:      handle,
		DisplayName: displayName,
		Bio:         "",
		Specialty:   "general",
		NowTs:       database.TimestamptzFromTime(now),
	})
	if err != nil {
		if constraint, ok := database.IsUniqueViolation(err); ok {
			switch constraint {
			case "uq_users_email_lower":
				return UserRecord{}, ErrEmailTaken
			case "uq_users_handle_lower":
				return UserRecord{}, ErrHandleTaken
			}
		}
		return UserRecord{}, fmt.Errorf("users.InsertUser: %w", err)
	}
	return UserRecord{
		ID:            row.ID,
		Email:         row.Email,
		Handle:        row.Handle,
		DisplayName:   row.DisplayName,
		Bio:           row.Bio,
		Specialty:     row.Specialty,
		AvatarPreset:  database.TextToPtr(row.AvatarPreset),
		AvatarURL:     database.TextToPtr(row.AvatarUrl),
		BirthDate:     database.DateToStringPtr(row.BirthDate),
		BiologicalSex: database.TextToPtr(row.BiologicalSex),
		HeightCm:      database.NumericToFloat64Ptr(row.HeightCm),
		StartWeightKg: database.NumericToFloat64Ptr(row.StartWeightKg),
		GoalWeightKg:  database.NumericToFloat64Ptr(row.GoalWeightKg),
		CreatedAt:     timeutil.TruncateMillisUTC(row.CreatedAt.Time),
		UpdatedAt:     timeutil.TruncateMillisUTC(row.UpdatedAt.Time),
		Version:       row.Version,
	}, nil
}

// UpdateUserProfile updates mutable user profile columns.
func (r *PostgresRepository) UpdateUserProfile(ctx context.Context, rec UserRecord, updatedAt time.Time) (UserRecord, error) {
	birthDate, err := database.DateFromStringPtr(rec.BirthDate)
	if err != nil {
		return UserRecord{}, err
	}
	heightNum, err := database.Float64PtrToNumeric(rec.HeightCm, 2)
	if err != nil {
		return UserRecord{}, err
	}
	startNum, err := database.Float64PtrToNumeric(rec.StartWeightKg, 2)
	if err != nil {
		return UserRecord{}, err
	}
	goalNum, err := database.Float64PtrToNumeric(rec.GoalWeightKg, 2)
	if err != nil {
		return UserRecord{}, err
	}

	row, err := r.store.Queries(ctx).UpdateUserProfile(ctx, db.UpdateUserProfileParams{
		UserID:        rec.ID,
		Handle:        rec.Handle,
		DisplayName:   rec.DisplayName,
		Bio:           rec.Bio,
		Specialty:     rec.Specialty,
		AvatarPreset:  database.TextFromPtr(rec.AvatarPreset),
		BirthDate:     birthDate,
		BiologicalSex: database.TextFromPtr(rec.BiologicalSex),
		HeightCm:      heightNum,
		StartWeightKg: startNum,
		GoalWeightKg:  goalNum,
		UpdatedAt:     database.TimestamptzFromTime(updatedAt),
	})
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return UserRecord{}, ErrNotFound
		}
		if constraint, ok := database.IsUniqueViolation(err); ok && constraint == "uq_users_handle_lower" {
			return UserRecord{}, ErrHandleTaken
		}
		return UserRecord{}, fmt.Errorf("users.UpdateUserProfile: %w", err)
	}
	return UserRecord{
		ID:            row.ID,
		Email:         row.Email,
		Handle:        row.Handle,
		DisplayName:   row.DisplayName,
		Bio:           row.Bio,
		Specialty:     row.Specialty,
		AvatarPreset:  database.TextToPtr(row.AvatarPreset),
		AvatarURL:     database.TextToPtr(row.AvatarUrl),
		BirthDate:     database.DateToStringPtr(row.BirthDate),
		BiologicalSex: database.TextToPtr(row.BiologicalSex),
		HeightCm:      database.NumericToFloat64Ptr(row.HeightCm),
		StartWeightKg: database.NumericToFloat64Ptr(row.StartWeightKg),
		GoalWeightKg:  database.NumericToFloat64Ptr(row.GoalWeightKg),
		CreatedAt:     timeutil.TruncateMillisUTC(row.CreatedAt.Time),
		UpdatedAt:     timeutil.TruncateMillisUTC(row.UpdatedAt.Time),
		Version:       row.Version,
	}, nil
}

// UpdateUserHandle updates only the user's handle.
func (r *PostgresRepository) UpdateUserHandle(ctx context.Context, userID uuid.UUID, handle string, updatedAt time.Time) (UserRecord, error) {
	row, err := r.store.Queries(ctx).UpdateUserHandle(ctx, db.UpdateUserHandleParams{
		UserID:    userID,
		Handle:    handle,
		UpdatedAt: database.TimestamptzFromTime(updatedAt),
	})
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return UserRecord{}, ErrNotFound
		}
		if constraint, ok := database.IsUniqueViolation(err); ok && constraint == "uq_users_handle_lower" {
			return UserRecord{}, ErrHandleTaken
		}
		return UserRecord{}, fmt.Errorf("users.UpdateUserHandle: %w", err)
	}
	return UserRecord{
		ID:            row.ID,
		Email:         row.Email,
		Handle:        row.Handle,
		DisplayName:   row.DisplayName,
		Bio:           row.Bio,
		Specialty:     row.Specialty,
		AvatarPreset:  database.TextToPtr(row.AvatarPreset),
		AvatarURL:     database.TextToPtr(row.AvatarUrl),
		BirthDate:     database.DateToStringPtr(row.BirthDate),
		BiologicalSex: database.TextToPtr(row.BiologicalSex),
		HeightCm:      database.NumericToFloat64Ptr(row.HeightCm),
		StartWeightKg: database.NumericToFloat64Ptr(row.StartWeightKg),
		GoalWeightKg:  database.NumericToFloat64Ptr(row.GoalWeightKg),
		CreatedAt:     timeutil.TruncateMillisUTC(row.CreatedAt.Time),
		UpdatedAt:     timeutil.TruncateMillisUTC(row.UpdatedAt.Time),
		Version:       row.Version,
	}, nil
}

// PullUserProfileChanges returns user profile rows updated after the keyset cursor.
func (r *PostgresRepository) PullUserProfileChanges(ctx context.Context, userID uuid.UUID, cursorTS time.Time, cursorID uuid.UUID, limit int32) ([]UserRecord, error) {
	rows, err := r.store.Queries(ctx).PullUserProfileChanges(ctx, db.PullUserProfileChangesParams{
		UserID:   userID,
		CursorTs: database.TimestamptzFromTime(cursorTS),
		CursorID: cursorID,
		Lim:      limit,
	})
	if err != nil {
		return nil, fmt.Errorf("users.PullUserProfileChanges: %w", err)
	}
	out := make([]UserRecord, 0, len(rows))
	for _, row := range rows {
		out = append(out, UserRecord{
			ID:            row.ID,
			Email:         row.Email,
			Handle:        row.Handle,
			DisplayName:   row.DisplayName,
			Bio:           row.Bio,
			Specialty:     row.Specialty,
			AvatarPreset:  database.TextToPtr(row.AvatarPreset),
			AvatarURL:     database.TextToPtr(row.AvatarUrl),
			BirthDate:     database.DateToStringPtr(row.BirthDate),
			BiologicalSex: database.TextToPtr(row.BiologicalSex),
			HeightCm:      database.NumericToFloat64Ptr(row.HeightCm),
			StartWeightKg: database.NumericToFloat64Ptr(row.StartWeightKg),
			GoalWeightKg:  database.NumericToFloat64Ptr(row.GoalWeightKg),
			CreatedAt:     timeutil.TruncateMillisUTC(row.CreatedAt.Time),
			UpdatedAt:     timeutil.TruncateMillisUTC(row.UpdatedAt.Time),
			DeletedAt:     ptrTimeFromPg(row.DeletedAt),
			Version:       row.Version,
		})
	}
	return out, nil
}

// InsertFreeEntitlement provisions default free-tier entitlements for a newly created user.
func (r *PostgresRepository) InsertFreeEntitlement(ctx context.Context, id, userID uuid.UUID, now time.Time) (UserEntitlements, error) {
	maxEx := int32(FreeMaxCustomExercises)
	maxWk := int32(FreeMaxCustomWorkouts)
	row, err := r.store.Queries(ctx).InsertUserEntitlement(ctx, db.InsertUserEntitlementParams{
		ID:                 id,
		UserID:             userID,
		PlanTier:           PlanTierFree,
		MaxCustomExercises: database.Int4FromPtr(&maxEx),
		MaxCustomWorkouts:  database.Int4FromPtr(&maxWk),
		Provider:           "system",
		ValidUntil:         pgtype.Timestamptz{},
		NowTs:              database.TimestamptzFromTime(now),
	})
	if err != nil {
		return UserEntitlements{}, fmt.Errorf("users.InsertFreeEntitlement: %w", err)
	}
	return UserEntitlements{
		PlanTier:           row.PlanTier,
		MaxCustomExercises: database.Int4ToIntPtr(row.MaxCustomExercises),
		MaxCustomWorkouts:  database.Int4ToIntPtr(row.MaxCustomWorkouts),
		ValidUntilMs:       database.TimestamptzToMillisPtr(row.ValidUntil),
	}, nil
}

// GetUserPreferencesByUserID retrieves active preferences for userID.
func (r *PostgresRepository) GetUserPreferencesByUserID(ctx context.Context, userID uuid.UUID) (UserPreferences, error) {
	row, err := r.store.Queries(ctx).GetUserPreferencesByUserID(ctx, userID)
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return UserPreferences{}, ErrNotFound
		}
		return UserPreferences{}, fmt.Errorf("users.GetUserPreferencesByUserID: %w", err)
	}
	return mapPreferencesRow(row), nil
}

// GetUserPreferencesByID retrieves preferences by primary key regardless of owner or deleted state.
func (r *PostgresRepository) GetUserPreferencesByID(ctx context.Context, id uuid.UUID) (UserPreferences, uuid.UUID, error) {
	row, err := r.store.Queries(ctx).GetUserPreferencesByID(ctx, id)
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return UserPreferences{}, uuid.Nil, ErrNotFound
		}
		return UserPreferences{}, uuid.Nil, fmt.Errorf("users.GetUserPreferencesByID: %w", err)
	}
	return mapPreferencesRow(row), row.UserID, nil
}

// UpsertUserPreferences inserts or updates preferences for userID.
func (r *PostgresRepository) UpsertUserPreferences(ctx context.Context, userID uuid.UUID, in UpsertUserPreferencesInput, updatedAt time.Time) (UserPreferences, error) {
	row, err := r.store.Queries(ctx).UpsertUserPreferencesByUser(ctx, db.UpsertUserPreferencesByUserParams{
		ID:                   in.ID,
		UserID:               userID,
		WeightUnit:           in.WeightUnit,
		HeightUnit:           in.HeightUnit,
		FoodUnit:             in.FoodUnit,
		EnergyUnit:           in.EnergyUnit,
		WaterUnit:            in.WaterUnit,
		TimeFormat:           in.TimeFormat,
		WeekStart:            in.WeekStart,
		DecimalSeparator:     in.DecimalSeparator,
		DefaultWaterStepMl:   in.DefaultWaterStepMl,
		MealReminderEnabled:  in.MealReminderEnabled,
		MealReminderTime:     in.MealReminderTime,
		WaterReminderEnabled: in.WaterReminderEnabled,
		HealthSyncEnabled:    in.HealthSyncEnabled,
		UpdatedAt:            database.TimestamptzFromTime(updatedAt),
	})
	if err != nil {
		return UserPreferences{}, fmt.Errorf("users.UpsertUserPreferences: %w", err)
	}
	return mapPreferencesRow(row), nil
}

// SoftDeleteUserPreferences soft-deletes preferences by ID and user_id.
func (r *PostgresRepository) SoftDeleteUserPreferences(ctx context.Context, id, userID uuid.UUID, ts time.Time) (int64, error) {
	n, err := r.store.Queries(ctx).SoftDeleteUserPreferencesSync(ctx, db.SoftDeleteUserPreferencesSyncParams{
		ID:        id,
		UserID:    userID,
		DeletedAt: database.TimestamptzFromTime(ts),
		UpdatedAt: database.TimestamptzFromTime(ts),
	})
	if err != nil {
		return 0, fmt.Errorf("users.SoftDeleteUserPreferences: %w", err)
	}
	return n, nil
}

// PullUserPreferencesChanges returns preference deltas after the cursor.
func (r *PostgresRepository) PullUserPreferencesChanges(ctx context.Context, userID uuid.UUID, cursorTS time.Time, cursorID uuid.UUID, limit int32) ([]UserPreferences, error) {
	rows, err := r.store.Queries(ctx).PullUserPreferencesChanges(ctx, db.PullUserPreferencesChangesParams{
		UserID:   userID,
		CursorTs: database.TimestamptzFromTime(cursorTS),
		CursorID: cursorID,
		Lim:      limit,
	})
	if err != nil {
		return nil, fmt.Errorf("users.PullUserPreferencesChanges: %w", err)
	}
	out := make([]UserPreferences, 0, len(rows))
	for _, row := range rows {
		out = append(out, mapPreferencesRow(row))
	}
	return out, nil
}

// ListActiveMealSlots lists active daily meal slots ordered by slot_index.
func (r *PostgresRepository) ListActiveMealSlots(ctx context.Context, userID uuid.UUID) ([]UserMealSlot, error) {
	rows, err := r.store.Queries(ctx).ListActiveMealSlotsByUser(ctx, userID)
	if err != nil {
		return nil, fmt.Errorf("users.ListActiveMealSlots: %w", err)
	}
	out := make([]UserMealSlot, 0, len(rows))
	for _, row := range rows {
		out = append(out, UserMealSlot{
			ID:          row.ID,
			SlotIndex:   int(row.SlotIndex),
			Name:        row.Name,
			Version:     row.Version,
			CreatedAtMs: timeutil.ToUnixMilli(row.CreatedAt.Time),
			UpdatedAtMs: timeutil.ToUnixMilli(row.UpdatedAt.Time),
		})
	}
	return out, nil
}

// OwnsActiveMealSlot verifies ownership of an active meal slot.
func (r *PostgresRepository) OwnsActiveMealSlot(ctx context.Context, userID, mealSlotID uuid.UUID) (bool, error) {
	_, err := r.store.Queries(ctx).GetActiveMealSlotByIDAndUser(ctx, db.GetActiveMealSlotByIDAndUserParams{
		ID:     mealSlotID,
		UserID: userID,
	})
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return false, nil
		}
		return false, fmt.Errorf("users.OwnsActiveMealSlot: %w", err)
	}
	return true, nil
}

// GetMealSlotByID returns a meal slot and its owner ID.
func (r *PostgresRepository) GetMealSlotByID(ctx context.Context, id uuid.UUID) (UserMealSlot, uuid.UUID, error) {
	row, err := r.store.Queries(ctx).GetMealSlotByID(ctx, id)
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return UserMealSlot{}, uuid.Nil, ErrNotFound
		}
		return UserMealSlot{}, uuid.Nil, fmt.Errorf("users.GetMealSlotByID: %w", err)
	}
	return mapMealSlotRow(row), row.UserID, nil
}

// ReplaceMealSlots soft-deletes existing active slots and upserts the provided slots inside the active tx.
func (r *PostgresRepository) ReplaceMealSlots(ctx context.Context, userID uuid.UUID, items []UpsertMealSlotInput, now time.Time) ([]UserMealSlot, error) {
	if err := r.store.Queries(ctx).SoftDeleteAllActiveMealSlotsByUser(ctx, db.SoftDeleteAllActiveMealSlotsByUserParams{
		UserID:    userID,
		DeletedAt: database.TimestamptzFromTime(now),
	}); err != nil {
		return nil, fmt.Errorf("users.ReplaceMealSlots soft-delete: %w", err)
	}

	for _, item := range items {
		if item.SlotIndex < 0 || item.SlotIndex > math.MaxInt16 {
			return nil, fmt.Errorf("%w: invalid slot_index %d", ErrValidation, item.SlotIndex)
		}
		affected, err := r.store.Queries(ctx).UpsertMealSlotForReplace(ctx, db.UpsertMealSlotForReplaceParams{
			ID:        item.ID,
			UserID:    userID,
			SlotIndex: int16(item.SlotIndex),
			Name:      item.Name,
			UpdatedAt: database.TimestamptzFromTime(now),
		})
		if err != nil {
			return nil, fmt.Errorf("users.ReplaceMealSlots upsert: %w", err)
		}
		if affected == 0 {
			return nil, ErrForbidden
		}
	}

	return r.ListActiveMealSlots(ctx, userID)
}

// UpsertMealSlotSync upserts a single meal slot for sync push.
func (r *PostgresRepository) UpsertMealSlotSync(ctx context.Context, userID uuid.UUID, id uuid.UUID, slotIndex int, name string, createdAt, updatedAt time.Time) (UserMealSlot, error) {
	if slotIndex < 0 || slotIndex > 7 {
		return UserMealSlot{}, fmt.Errorf("%w: slot_index must be 0..7", ErrValidation)
	}
	row, err := r.store.Queries(ctx).UpsertMealSlotSync(ctx, db.UpsertMealSlotSyncParams{
		ID:        id,
		UserID:    userID,
		SlotIndex: int16(slotIndex),
		Name:      name,
		CreatedAt: database.TimestamptzFromTime(createdAt),
		UpdatedAt: database.TimestamptzFromTime(updatedAt),
	})
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return UserMealSlot{}, ErrForbidden
		}
		if _, ok := database.IsUniqueViolation(err); ok {
			return UserMealSlot{}, fmt.Errorf("%w: slot_index conflict", ErrValidation)
		}
		return UserMealSlot{}, fmt.Errorf("users.UpsertMealSlotSync: %w", err)
	}
	return mapMealSlotRow(row), nil
}

// SoftDeleteMealSlotSync soft-deletes a meal slot for sync push.
func (r *PostgresRepository) SoftDeleteMealSlotSync(ctx context.Context, id, userID uuid.UUID, ts time.Time) (int64, error) {
	n, err := r.store.Queries(ctx).SoftDeleteMealSlotSync(ctx, db.SoftDeleteMealSlotSyncParams{
		ID:        id,
		UserID:    userID,
		DeletedAt: database.TimestamptzFromTime(ts),
		UpdatedAt: database.TimestamptzFromTime(ts),
	})
	if err != nil {
		return 0, fmt.Errorf("users.SoftDeleteMealSlotSync: %w", err)
	}
	return n, nil
}

// PullMealSlotChanges returns meal slot deltas after the cursor.
func (r *PostgresRepository) PullMealSlotChanges(ctx context.Context, userID uuid.UUID, cursorTS time.Time, cursorID uuid.UUID, limit int32) ([]UserMealSlot, error) {
	rows, err := r.store.Queries(ctx).PullMealSlotChanges(ctx, db.PullMealSlotChangesParams{
		UserID:   userID,
		CursorTs: database.TimestamptzFromTime(cursorTS),
		CursorID: cursorID,
		Lim:      limit,
	})
	if err != nil {
		return nil, fmt.Errorf("users.PullMealSlotChanges: %w", err)
	}
	out := make([]UserMealSlot, 0, len(rows))
	for _, row := range rows {
		out = append(out, mapMealSlotRow(row))
	}
	return out, nil
}

// GetNutritionGoalsByUserID retrieves active nutrition goals for userID.
func (r *PostgresRepository) GetNutritionGoalsByUserID(ctx context.Context, userID uuid.UUID) (NutritionGoals, error) {
	row, err := r.store.Queries(ctx).GetNutritionGoalsByUserID(ctx, userID)
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return NutritionGoals{}, ErrNotFound
		}
		return NutritionGoals{}, fmt.Errorf("users.GetNutritionGoalsByUserID: %w", err)
	}
	return mapNutritionGoalsRow(row), nil
}

// GetNutritionGoalByID retrieves nutrition goals by ID regardless of deleted state.
func (r *PostgresRepository) GetNutritionGoalByID(ctx context.Context, id uuid.UUID) (NutritionGoals, uuid.UUID, error) {
	row, err := r.store.Queries(ctx).GetNutritionGoalByID(ctx, id)
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return NutritionGoals{}, uuid.Nil, ErrNotFound
		}
		return NutritionGoals{}, uuid.Nil, fmt.Errorf("users.GetNutritionGoalByID: %w", err)
	}
	return mapNutritionGoalsRow(row), row.UserID, nil
}

// UpsertNutritionGoals upserts nutrition goals for userID.
func (r *PostgresRepository) UpsertNutritionGoals(ctx context.Context, userID uuid.UUID, in UpsertNutritionGoalsInput, updatedAt time.Time) (NutritionGoals, error) {
	if in.ProteinPct < 0 || in.ProteinPct > 100 || in.CarbsPct < 0 || in.CarbsPct > 100 || in.FatsPct < 0 || in.FatsPct > 100 {
		return NutritionGoals{}, fmt.Errorf("%w: macro percentages out of range", ErrValidation)
	}
	if in.ExerciseDaysPerWeek < 1 || in.ExerciseDaysPerWeek > 7 {
		return NutritionGoals{}, fmt.Errorf("%w: exercise_days_per_week must be 1..7", ErrValidation)
	}
	deltaNum, err := database.Float64ToNumeric(in.GoalDeltaPct, 2)
	if err != nil {
		return NutritionGoals{}, err
	}

	row, err := r.store.Queries(ctx).UpsertNutritionGoalsByUser(ctx, db.UpsertNutritionGoalsByUserParams{
		ID:                  in.ID,
		UserID:              userID,
		TargetKcal:          in.TargetKcal,
		MaintenanceKcal:     in.MaintenanceKcal,
		DietType:            in.DietType,
		ProteinPct:          int16(in.ProteinPct), //nolint:gosec // validated 0..100
		CarbsPct:            int16(in.CarbsPct),   //nolint:gosec // validated 0..100
		FatsPct:             int16(in.FatsPct),    //nolint:gosec // validated 0..100
		LockedMacro:         database.TextFromPtr(in.LockedMacro),
		ExerciseDaysPerWeek: int16(in.ExerciseDaysPerWeek), //nolint:gosec // validated 1..7
		GoalDeltaPct:        deltaNum,
		WaterGoalMl:         in.WaterGoalMl,
		UpdatedAt:           database.TimestamptzFromTime(updatedAt),
	})
	if err != nil {
		return NutritionGoals{}, fmt.Errorf("users.UpsertNutritionGoals: %w", err)
	}
	return mapNutritionGoalsRow(row), nil
}

// SoftDeleteNutritionGoalSync soft-deletes nutrition goals for sync push.
func (r *PostgresRepository) SoftDeleteNutritionGoalSync(ctx context.Context, id, userID uuid.UUID, ts time.Time) (int64, error) {
	n, err := r.store.Queries(ctx).SoftDeleteNutritionGoalSync(ctx, db.SoftDeleteNutritionGoalSyncParams{
		ID:        id,
		UserID:    userID,
		DeletedAt: database.TimestamptzFromTime(ts),
		UpdatedAt: database.TimestamptzFromTime(ts),
	})
	if err != nil {
		return 0, fmt.Errorf("users.SoftDeleteNutritionGoalSync: %w", err)
	}
	return n, nil
}

// PullNutritionGoalChanges returns nutrition goal deltas after the cursor.
func (r *PostgresRepository) PullNutritionGoalChanges(ctx context.Context, userID uuid.UUID, cursorTS time.Time, cursorID uuid.UUID, limit int32) ([]NutritionGoals, error) {
	rows, err := r.store.Queries(ctx).PullNutritionGoalChanges(ctx, db.PullNutritionGoalChangesParams{
		UserID:   userID,
		CursorTs: database.TimestamptzFromTime(cursorTS),
		CursorID: cursorID,
		Lim:      limit,
	})
	if err != nil {
		return nil, fmt.Errorf("users.PullNutritionGoalChanges: %w", err)
	}
	out := make([]NutritionGoals, 0, len(rows))
	for _, row := range rows {
		out = append(out, mapNutritionGoalsRow(row))
	}
	return out, nil
}

// ListWeightEntries lists weight entries in the given inclusive date range.
func (r *PostgresRepository) ListWeightEntries(ctx context.Context, userID uuid.UUID, fromDate, toDate time.Time) ([]WeightEntry, error) {
	rows, err := r.store.Queries(ctx).ListWeightEntriesInRange(ctx, db.ListWeightEntriesInRangeParams{
		UserID:   userID,
		FromDate: pgtype.Date{Time: fromDate.UTC(), Valid: true},
		ToDate:   pgtype.Date{Time: toDate.UTC(), Valid: true},
	})
	if err != nil {
		return nil, fmt.Errorf("users.ListWeightEntries: %w", err)
	}
	out := make([]WeightEntry, 0, len(rows))
	for _, row := range rows {
		src := row.ExternalSource
		out = append(out, WeightEntry{
			ID:             row.ID,
			WeightKg:       database.NumericToFloat64(row.WeightKg),
			LoggedDate:     database.DateToString(row.LoggedDate),
			RecordedAtMs:   timeutil.ToUnixMilli(row.RecordedAt.Time),
			ContextTag:     row.ContextTag,
			Note:           database.TextToPtr(row.Note),
			ExternalSource: &src,
			Version:        row.Version,
			CreatedAtMs:    timeutil.ToUnixMilli(row.CreatedAt.Time),
			UpdatedAtMs:    timeutil.ToUnixMilli(row.UpdatedAt.Time),
		})
	}
	return out, nil
}

// GetLatestWeightKg returns the user's most recent non-deleted weight measurement in kg.
func (r *PostgresRepository) GetLatestWeightKg(ctx context.Context, userID uuid.UUID) (*float64, error) {
	row, err := r.store.Queries(ctx).GetLatestWeightEntryByUser(ctx, userID)
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return nil, nil
		}
		return nil, fmt.Errorf("users.GetLatestWeightKg: %w", err)
	}
	v := database.NumericToFloat64(row.WeightKg)
	return &v, nil
}

// GetWeightEntryByID returns a weight entry and its owner user_id.
func (r *PostgresRepository) GetWeightEntryByID(ctx context.Context, id uuid.UUID) (WeightEntry, uuid.UUID, error) {
	row, err := r.store.Queries(ctx).GetWeightEntryByID(ctx, id)
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return WeightEntry{}, uuid.Nil, ErrNotFound
		}
		return WeightEntry{}, uuid.Nil, fmt.Errorf("users.GetWeightEntryByID: %w", err)
	}
	return mapWeightEntryRow(row), row.UserID, nil
}

// InsertWeightEntry inserts a new weight entry.
func (r *PostgresRepository) InsertWeightEntry(ctx context.Context, userID uuid.UUID, in UpsertWeightEntryInput, now time.Time) (WeightEntry, error) {
	wNum, err := database.Float64ToNumeric(in.WeightKg, 2)
	if err != nil {
		return WeightEntry{}, err
	}
	loggedDate, err := database.DateFromString(in.LoggedDate)
	if err != nil {
		return WeightEntry{}, err
	}

	row, err := r.store.Queries(ctx).InsertWeightEntry(ctx, db.InsertWeightEntryParams{
		ID:             in.ID,
		UserID:         userID,
		WeightKg:       wNum,
		LoggedDate:     loggedDate,
		RecordedAt:     database.TimestamptzFromMillis(in.RecordedAtMs),
		ContextTag:     in.ContextTag,
		Note:           database.TextFromPtr(in.Note),
		ExternalSource: "manual",
		NowTs:          database.TimestamptzFromTime(now),
	})
	if err != nil {
		if _, ok := database.IsUniqueViolation(err); ok {
			return WeightEntry{}, fmt.Errorf("%w: duplicate weight entry id", ErrValidation)
		}
		return WeightEntry{}, fmt.Errorf("users.InsertWeightEntry: %w", err)
	}
	src := row.ExternalSource
	return WeightEntry{
		ID:             row.ID,
		WeightKg:       database.NumericToFloat64(row.WeightKg),
		LoggedDate:     database.DateToString(row.LoggedDate),
		RecordedAtMs:   timeutil.ToUnixMilli(row.RecordedAt.Time),
		ContextTag:     row.ContextTag,
		Note:           database.TextToPtr(row.Note),
		ExternalSource: &src,
		Version:        row.Version,
		CreatedAtMs:    timeutil.ToUnixMilli(row.CreatedAt.Time),
		UpdatedAtMs:    timeutil.ToUnixMilli(row.UpdatedAt.Time),
	}, nil
}

// UpdateWeightEntry updates an existing weight entry owned by userID.
func (r *PostgresRepository) UpdateWeightEntry(ctx context.Context, userID, entryID uuid.UUID, in UpsertWeightEntryInput, updatedAt time.Time) (WeightEntry, error) {
	wNum, err := database.Float64ToNumeric(in.WeightKg, 2)
	if err != nil {
		return WeightEntry{}, err
	}
	loggedDate, err := database.DateFromString(in.LoggedDate)
	if err != nil {
		return WeightEntry{}, err
	}

	row, err := r.store.Queries(ctx).UpdateWeightEntry(ctx, db.UpdateWeightEntryParams{
		ID:         entryID,
		UserID:     userID,
		WeightKg:   wNum,
		LoggedDate: loggedDate,
		RecordedAt: database.TimestamptzFromMillis(in.RecordedAtMs),
		ContextTag: in.ContextTag,
		Note:       database.TextFromPtr(in.Note),
		UpdatedAt:  database.TimestamptzFromTime(updatedAt),
	})
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return WeightEntry{}, ErrNotFound
		}
		return WeightEntry{}, fmt.Errorf("users.UpdateWeightEntry: %w", err)
	}
	src := row.ExternalSource
	return WeightEntry{
		ID:             row.ID,
		WeightKg:       database.NumericToFloat64(row.WeightKg),
		LoggedDate:     database.DateToString(row.LoggedDate),
		RecordedAtMs:   timeutil.ToUnixMilli(row.RecordedAt.Time),
		ContextTag:     row.ContextTag,
		Note:           database.TextToPtr(row.Note),
		ExternalSource: &src,
		Version:        row.Version,
		CreatedAtMs:    timeutil.ToUnixMilli(row.CreatedAt.Time),
		UpdatedAtMs:    timeutil.ToUnixMilli(row.UpdatedAt.Time),
	}, nil
}

// SoftDeleteWeightEntry soft-deletes a weight entry owned by userID.
func (r *PostgresRepository) SoftDeleteWeightEntry(ctx context.Context, userID, entryID uuid.UUID, ts time.Time) error {
	affected, err := r.store.Queries(ctx).SoftDeleteWeightEntry(ctx, db.SoftDeleteWeightEntryParams{
		ID:        entryID,
		UserID:    userID,
		DeletedAt: database.TimestamptzFromTime(ts),
		UpdatedAt: database.TimestamptzFromTime(ts),
	})
	if err != nil {
		return fmt.Errorf("users.SoftDeleteWeightEntry: %w", err)
	}
	if affected == 0 {
		return ErrNotFound
	}
	return nil
}

// UpsertWeightEntrySync upserts a weight entry during sync push.
func (r *PostgresRepository) UpsertWeightEntrySync(ctx context.Context, userID uuid.UUID, in UpsertWeightEntryInput, extSource string, createdAt, updatedAt time.Time) (WeightEntry, error) {
	wNum, err := database.Float64ToNumeric(in.WeightKg, 2)
	if err != nil {
		return WeightEntry{}, err
	}
	loggedDate, err := database.DateFromString(in.LoggedDate)
	if err != nil {
		return WeightEntry{}, err
	}
	row, err := r.store.Queries(ctx).UpsertWeightEntrySync(ctx, db.UpsertWeightEntrySyncParams{
		ID:             in.ID,
		UserID:         userID,
		WeightKg:       wNum,
		LoggedDate:     loggedDate,
		RecordedAt:     database.TimestamptzFromMillis(in.RecordedAtMs),
		ContextTag:     in.ContextTag,
		Note:           database.TextFromPtr(in.Note),
		ExternalSource: extSource,
		CreatedAt:      database.TimestamptzFromTime(createdAt),
		UpdatedAt:      database.TimestamptzFromTime(updatedAt),
	})
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return WeightEntry{}, ErrForbidden
		}
		return WeightEntry{}, fmt.Errorf("users.UpsertWeightEntrySync: %w", err)
	}
	return mapWeightEntryRow(row), nil
}

// SoftDeleteWeightEntrySync soft-deletes a weight entry during sync push.
func (r *PostgresRepository) SoftDeleteWeightEntrySync(ctx context.Context, id, userID uuid.UUID, ts time.Time) (WeightEntry, error) {
	row, err := r.store.Queries(ctx).SoftDeleteWeightEntrySync(ctx, db.SoftDeleteWeightEntrySyncParams{
		ID:        id,
		UserID:    userID,
		DeletedAt: database.TimestamptzFromTime(ts),
		UpdatedAt: database.TimestamptzFromTime(ts),
	})
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return WeightEntry{}, ErrNotFound
		}
		return WeightEntry{}, fmt.Errorf("users.SoftDeleteWeightEntrySync: %w", err)
	}
	return mapWeightEntryRow(row), nil
}

// PullWeightEntryChanges returns weight entry deltas after the cursor.
func (r *PostgresRepository) PullWeightEntryChanges(ctx context.Context, userID uuid.UUID, cursorTS time.Time, cursorID uuid.UUID, limit int32) ([]WeightEntry, error) {
	rows, err := r.store.Queries(ctx).PullWeightEntryChanges(ctx, db.PullWeightEntryChangesParams{
		UserID:   userID,
		CursorTs: database.TimestamptzFromTime(cursorTS),
		CursorID: cursorID,
		Lim:      limit,
	})
	if err != nil {
		return nil, fmt.Errorf("users.PullWeightEntryChanges: %w", err)
	}
	out := make([]WeightEntry, 0, len(rows))
	for _, row := range rows {
		out = append(out, mapWeightEntryRow(row))
	}
	return out, nil
}

func mapUserByIDRow(row db.GetUserByIDRow) UserRecord {
	return UserRecord{
		ID:            row.ID,
		Email:         row.Email,
		Handle:        row.Handle,
		DisplayName:   row.DisplayName,
		Bio:           row.Bio,
		Specialty:     row.Specialty,
		AvatarPreset:  database.TextToPtr(row.AvatarPreset),
		AvatarURL:     database.TextToPtr(row.AvatarUrl),
		BirthDate:     database.DateToStringPtr(row.BirthDate),
		BiologicalSex: database.TextToPtr(row.BiologicalSex),
		HeightCm:      database.NumericToFloat64Ptr(row.HeightCm),
		StartWeightKg: database.NumericToFloat64Ptr(row.StartWeightKg),
		GoalWeightKg:  database.NumericToFloat64Ptr(row.GoalWeightKg),
		CreatedAt:     timeutil.TruncateMillisUTC(row.CreatedAt.Time),
		UpdatedAt:     timeutil.TruncateMillisUTC(row.UpdatedAt.Time),
		Version:       row.Version,
	}
}

func mapPreferencesRow(row db.UserPreference) UserPreferences {
	return UserPreferences{
		ID:                   row.ID,
		WeightUnit:           row.WeightUnit,
		HeightUnit:           row.HeightUnit,
		FoodUnit:             row.FoodUnit,
		EnergyUnit:           row.EnergyUnit,
		WaterUnit:            row.WaterUnit,
		TimeFormat:           row.TimeFormat,
		WeekStart:            row.WeekStart,
		DecimalSeparator:     row.DecimalSeparator,
		DefaultWaterStepMl:   row.DefaultWaterStepMl,
		MealReminderEnabled:  row.MealReminderEnabled,
		MealReminderTime:     row.MealReminderTime,
		WaterReminderEnabled: row.WaterReminderEnabled,
		HealthSyncEnabled:    row.HealthSyncEnabled,
		Version:              row.Version,
		CreatedAtMs:          timeutil.ToUnixMilli(row.CreatedAt.Time),
		UpdatedAtMs:          timeutil.ToUnixMilli(row.UpdatedAt.Time),
		DeletedAtMs:          database.TimestamptzToMillisPtr(row.DeletedAt),
	}
}

func mapMealSlotRow(row db.UserMealSlot) UserMealSlot {
	return UserMealSlot{
		ID:          row.ID,
		SlotIndex:   int(row.SlotIndex),
		Name:        row.Name,
		Version:     row.Version,
		CreatedAtMs: timeutil.ToUnixMilli(row.CreatedAt.Time),
		UpdatedAtMs: timeutil.ToUnixMilli(row.UpdatedAt.Time),
		DeletedAtMs: database.TimestamptzToMillisPtr(row.DeletedAt),
	}
}

func mapNutritionGoalsRow(row db.NutritionGoal) NutritionGoals {
	return NutritionGoals{
		ID:                  row.ID,
		TargetKcal:          row.TargetKcal,
		MaintenanceKcal:     row.MaintenanceKcal,
		DietType:            row.DietType,
		ProteinPct:          int(row.ProteinPct),
		CarbsPct:            int(row.CarbsPct),
		FatsPct:             int(row.FatsPct),
		LockedMacro:         database.TextToPtr(row.LockedMacro),
		ExerciseDaysPerWeek: int(row.ExerciseDaysPerWeek),
		GoalDeltaPct:        database.NumericToFloat64(row.GoalDeltaPct),
		WaterGoalMl:         row.WaterGoalMl,
		Version:             row.Version,
		CreatedAtMs:         timeutil.ToUnixMilli(row.CreatedAt.Time),
		UpdatedAtMs:         timeutil.ToUnixMilli(row.UpdatedAt.Time),
		DeletedAtMs:         database.TimestamptzToMillisPtr(row.DeletedAt),
	}
}

func mapWeightEntryRow(row db.WeightEntry) WeightEntry {
	src := row.ExternalSource
	return WeightEntry{
		ID:             row.ID,
		WeightKg:       database.NumericToFloat64(row.WeightKg),
		LoggedDate:     database.DateToString(row.LoggedDate),
		RecordedAtMs:   timeutil.ToUnixMilli(row.RecordedAt.Time),
		ContextTag:     row.ContextTag,
		Note:           database.TextToPtr(row.Note),
		ExternalSource: &src,
		Version:        row.Version,
		CreatedAtMs:    timeutil.ToUnixMilli(row.CreatedAt.Time),
		UpdatedAtMs:    timeutil.ToUnixMilli(row.UpdatedAt.Time),
		DeletedAtMs:    database.TimestamptzToMillisPtr(row.DeletedAt),
	}
}

func ptrTimeFromPg(ts pgtype.Timestamptz) *time.Time {
	if !ts.Valid {
		return nil
	}
	t := timeutil.TruncateMillisUTC(ts.Time)
	return &t
}
