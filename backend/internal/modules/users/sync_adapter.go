package users

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"math"
	"strings"
	"time"
	"unicode/utf8"

	"github.com/google/uuid"

	"github.com/Javier0703/iron/backend/internal/modules/sync"
	"github.com/Javier0703/iron/backend/internal/platform/timeutil"
)

// SyncHandlers returns the 5 EntitySyncHandlers owned by the users module.
func (s *Service) SyncHandlers() []sync.EntitySyncHandler {
	return []sync.EntitySyncHandler{
		&userProfileSyncHandler{svc: s},
		&userPreferencesSyncHandler{svc: s},
		&userMealSlotSyncHandler{svc: s},
		&nutritionGoalSyncHandler{svc: s},
		&weightEntrySyncHandler{svc: s},
	}
}

func decodeSyncPayload(raw json.RawMessage, dst any) bool {
	if len(raw) == 0 || string(raw) == "null" {
		return false
	}
	return json.Unmarshal(raw, dst) == nil
}

func clampLimit(limit int) int32 {
	if limit < 1 {
		return 1
	}
	if limit > 500 {
		return 500
	}
	return int32(limit) //nolint:gosec // bounded 1..500
}

func structToMap(v any) map[string]any {
	b, err := json.Marshal(v)
	if err != nil {
		return nil
	}
	var m map[string]any
	if err := json.Unmarshal(b, &m); err != nil {
		return nil
	}
	return m
}

// -----------------------------------------------------------------------------
// 1. user_profile
// -----------------------------------------------------------------------------

type userProfileSyncHandler struct{ svc *Service }

func (h *userProfileSyncHandler) EntityType() string { return sync.EntityUserProfile }

func (h *userProfileSyncHandler) ApplyOperation(ctx context.Context, userID uuid.UUID, op sync.PushOperation) (sync.PushResultItem, error) {
	if op.EntityID != userID {
		return sync.NewRejectedResult(op, "FORBIDDEN"), nil
	}
	if op.OpType == sync.OpDelete {
		return sync.NewRejectedResult(op, "FORBIDDEN"), nil
	}

	var payload struct {
		DisplayName   *string  `json:"display_name"`
		Handle        *string  `json:"handle"`
		Bio           *string  `json:"bio"`
		Specialty     *string  `json:"specialty"`
		AvatarPreset  *string  `json:"avatar_preset"`
		BirthDate     *string  `json:"birth_date"`
		BiologicalSex *string  `json:"biological_sex"`
		HeightCm      *float64 `json:"height_cm"`
		StartWeightKg *float64 `json:"start_weight_kg"`
		GoalWeightKg  *float64 `json:"goal_weight_kg"`
	}
	if !decodeSyncPayload(op.Payload, &payload) {
		return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
	}

	existing, err := h.svc.repo.GetUserByIDIncludeDeleted(ctx, userID)
	if err != nil {
		if errors.Is(err, ErrNotFound) {
			return sync.NewRejectedResult(op, "NOT_FOUND"), nil
		}
		return sync.PushResultItem{}, err
	}
	if existing.DeletedAt != nil {
		return sync.NewRejectedResult(op, "FORBIDDEN"), nil
	}
	if sync.IsStale(existing.UpdatedAt, existing.Version, op.ClientUpdatedAtMs, op.BaseVersion) {
		prof, profErr := h.svc.GetProfile(ctx, userID)
		if profErr != nil {
			return sync.PushResultItem{}, profErr
		}
		return sync.NewStaleResult(op, existing.Version, timeutil.ToUnixMilli(existing.UpdatedAt), structToMap(prof)), nil
	}

	if payload.DisplayName != nil {
		name := strings.TrimSpace(*payload.DisplayName)
		if n := utf8.RuneCountInString(name); n < 2 || n > 60 {
			return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
		}
		existing.DisplayName = name
	}
	if payload.Handle != nil {
		norm, valErr := validateHandle(*payload.Handle)
		if valErr != nil {
			return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
		}
		taken, chkErr := h.svc.repo.IsHandleTakenByOther(ctx, userID, norm)
		if chkErr != nil {
			return sync.PushResultItem{}, chkErr
		}
		if taken {
			return sync.NewRejectedResult(op, "HANDLE_TAKEN"), nil
		}
		existing.Handle = norm
	}
	if payload.Bio != nil {
		bio := strings.TrimSpace(*payload.Bio)
		if utf8.RuneCountInString(bio) > 180 {
			return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
		}
		existing.Bio = bio
	}
	if payload.Specialty != nil {
		if _, ok := validSpecialties[*payload.Specialty]; !ok {
			return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
		}
		existing.Specialty = *payload.Specialty
	}
	if payload.AvatarPreset != nil {
		v := strings.TrimSpace(*payload.AvatarPreset)
		if v == "" {
			existing.AvatarPreset = nil
		} else {
			existing.AvatarPreset = &v
		}
	}
	if payload.BirthDate != nil {
		parsed, pErr := time.Parse("2006-01-02", strings.TrimSpace(*payload.BirthDate))
		if pErr != nil {
			return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
		}
		age := ComputeAgeYears(parsed, h.svc.now())
		if age < 13 || age > 120 {
			return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
		}
		formatted := parsed.UTC().Format("2006-01-02")
		existing.BirthDate = &formatted
	}
	if payload.BiologicalSex != nil {
		if _, ok := validSexes[*payload.BiologicalSex]; !ok {
			return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
		}
		sCopy := *payload.BiologicalSex
		existing.BiologicalSex = &sCopy
	}
	if payload.HeightCm != nil {
		if *payload.HeightCm < 80 || *payload.HeightCm > 260 {
			return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
		}
		v := roundTo2(*payload.HeightCm)
		existing.HeightCm = &v
	}
	if payload.StartWeightKg != nil {
		if *payload.StartWeightKg < 20 || *payload.StartWeightKg > 400 {
			return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
		}
		v := roundTo2(*payload.StartWeightKg)
		existing.StartWeightKg = &v
	}
	if payload.GoalWeightKg != nil {
		if *payload.GoalWeightKg < 20 || *payload.GoalWeightKg > 400 {
			return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
		}
		v := roundTo2(*payload.GoalWeightKg)
		existing.GoalWeightKg = &v
	}

	incomingTS := timeutil.FromUnixMilli(op.ClientUpdatedAtMs)
	updated, err := h.svc.repo.UpdateUserProfile(ctx, existing, incomingTS)
	if err != nil {
		if errors.Is(err, ErrHandleTaken) {
			return sync.NewRejectedResult(op, "HANDLE_TAKEN"), nil
		}
		return sync.PushResultItem{}, err
	}
	prof, err := h.svc.GetProfile(ctx, userID)
	if err != nil {
		return sync.PushResultItem{}, err
	}
	return sync.NewAppliedResult(op, updated.Version, timeutil.ToUnixMilli(updated.UpdatedAt), structToMap(prof)), nil
}

func (h *userProfileSyncHandler) PullChanges(ctx context.Context, userID uuid.UUID, cursorTS time.Time, cursorID uuid.UUID, limit int) ([]sync.ChangeRecord, error) {
	rows, err := h.svc.repo.PullUserProfileChanges(ctx, userID, cursorTS, cursorID, clampLimit(limit))
	if err != nil {
		return nil, err
	}
	out := make([]sync.ChangeRecord, 0, len(rows))
	for _, row := range rows {
		var delMs *int64
		if row.DeletedAt != nil {
			v := timeutil.ToUnixMilli(*row.DeletedAt)
			delMs = &v
		}
		var data map[string]any
		if delMs == nil {
			entitlements, entErr := h.svc.repo.GetEntitlements(ctx, userID)
			if entErr != nil && !errors.Is(entErr, ErrNotFound) {
				return nil, entErr
			}
			latestWt, wtErr := h.svc.repo.GetLatestWeightKg(ctx, userID)
			if wtErr != nil {
				return nil, wtErr
			}
			prof := h.svc.assembleUserProfile(row, entitlements, latestWt)
			data = structToMap(prof)
		}
		out = append(out, sync.NewChangeRecord(sync.EntityUserProfile, row.ID, row.Version, timeutil.ToUnixMilli(row.UpdatedAt), delMs, data))
	}
	return out, nil
}

// -----------------------------------------------------------------------------
// 2. user_preferences
// -----------------------------------------------------------------------------

type userPreferencesSyncHandler struct{ svc *Service }

func (h *userPreferencesSyncHandler) EntityType() string { return sync.EntityUserPreferences }

func (h *userPreferencesSyncHandler) ApplyOperation(ctx context.Context, userID uuid.UUID, op sync.PushOperation) (sync.PushResultItem, error) {
	existing, ownerID, err := h.svc.repo.GetUserPreferencesByID(ctx, op.EntityID)
	if err != nil && !errors.Is(err, ErrNotFound) {
		return sync.PushResultItem{}, err
	}
	if err == nil {
		if ownerID != userID {
			return sync.NewRejectedResult(op, "FORBIDDEN"), nil
		}
		if sync.IsStale(timeutil.FromUnixMilli(existing.UpdatedAtMs), existing.Version, op.ClientUpdatedAtMs, op.BaseVersion) {
			return sync.NewStaleResult(op, existing.Version, existing.UpdatedAtMs, structToMap(existing)), nil
		}
	}

	incomingTS := timeutil.FromUnixMilli(op.ClientUpdatedAtMs)
	if op.OpType == sync.OpDelete {
		if errors.Is(err, ErrNotFound) {
			return sync.NewAppliedResult(op, 1, op.ClientUpdatedAtMs, nil), nil
		}
		affected, delErr := h.svc.repo.SoftDeleteUserPreferences(ctx, op.EntityID, userID, incomingTS)
		if delErr != nil {
			return sync.PushResultItem{}, delErr
		}
		if affected == 0 {
			return sync.NewRejectedResult(op, "FORBIDDEN"), nil
		}
		updated, _, getErr := h.svc.repo.GetUserPreferencesByID(ctx, op.EntityID)
		if getErr != nil {
			return sync.NewAppliedResult(op, existing.Version+1, op.ClientUpdatedAtMs, nil), nil
		}
		return sync.NewAppliedResult(op, updated.Version, updated.UpdatedAtMs, nil), nil
	}

	var payload UpsertUserPreferencesInput
	if !decodeSyncPayload(op.Payload, &payload) {
		return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
	}
	payload.ID = op.EntityID
	if valErr := ValidateUserPreferencesInput(payload); valErr != nil {
		return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
	}

	// Also check if user already has a preferences row under another UUID (UNIQUE user_id)
	if errors.Is(err, ErrNotFound) {
		cur, curErr := h.svc.repo.GetUserPreferencesByUserID(ctx, userID)
		if curErr == nil && sync.IsStale(timeutil.FromUnixMilli(cur.UpdatedAtMs), cur.Version, op.ClientUpdatedAtMs, op.BaseVersion) {
			return sync.NewStaleResult(op, cur.Version, cur.UpdatedAtMs, structToMap(cur)), nil
		}
	}

	saved, saveErr := h.svc.repo.UpsertUserPreferences(ctx, userID, payload, incomingTS)
	if saveErr != nil {
		return sync.PushResultItem{}, saveErr
	}
	return sync.NewAppliedResult(op, saved.Version, saved.UpdatedAtMs, structToMap(saved)), nil
}

func (h *userPreferencesSyncHandler) PullChanges(ctx context.Context, userID uuid.UUID, cursorTS time.Time, cursorID uuid.UUID, limit int) ([]sync.ChangeRecord, error) {
	rows, err := h.svc.repo.PullUserPreferencesChanges(ctx, userID, cursorTS, cursorID, clampLimit(limit))
	if err != nil {
		return nil, err
	}
	out := make([]sync.ChangeRecord, 0, len(rows))
	for _, row := range rows {
		out = append(out, sync.NewChangeRecord(sync.EntityUserPreferences, row.ID, row.Version, row.UpdatedAtMs, row.DeletedAtMs, structToMap(row)))
	}
	return out, nil
}

// -----------------------------------------------------------------------------
// 3. user_meal_slot
// -----------------------------------------------------------------------------

type userMealSlotSyncHandler struct{ svc *Service }

func (h *userMealSlotSyncHandler) EntityType() string { return sync.EntityUserMealSlot }

func (h *userMealSlotSyncHandler) ApplyOperation(ctx context.Context, userID uuid.UUID, op sync.PushOperation) (sync.PushResultItem, error) {
	existing, ownerID, err := h.svc.repo.GetMealSlotByID(ctx, op.EntityID)
	if err != nil && !errors.Is(err, ErrNotFound) {
		return sync.PushResultItem{}, err
	}
	if err == nil {
		if ownerID != userID {
			return sync.NewRejectedResult(op, "FORBIDDEN"), nil
		}
		if sync.IsStale(timeutil.FromUnixMilli(existing.UpdatedAtMs), existing.Version, op.ClientUpdatedAtMs, op.BaseVersion) {
			return sync.NewStaleResult(op, existing.Version, existing.UpdatedAtMs, structToMap(existing)), nil
		}
	}

	incomingTS := timeutil.FromUnixMilli(op.ClientUpdatedAtMs)
	if op.OpType == sync.OpDelete {
		if errors.Is(err, ErrNotFound) {
			return sync.NewAppliedResult(op, 1, op.ClientUpdatedAtMs, nil), nil
		}
		affected, delErr := h.svc.repo.SoftDeleteMealSlotSync(ctx, op.EntityID, userID, incomingTS)
		if delErr != nil {
			return sync.PushResultItem{}, delErr
		}
		if affected == 0 {
			return sync.NewRejectedResult(op, "FORBIDDEN"), nil
		}
		updated, _, getErr := h.svc.repo.GetMealSlotByID(ctx, op.EntityID)
		if getErr != nil {
			return sync.NewAppliedResult(op, existing.Version+1, op.ClientUpdatedAtMs, nil), nil
		}
		return sync.NewAppliedResult(op, updated.Version, updated.UpdatedAtMs, nil), nil
	}

	var payload struct {
		SlotIndex   int    `json:"slot_index"`
		Name        string `json:"name"`
		CreatedAtMs *int64 `json:"created_at_ms"`
	}
	if !decodeSyncPayload(op.Payload, &payload) {
		return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
	}
	name := strings.TrimSpace(payload.Name)
	if payload.SlotIndex < 0 || payload.SlotIndex > 7 || utf8.RuneCountInString(name) < 1 || utf8.RuneCountInString(name) > 40 {
		return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
	}
	createdTS := incomingTS
	if payload.CreatedAtMs != nil && *payload.CreatedAtMs > 0 {
		createdTS = timeutil.FromUnixMilli(*payload.CreatedAtMs)
	}

	saved, saveErr := h.svc.repo.UpsertMealSlotSync(ctx, userID, op.EntityID, payload.SlotIndex, name, createdTS, incomingTS)
	if saveErr != nil {
		if errors.Is(saveErr, ErrForbidden) {
			return sync.NewRejectedResult(op, "FORBIDDEN"), nil
		}
		if errors.Is(saveErr, ErrValidation) {
			return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
		}
		return sync.PushResultItem{}, saveErr
	}
	return sync.NewAppliedResult(op, saved.Version, saved.UpdatedAtMs, structToMap(saved)), nil
}

func (h *userMealSlotSyncHandler) PullChanges(ctx context.Context, userID uuid.UUID, cursorTS time.Time, cursorID uuid.UUID, limit int) ([]sync.ChangeRecord, error) {
	rows, err := h.svc.repo.PullMealSlotChanges(ctx, userID, cursorTS, cursorID, clampLimit(limit))
	if err != nil {
		return nil, err
	}
	out := make([]sync.ChangeRecord, 0, len(rows))
	for _, row := range rows {
		out = append(out, sync.NewChangeRecord(sync.EntityUserMealSlot, row.ID, row.Version, row.UpdatedAtMs, row.DeletedAtMs, structToMap(row)))
	}
	return out, nil
}

// -----------------------------------------------------------------------------
// 4. nutrition_goal
// -----------------------------------------------------------------------------

type nutritionGoalSyncHandler struct{ svc *Service }

func (h *nutritionGoalSyncHandler) EntityType() string { return sync.EntityNutritionGoal }

func (h *nutritionGoalSyncHandler) ApplyOperation(ctx context.Context, userID uuid.UUID, op sync.PushOperation) (sync.PushResultItem, error) {
	existing, ownerID, err := h.svc.repo.GetNutritionGoalByID(ctx, op.EntityID)
	if err != nil && !errors.Is(err, ErrNotFound) {
		return sync.PushResultItem{}, err
	}
	if err == nil {
		if ownerID != userID {
			return sync.NewRejectedResult(op, "FORBIDDEN"), nil
		}
		if sync.IsStale(timeutil.FromUnixMilli(existing.UpdatedAtMs), existing.Version, op.ClientUpdatedAtMs, op.BaseVersion) {
			return sync.NewStaleResult(op, existing.Version, existing.UpdatedAtMs, structToMap(existing)), nil
		}
	}

	incomingTS := timeutil.FromUnixMilli(op.ClientUpdatedAtMs)
	if op.OpType == sync.OpDelete {
		if errors.Is(err, ErrNotFound) {
			return sync.NewAppliedResult(op, 1, op.ClientUpdatedAtMs, nil), nil
		}
		affected, delErr := h.svc.repo.SoftDeleteNutritionGoalSync(ctx, op.EntityID, userID, incomingTS)
		if delErr != nil {
			return sync.PushResultItem{}, delErr
		}
		if affected == 0 {
			return sync.NewRejectedResult(op, "FORBIDDEN"), nil
		}
		updated, _, getErr := h.svc.repo.GetNutritionGoalByID(ctx, op.EntityID)
		if getErr != nil {
			return sync.NewAppliedResult(op, existing.Version+1, op.ClientUpdatedAtMs, nil), nil
		}
		return sync.NewAppliedResult(op, updated.Version, updated.UpdatedAtMs, nil), nil
	}

	var payload UpsertNutritionGoalsInput
	if !decodeSyncPayload(op.Payload, &payload) {
		return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
	}
	payload.ID = op.EntityID
	if valErr := ValidateNutritionGoalsInput(payload); valErr != nil {
		return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
	}

	if errors.Is(err, ErrNotFound) {
		cur, curErr := h.svc.repo.GetNutritionGoalsByUserID(ctx, userID)
		if curErr == nil && sync.IsStale(timeutil.FromUnixMilli(cur.UpdatedAtMs), cur.Version, op.ClientUpdatedAtMs, op.BaseVersion) {
			return sync.NewStaleResult(op, cur.Version, cur.UpdatedAtMs, structToMap(cur)), nil
		}
	}

	saved, saveErr := h.svc.repo.UpsertNutritionGoals(ctx, userID, payload, incomingTS)
	if saveErr != nil {
		return sync.PushResultItem{}, saveErr
	}
	return sync.NewAppliedResult(op, saved.Version, saved.UpdatedAtMs, structToMap(saved)), nil
}

func (h *nutritionGoalSyncHandler) PullChanges(ctx context.Context, userID uuid.UUID, cursorTS time.Time, cursorID uuid.UUID, limit int) ([]sync.ChangeRecord, error) {
	rows, err := h.svc.repo.PullNutritionGoalChanges(ctx, userID, cursorTS, cursorID, clampLimit(limit))
	if err != nil {
		return nil, err
	}
	out := make([]sync.ChangeRecord, 0, len(rows))
	for _, row := range rows {
		out = append(out, sync.NewChangeRecord(sync.EntityNutritionGoal, row.ID, row.Version, row.UpdatedAtMs, row.DeletedAtMs, structToMap(row)))
	}
	return out, nil
}

// -----------------------------------------------------------------------------
// 5. weight_entry
// -----------------------------------------------------------------------------

type weightEntrySyncHandler struct{ svc *Service }

func (h *weightEntrySyncHandler) EntityType() string { return sync.EntityWeightEntry }

func (h *weightEntrySyncHandler) ApplyOperation(ctx context.Context, userID uuid.UUID, op sync.PushOperation) (sync.PushResultItem, error) {
	existing, ownerID, err := h.svc.repo.GetWeightEntryByID(ctx, op.EntityID)
	if err != nil && !errors.Is(err, ErrNotFound) {
		return sync.PushResultItem{}, err
	}
	if err == nil {
		if ownerID != userID {
			return sync.NewRejectedResult(op, "FORBIDDEN"), nil
		}
		if sync.IsStale(timeutil.FromUnixMilli(existing.UpdatedAtMs), existing.Version, op.ClientUpdatedAtMs, op.BaseVersion) {
			return sync.NewStaleResult(op, existing.Version, existing.UpdatedAtMs, structToMap(existing)), nil
		}
	}

	incomingTS := timeutil.FromUnixMilli(op.ClientUpdatedAtMs)
	if op.OpType == sync.OpDelete {
		if errors.Is(err, ErrNotFound) {
			return sync.NewAppliedResult(op, 1, op.ClientUpdatedAtMs, nil), nil
		}
		updated, delErr := h.svc.repo.SoftDeleteWeightEntrySync(ctx, op.EntityID, userID, incomingTS)
		if delErr != nil {
			if errors.Is(delErr, ErrNotFound) {
				return sync.NewRejectedResult(op, "FORBIDDEN"), nil
			}
			return sync.PushResultItem{}, delErr
		}
		return sync.NewAppliedResult(op, updated.Version, updated.UpdatedAtMs, nil), nil
	}

	var payload struct {
		WeightKg       float64 `json:"weight_kg"`
		LoggedDate     string  `json:"logged_date"`
		RecordedAtMs   int64   `json:"recorded_at_ms"`
		ContextTag     string  `json:"context_tag"`
		Note           *string `json:"note"`
		ExternalSource *string `json:"external_source"`
		CreatedAtMs    *int64  `json:"created_at_ms"`
	}
	if !decodeSyncPayload(op.Payload, &payload) {
		return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
	}
	if math.IsNaN(payload.WeightKg) || math.IsInf(payload.WeightKg, 0) {
		return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
	}
	cleaned, valErr := ValidateWeightEntryInput(UpsertWeightEntryInput{
		ID:           op.EntityID,
		WeightKg:     payload.WeightKg,
		LoggedDate:   payload.LoggedDate,
		RecordedAtMs: payload.RecordedAtMs,
		ContextTag:   payload.ContextTag,
		Note:         payload.Note,
	})
	if valErr != nil {
		return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
	}
	extSource := "manual"
	if payload.ExternalSource != nil {
		switch *payload.ExternalSource {
		case "manual", "apple_health", "health_connect":
			extSource = *payload.ExternalSource
		default:
			return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
		}
	}
	createdTS := incomingTS
	if payload.CreatedAtMs != nil && *payload.CreatedAtMs > 0 {
		createdTS = timeutil.FromUnixMilli(*payload.CreatedAtMs)
	}

	saved, saveErr := h.svc.repo.UpsertWeightEntrySync(ctx, userID, cleaned, extSource, createdTS, incomingTS)
	if saveErr != nil {
		if errors.Is(saveErr, ErrForbidden) {
			return sync.NewRejectedResult(op, "FORBIDDEN"), nil
		}
		return sync.PushResultItem{}, fmt.Errorf("weightEntrySyncHandler: %w", saveErr)
	}
	return sync.NewAppliedResult(op, saved.Version, saved.UpdatedAtMs, structToMap(saved)), nil
}

func (h *weightEntrySyncHandler) PullChanges(ctx context.Context, userID uuid.UUID, cursorTS time.Time, cursorID uuid.UUID, limit int) ([]sync.ChangeRecord, error) {
	rows, err := h.svc.repo.PullWeightEntryChanges(ctx, userID, cursorTS, cursorID, clampLimit(limit))
	if err != nil {
		return nil, err
	}
	out := make([]sync.ChangeRecord, 0, len(rows))
	for _, row := range rows {
		out = append(out, sync.NewChangeRecord(sync.EntityWeightEntry, row.ID, row.Version, row.UpdatedAtMs, row.DeletedAtMs, structToMap(row)))
	}
	return out, nil
}
