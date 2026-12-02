package nutrition

import (
	"context"
	"encoding/json"
	"errors"
	"math"
	"strings"
	"time"
	"unicode/utf8"

	"github.com/google/uuid"

	"github.com/Javier0703/iron/backend/internal/modules/sync"
	"github.com/Javier0703/iron/backend/internal/modules/users"
	"github.com/Javier0703/iron/backend/internal/platform/database"
	"github.com/Javier0703/iron/backend/internal/platform/timeutil"
)

// SyncHandlers returns the 4 EntitySyncHandlers owned by the nutrition module.
func SyncHandlers(repo SyncRepoPort, mealSlots users.MealSlotOwnershipChecker) []sync.EntitySyncHandler {
	return []sync.EntitySyncHandler{
		&foodSyncHandler{repo: repo},
		&recipeSyncHandler{repo: repo},
		&diaryEntrySyncHandler{repo: repo, mealSlots: mealSlots},
		&waterLogSyncHandler{repo: repo},
	}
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

func toMap(v any) map[string]any {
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

func mapDomainSyncError(op sync.PushOperation, err error) (sync.PushResultItem, bool) {
	switch {
	case errors.Is(err, ErrForbidden):
		return sync.NewRejectedResult(op, "FORBIDDEN"), true
	case errors.Is(err, ErrValidation):
		return sync.NewRejectedResult(op, "VALIDATION_ERROR"), true
	default:
		return sync.PushResultItem{}, false
	}
}

// -----------------------------------------------------------------------------
// 1. food_item
// -----------------------------------------------------------------------------

type foodSyncHandler struct{ repo SyncRepoPort }

func (h *foodSyncHandler) EntityType() string { return sync.EntityFoodItem }

func (h *foodSyncHandler) ApplyOperation(ctx context.Context, userID uuid.UUID, op sync.PushOperation) (sync.PushResultItem, error) {
	existing, found, err := h.repo.GetFoodSyncByID(ctx, op.EntityID)
	if err != nil {
		return sync.PushResultItem{}, err
	}
	if found {
		if existing.OwnerUserID == nil || *existing.OwnerUserID != userID {
			return sync.NewRejectedResult(op, "FORBIDDEN"), nil
		}
		if sync.IsStale(timeutil.FromUnixMilli(existing.UpdatedAtMs), existing.Version, op.ClientUpdatedAtMs, op.BaseVersion) {
			return sync.NewStaleResult(op, existing.Version, existing.UpdatedAtMs, toMap(existing)), nil
		}
	}

	incomingTS := timeutil.FromUnixMilli(op.ClientUpdatedAtMs)
	if op.OpType == sync.OpDelete {
		if !found {
			return sync.NewAppliedResult(op, 1, op.ClientUpdatedAtMs, nil), nil
		}
		deleted, ok, delErr := h.repo.SoftDeleteFoodSync(ctx, op.EntityID, userID, incomingTS)
		if delErr != nil {
			return sync.PushResultItem{}, delErr
		}
		if !ok {
			return sync.NewRejectedResult(op, "FORBIDDEN"), nil
		}
		return sync.NewAppliedResult(op, deleted.Version, deleted.UpdatedAtMs, nil), nil
	}

	var payload struct {
		Name            string          `json:"name"`
		Brand           json.RawMessage `json:"brand"`
		Barcode         json.RawMessage `json:"barcode"`
		BaseAmountG     float64         `json:"base_amount_g"`
		DefaultServingG *float64        `json:"default_serving_g"`
		ServingLabel    string          `json:"serving_label"`
		Kcal            *float64        `json:"kcal"`
		ProteinG        float64         `json:"protein_g"`
		CarbsG          float64         `json:"carbs_g"`
		FatsG           float64         `json:"fats_g"`
		Micronutrients  json.RawMessage `json:"micronutrients"`
		CreatedAtMs     *int64          `json:"created_at_ms"`
	}
	if len(op.Payload) == 0 || json.Unmarshal(op.Payload, &payload) != nil {
		return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
	}

	var (
		brand       *string
		clearBrand  bool
		barcode     *string
		clearCode   bool
		microPatch  *MicronutrientsPatch
		clearMicros bool
	)
	if decodeNullableString(payload.Brand, &brand, &clearBrand) != nil ||
		decodeNullableString(payload.Barcode, &barcode, &clearCode) != nil ||
		decodeMicronutrientsPatch(payload.Micronutrients, &microPatch, &clearMicros) != nil {
		return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
	}

	resolvedBrand := brand
	if !clearBrand && brand == nil && found {
		resolvedBrand = existing.Brand
	}
	resolvedBarcode := barcode
	if !clearCode && barcode == nil && found {
		resolvedBarcode = existing.Barcode
	}

	var resolvedMicros *Micronutrients
	if clearMicros {
		resolvedMicros = &Micronutrients{}
	} else {
		if found && existing.Micronutrients != nil {
			copyMicros := *existing.Micronutrients
			resolvedMicros = &copyMicros
		} else {
			resolvedMicros = &Micronutrients{}
		}
		applyMicronutrientsPatch(resolvedMicros, microPatch)
	}

	defServing := payload.BaseAmountG
	if payload.DefaultServingG != nil {
		defServing = *payload.DefaultServingG
	}

	var kcalVal float64
	if payload.Kcal != nil {
		kcalVal = *payload.Kcal
	} else {
		if !isFiniteRange(payload.ProteinG, 10000) || !isFiniteRange(payload.CarbsG, 10000) || !isFiniteRange(payload.FatsG, 10000) {
			return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
		}
		kcalVal = computeAutoKcal(payload.ProteinG, payload.CarbsG, payload.FatsG)
	}

	cleaned, valErr := validateAndNormalizeFood(FoodSyncRecord{
		ID:              op.EntityID,
		OwnerUserID:     &userID,
		Name:            payload.Name,
		Brand:           resolvedBrand,
		Barcode:         resolvedBarcode,
		Source:          "user",
		BaseAmountG:     payload.BaseAmountG,
		DefaultServingG: defServing,
		ServingLabel:    payload.ServingLabel,
		Kcal:            kcalVal,
		ProteinG:        payload.ProteinG,
		CarbsG:          payload.CarbsG,
		FatsG:           payload.FatsG,
		Micronutrients:  resolvedMicros,
	})
	if valErr != nil {
		return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
	}

	createdTS := incomingTS
	if payload.CreatedAtMs != nil && *payload.CreatedAtMs > 0 {
		createdTS = timeutil.FromUnixMilli(*payload.CreatedAtMs)
	}

	saved, saveErr := h.repo.UpsertFoodSync(ctx, userID, cleaned, createdTS, incomingTS)
	if saveErr != nil {
		if database.IsForeignKeyViolation(saveErr) {
			return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
		}
		return sync.PushResultItem{}, saveErr
	}
	return sync.NewAppliedResult(op, saved.Version, saved.UpdatedAtMs, toMap(saved)), nil
}

func (h *foodSyncHandler) PullChanges(ctx context.Context, userID uuid.UUID, cursorTS time.Time, cursorID uuid.UUID, limit int) ([]sync.ChangeRecord, error) {
	rows, err := h.repo.PullUserFoodChanges(ctx, userID, cursorTS, cursorID, clampLimit(limit))
	if err != nil {
		return nil, err
	}
	out := make([]sync.ChangeRecord, 0, len(rows))
	for _, row := range rows {
		out = append(out, sync.NewChangeRecord(sync.EntityFoodItem, row.ID, row.Version, row.UpdatedAtMs, row.DeletedAtMs, toMap(row)))
	}
	return out, nil
}

// -----------------------------------------------------------------------------
// 2. recipe
// -----------------------------------------------------------------------------

type recipeSyncHandler struct{ repo SyncRepoPort }

func (h *recipeSyncHandler) EntityType() string { return sync.EntityRecipe }

func (h *recipeSyncHandler) ApplyOperation(ctx context.Context, userID uuid.UUID, op sync.PushOperation) (sync.PushResultItem, error) {
	existing, ownerID, found, err := h.repo.GetRecipeSyncByID(ctx, op.EntityID)
	if err != nil {
		return sync.PushResultItem{}, err
	}
	if found {
		if ownerID != userID {
			return sync.NewRejectedResult(op, "FORBIDDEN"), nil
		}
		if sync.IsStale(timeutil.FromUnixMilli(existing.UpdatedAtMs), existing.Version, op.ClientUpdatedAtMs, op.BaseVersion) {
			return sync.NewStaleResult(op, existing.Version, existing.UpdatedAtMs, toMap(existing)), nil
		}
	}

	incomingTS := timeutil.FromUnixMilli(op.ClientUpdatedAtMs)
	if op.OpType == sync.OpDelete {
		if !found {
			return sync.NewAppliedResult(op, 1, op.ClientUpdatedAtMs, nil), nil
		}
		deleted, ok, delErr := h.repo.SoftDeleteRecipeSync(ctx, op.EntityID, userID, incomingTS)
		if delErr != nil {
			return sync.PushResultItem{}, delErr
		}
		if !ok {
			return sync.NewRejectedResult(op, "FORBIDDEN"), nil
		}
		return sync.NewAppliedResult(op, deleted.Version, deleted.UpdatedAtMs, nil), nil
	}

	var payload struct {
		Name          string                       `json:"name"`
		ServingsYield float64                      `json:"servings_yield"`
		Ingredients   []RecipeIngredientSyncRecord `json:"ingredients"`
		CreatedAtMs   *int64                       `json:"created_at_ms"`
	}
	if len(op.Payload) == 0 || json.Unmarshal(op.Payload, &payload) != nil {
		return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
	}
	name := strings.TrimSpace(payload.Name)
	if utf8.RuneCountInString(name) < 1 || utf8.RuneCountInString(name) > 140 ||
		!isFiniteExclusiveMin(payload.ServingsYield, 1000) ||
		len(payload.Ingredients) == 0 || len(payload.Ingredients) > 100 {
		return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
	}

	seenFoods := make(map[uuid.UUID]struct{}, len(payload.Ingredients))
	cleanIngs := make([]RecipeIngredientSyncRecord, 0, len(payload.Ingredients))
	for _, ing := range payload.Ingredients {
		if ing.ID == uuid.Nil || ing.FoodID == uuid.Nil ||
			!isFiniteExclusiveMin(ing.AmountG, 100000) ||
			ing.Position < 0 || ing.Position > math.MaxInt16 {
			return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
		}
		if _, verified := seenFoods[ing.FoodID]; !verified {
			food, fFound, fErr := h.repo.GetFoodSyncByID(ctx, ing.FoodID)
			if fErr != nil {
				return sync.PushResultItem{}, fErr
			}
			if !fFound || food.DeletedAtMs != nil {
				return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
			}
			if food.OwnerUserID != nil && *food.OwnerUserID != userID {
				return sync.NewRejectedResult(op, "FORBIDDEN"), nil
			}
			seenFoods[ing.FoodID] = struct{}{}
		}
		cleanIngs = append(cleanIngs, RecipeIngredientSyncRecord{
			ID:       ing.ID,
			FoodID:   ing.FoodID,
			AmountG:  roundTo(ing.AmountG, 3),
			Position: ing.Position,
		})
	}

	createdTS := incomingTS
	if payload.CreatedAtMs != nil && *payload.CreatedAtMs > 0 {
		createdTS = timeutil.FromUnixMilli(*payload.CreatedAtMs)
	}

	saved, saveErr := h.repo.UpsertRecipeSync(ctx, userID, RecipeSyncRecord{
		ID:            op.EntityID,
		Name:          name,
		ServingsYield: roundTo(payload.ServingsYield, 2),
		Ingredients:   cleanIngs,
	}, createdTS, incomingTS)
	if saveErr != nil {
		if database.IsForeignKeyViolation(saveErr) {
			return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
		}
		return sync.PushResultItem{}, saveErr
	}
	return sync.NewAppliedResult(op, saved.Version, saved.UpdatedAtMs, toMap(saved)), nil
}

func (h *recipeSyncHandler) PullChanges(ctx context.Context, userID uuid.UUID, cursorTS time.Time, cursorID uuid.UUID, limit int) ([]sync.ChangeRecord, error) {
	rows, err := h.repo.PullRecipeChanges(ctx, userID, cursorTS, cursorID, clampLimit(limit))
	if err != nil {
		return nil, err
	}
	out := make([]sync.ChangeRecord, 0, len(rows))
	for _, row := range rows {
		out = append(out, sync.NewChangeRecord(sync.EntityRecipe, row.ID, row.Version, row.UpdatedAtMs, row.DeletedAtMs, toMap(row)))
	}
	return out, nil
}

// -----------------------------------------------------------------------------
// 3. diary_entry
// -----------------------------------------------------------------------------

type diaryEntrySyncHandler struct {
	repo      SyncRepoPort
	mealSlots users.MealSlotOwnershipChecker
}

func (h *diaryEntrySyncHandler) EntityType() string { return sync.EntityDiaryEntry }

func (h *diaryEntrySyncHandler) ApplyOperation(ctx context.Context, userID uuid.UUID, op sync.PushOperation) (sync.PushResultItem, error) {
	existing, ownerID, found, err := h.repo.GetDiaryEntrySyncByID(ctx, op.EntityID)
	if err != nil {
		return sync.PushResultItem{}, err
	}
	if found {
		if ownerID != userID {
			return sync.NewRejectedResult(op, "FORBIDDEN"), nil
		}
		if sync.IsStale(timeutil.FromUnixMilli(existing.UpdatedAtMs), existing.Version, op.ClientUpdatedAtMs, op.BaseVersion) {
			return sync.NewStaleResult(op, existing.Version, existing.UpdatedAtMs, toMap(existing)), nil
		}
	}

	incomingTS := timeutil.FromUnixMilli(op.ClientUpdatedAtMs)
	if op.OpType == sync.OpDelete {
		if !found {
			return sync.NewAppliedResult(op, 1, op.ClientUpdatedAtMs, nil), nil
		}
		deleted, ok, delErr := h.repo.SoftDeleteDiaryEntrySync(ctx, op.EntityID, userID, incomingTS)
		if delErr != nil {
			return sync.PushResultItem{}, delErr
		}
		if !ok {
			return sync.NewRejectedResult(op, "FORBIDDEN"), nil
		}
		return sync.NewAppliedResult(op, deleted.Version, deleted.UpdatedAtMs, nil), nil
	}

	var payload struct {
		DiaryDate        string          `json:"diary_date"`
		MealSlotID       uuid.UUID       `json:"meal_slot_id"`
		FoodID           *uuid.UUID      `json:"food_id"`
		RecipeID         *uuid.UUID      `json:"recipe_id"`
		ItemNameSnapshot string          `json:"item_name_snapshot"`
		QuantityG        float64         `json:"quantity_g"`
		ServingsCount    json.RawMessage `json:"servings_count"`
		Kcal             float64         `json:"kcal"`
		ProteinG         float64         `json:"protein_g"`
		CarbsG           float64         `json:"carbs_g"`
		FatsG            float64         `json:"fats_g"`
		CreatedAtMs      *int64          `json:"created_at_ms"`
	}
	if len(op.Payload) == 0 || json.Unmarshal(op.Payload, &payload) != nil {
		return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
	}
	if _, _, dateErr := parseISODate(payload.DiaryDate, "diary_date"); dateErr != nil {
		return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
	}
	hasFood := payload.FoodID != nil && *payload.FoodID != uuid.Nil
	hasRecipe := payload.RecipeID != nil && *payload.RecipeID != uuid.Nil
	if hasFood == hasRecipe {
		return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
	}
	if payload.MealSlotID == uuid.Nil ||
		!isFiniteExclusiveMin(payload.QuantityG, 100000) ||
		!isFiniteRange(payload.Kcal, 100000) ||
		!isFiniteRange(payload.ProteinG, 10000) ||
		!isFiniteRange(payload.CarbsG, 10000) ||
		!isFiniteRange(payload.FatsG, 10000) {
		return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
	}

	var servingsVal *float64
	var clearServings bool
	if decodeNullableFloat(payload.ServingsCount, &servingsVal, &clearServings) != nil {
		return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
	}
	if clearServings {
		servingsVal = nil
	} else if servingsVal == nil && found {
		servingsVal = existing.ServingsCount
	}
	if servingsVal != nil {
		if !isFiniteExclusiveMin(*servingsVal, 1000) {
			return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
		}
		v := roundTo(*servingsVal, 2)
		servingsVal = &v
	}

	if h.mealSlots != nil {
		ownsSlot, slotErr := h.mealSlots.OwnsActiveMealSlot(ctx, userID, payload.MealSlotID)
		if slotErr != nil {
			return sync.PushResultItem{}, slotErr
		}
		if !ownsSlot {
			return sync.NewRejectedResult(op, "FORBIDDEN"), nil
		}
	}

	var resolvedFoodID, resolvedRecipeID *uuid.UUID
	var snapshotName string
	if hasFood {
		food, fFound, fErr := h.repo.GetFoodSyncByID(ctx, *payload.FoodID)
		if fErr != nil {
			return sync.PushResultItem{}, fErr
		}
		if !fFound || food.DeletedAtMs != nil {
			return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
		}
		if food.OwnerUserID != nil && *food.OwnerUserID != userID {
			return sync.NewRejectedResult(op, "FORBIDDEN"), nil
		}
		resolvedFoodID = payload.FoodID
		snapshotName = strings.TrimSpace(payload.ItemNameSnapshot)
		if snapshotName == "" {
			snapshotName = food.Name
		}
	} else {
		rec, recOwnerID, rFound, rErr := h.repo.GetRecipeSyncByID(ctx, *payload.RecipeID)
		if rErr != nil {
			return sync.PushResultItem{}, rErr
		}
		if !rFound || rec.DeletedAtMs != nil {
			return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
		}
		if recOwnerID != userID {
			return sync.NewRejectedResult(op, "FORBIDDEN"), nil
		}
		resolvedRecipeID = payload.RecipeID
		snapshotName = strings.TrimSpace(payload.ItemNameSnapshot)
		if snapshotName == "" {
			snapshotName = rec.Name
		}
	}
	if utf8.RuneCountInString(snapshotName) < 1 || utf8.RuneCountInString(snapshotName) > 140 {
		return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
	}

	createdTS := incomingTS
	if payload.CreatedAtMs != nil && *payload.CreatedAtMs > 0 {
		createdTS = timeutil.FromUnixMilli(*payload.CreatedAtMs)
	}

	saved, saveErr := h.repo.UpsertDiaryEntrySync(ctx, userID, DiaryEntrySyncRecord{
		ID:               op.EntityID,
		DiaryDate:        strings.TrimSpace(payload.DiaryDate),
		MealSlotID:       payload.MealSlotID,
		FoodID:           resolvedFoodID,
		RecipeID:         resolvedRecipeID,
		ItemNameSnapshot: snapshotName,
		QuantityG:        roundTo(payload.QuantityG, 3),
		ServingsCount:    servingsVal,
		Kcal:             roundTo(payload.Kcal, 2),
		ProteinG:         roundTo(payload.ProteinG, 3),
		CarbsG:           roundTo(payload.CarbsG, 3),
		FatsG:            roundTo(payload.FatsG, 3),
	}, createdTS, incomingTS)
	if saveErr != nil {
		if database.IsForeignKeyViolation(saveErr) {
			return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
		}
		return sync.PushResultItem{}, saveErr
	}
	return sync.NewAppliedResult(op, saved.Version, saved.UpdatedAtMs, toMap(saved)), nil
}

func (h *diaryEntrySyncHandler) PullChanges(ctx context.Context, userID uuid.UUID, cursorTS time.Time, cursorID uuid.UUID, limit int) ([]sync.ChangeRecord, error) {
	rows, err := h.repo.PullDiaryEntryChanges(ctx, userID, cursorTS, cursorID, clampLimit(limit))
	if err != nil {
		return nil, err
	}
	out := make([]sync.ChangeRecord, 0, len(rows))
	for _, row := range rows {
		out = append(out, sync.NewChangeRecord(sync.EntityDiaryEntry, row.ID, row.Version, row.UpdatedAtMs, row.DeletedAtMs, toMap(row)))
	}
	return out, nil
}

// -----------------------------------------------------------------------------
// 4. water_log
// -----------------------------------------------------------------------------

type waterLogSyncHandler struct{ repo SyncRepoPort }

func (h *waterLogSyncHandler) EntityType() string { return sync.EntityWaterLog }

func (h *waterLogSyncHandler) ApplyOperation(ctx context.Context, userID uuid.UUID, op sync.PushOperation) (sync.PushResultItem, error) {
	existing, ownerID, found, err := h.repo.GetWaterLogSyncByID(ctx, op.EntityID)
	if err != nil {
		return sync.PushResultItem{}, err
	}
	if found {
		if ownerID != userID {
			return sync.NewRejectedResult(op, "FORBIDDEN"), nil
		}
		if sync.IsStale(timeutil.FromUnixMilli(existing.UpdatedAtMs), existing.Version, op.ClientUpdatedAtMs, op.BaseVersion) {
			return sync.NewStaleResult(op, existing.Version, existing.UpdatedAtMs, toMap(existing)), nil
		}
	}

	incomingTS := timeutil.FromUnixMilli(op.ClientUpdatedAtMs)
	if op.OpType == sync.OpDelete {
		if !found {
			return sync.NewAppliedResult(op, 1, op.ClientUpdatedAtMs, nil), nil
		}
		deleted, ok, delErr := h.repo.SoftDeleteWaterLogSync(ctx, op.EntityID, userID, incomingTS)
		if delErr != nil {
			return sync.PushResultItem{}, delErr
		}
		if !ok {
			return sync.NewRejectedResult(op, "FORBIDDEN"), nil
		}
		return sync.NewAppliedResult(op, deleted.Version, deleted.UpdatedAtMs, nil), nil
	}

	var payload struct {
		DiaryDate   string `json:"diary_date"`
		AmountMl    int32  `json:"amount_ml"`
		StepUsedMl  int32  `json:"step_used_ml"`
		CreatedAtMs *int64 `json:"created_at_ms"`
	}
	if len(op.Payload) == 0 || json.Unmarshal(op.Payload, &payload) != nil {
		return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
	}
	date, normalizedDate, dateErr := parseISODate(payload.DiaryDate, "diary_date")
	if dateErr != nil {
		return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
	}
	if valErr := validateWaterLogRange(payload.AmountMl, payload.StepUsedMl); valErr != nil {
		if res, ok := mapDomainSyncError(op, valErr); ok {
			return res, nil
		}
		return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
	}

	if fullRepo, ok := h.repo.(RepositoryPort); ok {
		curTotal, sumErr := fullRepo.GetRawDailyWaterTotalMl(ctx, userID, date)
		if sumErr != nil {
			return sync.PushResultItem{}, sumErr
		}
		delta := int64(payload.AmountMl)
		if found && existing.DeletedAtMs == nil && existing.DiaryDate == normalizedDate {
			delta -= int64(existing.AmountMl)
		}
		if curTotal+delta < 0 {
			return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
		}
	}

	createdTS := incomingTS
	if payload.CreatedAtMs != nil && *payload.CreatedAtMs > 0 {
		createdTS = timeutil.FromUnixMilli(*payload.CreatedAtMs)
	}

	saved, saveErr := h.repo.UpsertWaterLogSync(ctx, userID, WaterLogSyncRecord{
		ID:         op.EntityID,
		DiaryDate:  normalizedDate,
		AmountMl:   payload.AmountMl,
		StepUsedMl: payload.StepUsedMl,
	}, createdTS, incomingTS)
	if saveErr != nil {
		return sync.PushResultItem{}, saveErr
	}
	return sync.NewAppliedResult(op, saved.Version, saved.UpdatedAtMs, toMap(saved)), nil
}

func (h *waterLogSyncHandler) PullChanges(ctx context.Context, userID uuid.UUID, cursorTS time.Time, cursorID uuid.UUID, limit int) ([]sync.ChangeRecord, error) {
	rows, err := h.repo.PullWaterLogChanges(ctx, userID, cursorTS, cursorID, clampLimit(limit))
	if err != nil {
		return nil, err
	}
	out := make([]sync.ChangeRecord, 0, len(rows))
	for _, row := range rows {
		out = append(out, sync.NewChangeRecord(sync.EntityWaterLog, row.ID, row.Version, row.UpdatedAtMs, row.DeletedAtMs, toMap(row)))
	}
	return out, nil
}
