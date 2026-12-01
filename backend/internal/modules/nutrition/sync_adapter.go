package nutrition

import (
	"context"
	"encoding/json"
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
		Brand           *string         `json:"brand"`
		Barcode         *string         `json:"barcode"`
		BaseAmountG     float64         `json:"base_amount_g"`
		DefaultServingG *float64        `json:"default_serving_g"`
		ServingLabel    string          `json:"serving_label"`
		Kcal            float64         `json:"kcal"`
		ProteinG        float64         `json:"protein_g"`
		CarbsG          float64         `json:"carbs_g"`
		FatsG           float64         `json:"fats_g"`
		Micronutrients  *Micronutrients `json:"micronutrients"`
		CreatedAtMs     *int64          `json:"created_at_ms"`
	}
	if len(op.Payload) == 0 || json.Unmarshal(op.Payload, &payload) != nil {
		return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
	}
	name := strings.TrimSpace(payload.Name)
	if utf8.RuneCountInString(name) < 1 || utf8.RuneCountInString(name) > 140 {
		return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
	}
	if payload.BaseAmountG <= 0 || payload.Kcal < 0 || payload.ProteinG < 0 || payload.CarbsG < 0 || payload.FatsG < 0 {
		return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
	}
	defServing := payload.BaseAmountG
	if payload.DefaultServingG != nil {
		if *payload.DefaultServingG <= 0 {
			return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
		}
		defServing = *payload.DefaultServingG
	}
	label := payload.ServingLabel
	if label == "" {
		label = "g"
	}
	switch label {
	case "g", "ml", "unit", "serving", "tbsp", "tsp":
	default:
		return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
	}

	createdTS := incomingTS
	if payload.CreatedAtMs != nil && *payload.CreatedAtMs > 0 {
		createdTS = timeutil.FromUnixMilli(*payload.CreatedAtMs)
	}

	saved, saveErr := h.repo.UpsertFoodSync(ctx, userID, FoodSyncRecord{
		ID:              op.EntityID,
		Name:            name,
		Brand:           payload.Brand,
		Barcode:         payload.Barcode,
		BaseAmountG:     payload.BaseAmountG,
		DefaultServingG: defServing,
		ServingLabel:    label,
		Kcal:            payload.Kcal,
		ProteinG:        payload.ProteinG,
		CarbsG:          payload.CarbsG,
		FatsG:           payload.FatsG,
		Micronutrients:  payload.Micronutrients,
	}, createdTS, incomingTS)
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
	if utf8.RuneCountInString(name) < 1 || utf8.RuneCountInString(name) > 140 || payload.ServingsYield <= 0 || len(payload.Ingredients) == 0 {
		return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
	}
	for _, ing := range payload.Ingredients {
		if ing.ID == uuid.Nil || ing.FoodID == uuid.Nil || ing.AmountG <= 0 || ing.Position < 0 {
			return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
		}
	}

	createdTS := incomingTS
	if payload.CreatedAtMs != nil && *payload.CreatedAtMs > 0 {
		createdTS = timeutil.FromUnixMilli(*payload.CreatedAtMs)
	}

	saved, saveErr := h.repo.UpsertRecipeSync(ctx, userID, RecipeSyncRecord{
		ID:            op.EntityID,
		Name:          name,
		ServingsYield: payload.ServingsYield,
		Ingredients:   payload.Ingredients,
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
		DiaryDate        string     `json:"diary_date"`
		MealSlotID       uuid.UUID  `json:"meal_slot_id"`
		FoodID           *uuid.UUID `json:"food_id"`
		RecipeID         *uuid.UUID `json:"recipe_id"`
		ItemNameSnapshot string     `json:"item_name_snapshot"`
		QuantityG        float64    `json:"quantity_g"`
		ServingsCount    *float64   `json:"servings_count"`
		Kcal             float64    `json:"kcal"`
		ProteinG         float64    `json:"protein_g"`
		CarbsG           float64    `json:"carbs_g"`
		FatsG            float64    `json:"fats_g"`
		CreatedAtMs      *int64     `json:"created_at_ms"`
	}
	if len(op.Payload) == 0 || json.Unmarshal(op.Payload, &payload) != nil {
		return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
	}
	if _, dateErr := time.Parse("2006-01-02", payload.DiaryDate); dateErr != nil {
		return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
	}
	hasFood := payload.FoodID != nil && *payload.FoodID != uuid.Nil
	hasRecipe := payload.RecipeID != nil && *payload.RecipeID != uuid.Nil
	if hasFood == hasRecipe {
		return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
	}
	if payload.MealSlotID == uuid.Nil || payload.QuantityG <= 0 || payload.Kcal < 0 || payload.ProteinG < 0 || payload.CarbsG < 0 || payload.FatsG < 0 {
		return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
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

	createdTS := incomingTS
	if payload.CreatedAtMs != nil && *payload.CreatedAtMs > 0 {
		createdTS = timeutil.FromUnixMilli(*payload.CreatedAtMs)
	}

	saved, saveErr := h.repo.UpsertDiaryEntrySync(ctx, userID, DiaryEntrySyncRecord{
		ID:               op.EntityID,
		DiaryDate:        payload.DiaryDate,
		MealSlotID:       payload.MealSlotID,
		FoodID:           payload.FoodID,
		RecipeID:         payload.RecipeID,
		ItemNameSnapshot: strings.TrimSpace(payload.ItemNameSnapshot),
		QuantityG:        payload.QuantityG,
		ServingsCount:    payload.ServingsCount,
		Kcal:             payload.Kcal,
		ProteinG:         payload.ProteinG,
		CarbsG:           payload.CarbsG,
		FatsG:            payload.FatsG,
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
	if _, dateErr := time.Parse("2006-01-02", payload.DiaryDate); dateErr != nil {
		return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
	}
	if payload.AmountMl == 0 || payload.AmountMl < -2000 || payload.AmountMl > 5000 {
		return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
	}
	if payload.StepUsedMl < 10 || payload.StepUsedMl > 2000 {
		return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
	}

	createdTS := incomingTS
	if payload.CreatedAtMs != nil && *payload.CreatedAtMs > 0 {
		createdTS = timeutil.FromUnixMilli(*payload.CreatedAtMs)
	}

	saved, saveErr := h.repo.UpsertWaterLogSync(ctx, userID, WaterLogSyncRecord{
		ID:         op.EntityID,
		DiaryDate:  payload.DiaryDate,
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
