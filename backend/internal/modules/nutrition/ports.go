package nutrition

import (
	"context"
	"time"

	"github.com/google/uuid"
)

// DailyHydrationReader exposes daily SI hydration totals (ml) to summary projections.
type DailyHydrationReader interface {
	GetDailyWaterTotalMl(ctx context.Context, userID uuid.UUID, date time.Time) (int64, error)
}

// Micronutrients models the 9 optional micronutrients per base_amount_g (SI units).
type Micronutrients struct {
	SugarsG             *float64 `json:"sugars_g"`
	FiberG              *float64 `json:"fiber_g"`
	SaturatedFatG       *float64 `json:"saturated_fat_g"`
	MonounsaturatedFatG *float64 `json:"monounsaturated_fat_g"`
	PolyunsaturatedFatG *float64 `json:"polyunsaturated_fat_g"`
	TransFatG           *float64 `json:"trans_fat_g"`
	SaltG               *float64 `json:"salt_g"`
	SodiumMg            *float64 `json:"sodium_mg"`
	CholesterolMg       *float64 `json:"cholesterol_mg"`
}

// FoodSyncRecord represents a synced food_item payload.
type FoodSyncRecord struct {
	ID              uuid.UUID       `json:"id"`
	OwnerUserID     *uuid.UUID      `json:"owner_user_id"`
	Name            string          `json:"name"`
	Brand           *string         `json:"brand"`
	Barcode         *string         `json:"barcode"`
	Source          string          `json:"source"`
	BaseAmountG     float64         `json:"base_amount_g"`
	DefaultServingG float64         `json:"default_serving_g"`
	ServingLabel    string          `json:"serving_label"`
	Kcal            float64         `json:"kcal"`
	ProteinG        float64         `json:"protein_g"`
	CarbsG          float64         `json:"carbs_g"`
	FatsG           float64         `json:"fats_g"`
	Micronutrients  *Micronutrients `json:"micronutrients,omitempty"`
	Version         int32           `json:"version"`
	CreatedAtMs     int64           `json:"created_at_ms"`
	UpdatedAtMs     int64           `json:"updated_at_ms"`
	DeletedAtMs     *int64          `json:"deleted_at_ms"`
}

// RecipeIngredientSyncRecord models an ingredient inside a composite recipe sync payload.
type RecipeIngredientSyncRecord struct {
	ID       uuid.UUID `json:"id"`
	FoodID   uuid.UUID `json:"food_id"`
	AmountG  float64   `json:"amount_g"`
	Position int       `json:"position"`
}

// RecipeSyncRecord represents a synced recipe aggregate payload.
type RecipeSyncRecord struct {
	ID            uuid.UUID                    `json:"id"`
	Name          string                       `json:"name"`
	ServingsYield float64                      `json:"servings_yield"`
	Ingredients   []RecipeIngredientSyncRecord `json:"ingredients"`
	Version       int32                        `json:"version"`
	CreatedAtMs   int64                        `json:"created_at_ms"`
	UpdatedAtMs   int64                        `json:"updated_at_ms"`
	DeletedAtMs   *int64                       `json:"deleted_at_ms"`
}

// DiaryEntrySyncRecord represents a synced diary_entry payload.
type DiaryEntrySyncRecord struct {
	ID               uuid.UUID  `json:"id"`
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
	Version          int32      `json:"version"`
	CreatedAtMs      int64      `json:"created_at_ms"`
	UpdatedAtMs      int64      `json:"updated_at_ms"`
	DeletedAtMs      *int64     `json:"deleted_at_ms"`
}

// WaterLogSyncRecord represents a synced water_log payload.
type WaterLogSyncRecord struct {
	ID          uuid.UUID `json:"id"`
	DiaryDate   string    `json:"diary_date"`
	AmountMl    int32     `json:"amount_ml"`
	StepUsedMl  int32     `json:"step_used_ml"`
	Version     int32     `json:"version"`
	CreatedAtMs int64     `json:"created_at_ms"`
	UpdatedAtMs int64     `json:"updated_at_ms"`
	DeletedAtMs *int64    `json:"deleted_at_ms"`
}

// SyncRepoPort abstracts nutrition repository methods used by the nutrition sync handlers.
type SyncRepoPort interface {
	GetFoodSyncByID(ctx context.Context, id uuid.UUID) (FoodSyncRecord, bool, error)
	UpsertFoodSync(ctx context.Context, userID uuid.UUID, rec FoodSyncRecord, createdAt, updatedAt time.Time) (FoodSyncRecord, error)
	SoftDeleteFoodSync(ctx context.Context, id, userID uuid.UUID, ts time.Time) (FoodSyncRecord, bool, error)
	PullUserFoodChanges(ctx context.Context, userID uuid.UUID, cursorTS time.Time, cursorID uuid.UUID, limit int32) ([]FoodSyncRecord, error)

	GetRecipeSyncByID(ctx context.Context, id uuid.UUID) (RecipeSyncRecord, uuid.UUID, bool, error)
	UpsertRecipeSync(ctx context.Context, userID uuid.UUID, rec RecipeSyncRecord, createdAt, updatedAt time.Time) (RecipeSyncRecord, error)
	SoftDeleteRecipeSync(ctx context.Context, id, userID uuid.UUID, ts time.Time) (RecipeSyncRecord, bool, error)
	PullRecipeChanges(ctx context.Context, userID uuid.UUID, cursorTS time.Time, cursorID uuid.UUID, limit int32) ([]RecipeSyncRecord, error)

	GetDiaryEntrySyncByID(ctx context.Context, id uuid.UUID) (DiaryEntrySyncRecord, uuid.UUID, bool, error)
	UpsertDiaryEntrySync(ctx context.Context, userID uuid.UUID, rec DiaryEntrySyncRecord, createdAt, updatedAt time.Time) (DiaryEntrySyncRecord, error)
	SoftDeleteDiaryEntrySync(ctx context.Context, id, userID uuid.UUID, ts time.Time) (DiaryEntrySyncRecord, bool, error)
	PullDiaryEntryChanges(ctx context.Context, userID uuid.UUID, cursorTS time.Time, cursorID uuid.UUID, limit int32) ([]DiaryEntrySyncRecord, error)

	GetWaterLogSyncByID(ctx context.Context, id uuid.UUID) (WaterLogSyncRecord, uuid.UUID, bool, error)
	UpsertWaterLogSync(ctx context.Context, userID uuid.UUID, rec WaterLogSyncRecord, createdAt, updatedAt time.Time) (WaterLogSyncRecord, error)
	SoftDeleteWaterLogSync(ctx context.Context, id, userID uuid.UUID, ts time.Time) (WaterLogSyncRecord, bool, error)
	PullWaterLogChanges(ctx context.Context, userID uuid.UUID, cursorTS time.Time, cursorID uuid.UUID, limit int32) ([]WaterLogSyncRecord, error)
}
