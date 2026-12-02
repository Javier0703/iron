package nutrition

import (
	"context"
	"errors"
	"fmt"
	"time"

	"github.com/google/uuid"
)

var (
	// ErrValidation indicates domain input validation failed.
	ErrValidation = errors.New("nutrition validation error")
	// ErrNotFound indicates the requested nutrition resource does not exist or is soft-deleted.
	ErrNotFound = errors.New("nutrition resource not found")
	// ErrFoodNotFound indicates the requested food or barcode was not found.
	ErrFoodNotFound = errors.New("food not found")
	// ErrForbidden indicates an ownership or authorization violation.
	ErrForbidden = errors.New("forbidden nutrition resource access")
	// ErrBarcodeConflict indicates a catalog barcode collision when contributing a community food.
	ErrBarcodeConflict = errors.New("food barcode already exists in catalog")
	// ErrUpstreamUnavailable indicates an external food provider failed or timed out.
	ErrUpstreamUnavailable = errors.New("external food catalog unavailable")
)

// ValidationError wraps a nutrition validation failure with optional field details.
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

// DailyHydrationReader exposes daily SI hydration totals (ml) to summary projections.
type DailyHydrationReader interface {
	GetDailyWaterTotalMl(ctx context.Context, userID uuid.UUID, date time.Time) (int64, error)
}

// ExternalFood holds normalized SI nutritional data from an external catalog (e.g. OpenFoodFacts).
type ExternalFood struct {
	Name            string
	Brand           *string
	Barcode         string
	Source          string
	BaseAmountG     float64
	DefaultServingG float64
	ServingLabel    string
	Kcal            float64
	ProteinG        float64
	CarbsG          float64
	FatsG           float64
	Micronutrients  *Micronutrients
}

// ExternalFoodProvider looks up normalized food metadata by barcode from an external source.
type ExternalFoodProvider interface {
	LookupByBarcode(ctx context.Context, barcode string) (ExternalFood, bool, error)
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

// FoodCatalogFilter filters paginated public food catalog requests.
type FoodCatalogFilter struct {
	Query    string
	Source   string
	CursorTS time.Time
	CursorID uuid.UUID
	Limit    int
}

// FoodCatalogSummary provides aggregate metadata for ETag calculation.
type FoodCatalogSummary struct {
	TotalCount   int64
	MaxUpdatedAt time.Time
}

// FoodCatalogResponse matches #/components/schemas/FoodCatalogResponse.
type FoodCatalogResponse struct {
	Items        []FoodSyncRecord `json:"items"`
	NextCursorTS *string          `json:"next_cursor_ts"`
	NextCursorID *uuid.UUID       `json:"next_cursor_id"`
	HasMore      bool             `json:"has_more"`
	TotalCount   int64            `json:"total_count"`
	ETag         string           `json:"etag"`
}

// CreateFoodInput models Layer-3 custom or community food creation.
type CreateFoodInput struct {
	ID                    *uuid.UUID
	Name                  string
	Brand                 *string
	Barcode               *string
	BaseAmountG           float64
	DefaultServingG       *float64
	ServingLabel          string
	Kcal                  *float64
	ProteinG              float64
	CarbsG                float64
	FatsG                 float64
	ContributeToCommunity bool
	Micronutrients        *Micronutrients
}

// MicronutrientsPatch supports tri-state updates (omitted vs null vs numeric value) for each micronutrient.
type MicronutrientsPatch struct {
	SugarsG               *float64
	ClearSugars           bool
	FiberG                *float64
	ClearFiber            bool
	SaturatedFatG         *float64
	ClearSaturatedFat     bool
	MonounsaturatedFatG   *float64
	ClearMonounsaturated  bool
	PolyunsaturatedFatG   *float64
	ClearPolyunsaturated  bool
	TransFatG             *float64
	ClearTransFat         bool
	SaltG                 *float64
	ClearSalt             bool
	SodiumMg              *float64
	ClearSodium           bool
	CholesterolMg         *float64
	ClearCholesterol      bool
}

// UpdateFoodInput models partial food updates with explicit null-clearing support.
type UpdateFoodInput struct {
	Name                *string
	Brand               *string
	ClearBrand          bool
	Barcode             *string
	ClearBarcode        bool
	BaseAmountG         *float64
	DefaultServingG     *float64
	ServingLabel        *string
	Kcal                *float64
	ProteinG            *float64
	CarbsG              *float64
	FatsG               *float64
	ClearMicronutrients bool
	Micronutrients      *MicronutrientsPatch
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

// RecipeIngredientView matches #/components/schemas/RecipeIngredient.
type RecipeIngredientView struct {
	ID       uuid.UUID `json:"id"`
	FoodID   uuid.UUID `json:"food_id"`
	FoodName string    `json:"food_name"`
	AmountG  float64   `json:"amount_g"`
	Position int       `json:"position"`
}

// RecipeView matches #/components/schemas/Recipe with computed per-serving macros and micronutrients.
type RecipeView struct {
	ID             uuid.UUID              `json:"id"`
	Name           string                 `json:"name"`
	ServingsYield  float64                `json:"servings_yield"`
	TotalWeightG   float64                `json:"total_weight_g"`
	KcalPerServing float64                `json:"kcal_per_serving"`
	ProteinG       float64                `json:"protein_g"`
	CarbsG         float64                `json:"carbs_g"`
	FatsG          float64                `json:"fats_g"`
	Micronutrients *Micronutrients        `json:"micronutrients,omitempty"`
	Ingredients    []RecipeIngredientView `json:"ingredients"`
	Version        int32                  `json:"version"`
	CreatedAtMs    int64                  `json:"created_at_ms"`
	UpdatedAtMs    int64                  `json:"updated_at_ms"`
	DeletedAtMs    *int64                 `json:"deleted_at_ms"`
}

// RecipeIngredientRow carries joined recipe ingredient + referenced food nutritional fields.
type RecipeIngredientRow struct {
	ID             uuid.UUID
	RecipeID       uuid.UUID
	FoodID         uuid.UUID
	FoodName       string
	AmountG        float64
	Position       int
	BaseAmountG    float64
	Kcal           float64
	ProteinG       float64
	CarbsG         float64
	FatsG          float64
	Micronutrients *Micronutrients
}

// UpsertRecipeIngredientInput models an ingredient item on recipe create/update.
type UpsertRecipeIngredientInput struct {
	ID       *uuid.UUID
	FoodID   uuid.UUID
	AmountG  float64
	Position int
}

// UpsertRecipeInput models composite recipe creation and replacement.
type UpsertRecipeInput struct {
	ID            *uuid.UUID
	Name          string
	ServingsYield float64
	Ingredients   []UpsertRecipeIngredientInput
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

// CreateDiaryEntryInput models logging a food or recipe into a meal slot.
type CreateDiaryEntryInput struct {
	ID            *uuid.UUID
	DiaryDate     string
	MealSlotID    uuid.UUID
	FoodID        *uuid.UUID
	RecipeID      *uuid.UUID
	QuantityG     float64
	ServingsCount *float64
}

// UpdateDiaryEntryInput models partial updates to an existing diary entry.
type UpdateDiaryEntryInput struct {
	DiaryDate          *string
	MealSlotID         *uuid.UUID
	FoodID             *uuid.UUID
	ClearFoodID        bool
	RecipeID           *uuid.UUID
	ClearRecipeID      bool
	QuantityG          *float64
	ServingsCount      *float64
	ClearServingsCount bool
}

// DailyDiaryResponse matches #/components/schemas/DailyDiaryResponse.
type DailyDiaryResponse struct {
	DiaryDate           string                 `json:"diary_date"`
	TotalKcal           float64                `json:"total_kcal"`
	TotalProteinG       float64                `json:"total_protein_g"`
	TotalCarbsG         float64                `json:"total_carbs_g"`
	TotalFatsG          float64                `json:"total_fats_g"`
	TotalWaterMl        int64                  `json:"total_water_ml"`
	TotalMicronutrients *Micronutrients        `json:"total_micronutrients"`
	Entries             []DiaryEntrySyncRecord `json:"entries"`
	WaterLogs           []WaterLogSyncRecord   `json:"water_logs"`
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

// CreateWaterLogInput models creating a hydration log delta.
type CreateWaterLogInput struct {
	ID         *uuid.UUID
	DiaryDate  string
	AmountMl   int32
	StepUsedMl int32
}

// UpdateWaterLogInput models updating an existing hydration log entry.
type UpdateWaterLogInput struct {
	DiaryDate  *string
	AmountMl   *int32
	StepUsedMl *int32
}

// WaterLogListResponse models GET /nutrition/water/logs.
type WaterLogListResponse struct {
	DiaryDate    string               `json:"diary_date"`
	TotalWaterMl int64                `json:"total_water_ml"`
	Items        []WaterLogSyncRecord `json:"items"`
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

// RepositoryPort extends SyncRepoPort and DailyHydrationReader with full nutrition service operations.
type RepositoryPort interface {
	SyncRepoPort
	DailyHydrationReader

	RunInTx(ctx context.Context, fn func(ctx context.Context) error) error
	ExecuteSeedSQL(ctx context.Context, sqlText string) error

	GetFoodCatalogSummary(ctx context.Context, filter FoodCatalogFilter) (FoodCatalogSummary, error)
	ListFoodCatalog(ctx context.Context, filter FoodCatalogFilter, limit int32) ([]FoodSyncRecord, error)
	SearchFoodsForUser(ctx context.Context, userID uuid.UUID, q, scope string, limit int32) ([]FoodSyncRecord, error)
	ListUserFoods(ctx context.Context, userID uuid.UUID, q string, limit int32) ([]FoodSyncRecord, error)
	GetFoodByIDForUser(ctx context.Context, id, userID uuid.UUID) (FoodSyncRecord, bool, error)
	GetFoodByBarcodeForUser(ctx context.Context, userID uuid.UUID, barcode string) (FoodSyncRecord, bool, error)
	UpsertPublicCatalogFoodByBarcode(ctx context.Context, rec FoodSyncRecord, now time.Time) (FoodSyncRecord, error)
	InsertCommunityFood(ctx context.Context, rec FoodSyncRecord, now time.Time) (FoodSyncRecord, error)

	ListActiveRecipesByUser(ctx context.Context, userID uuid.UUID, q string) ([]RecipeSyncRecord, error)
	GetActiveRecipeByIDForUser(ctx context.Context, id, userID uuid.UUID) (RecipeSyncRecord, bool, error)
	ListActiveRecipeIngredientsWithFood(ctx context.Context, recipeID uuid.UUID) ([]RecipeIngredientRow, error)

	ListDiaryEntriesByDate(ctx context.Context, userID uuid.UUID, date time.Time) ([]DiaryEntrySyncRecord, error)
	GetActiveDiaryEntryByIDForUser(ctx context.Context, id, userID uuid.UUID) (DiaryEntrySyncRecord, bool, error)

	ListWaterLogsByDate(ctx context.Context, userID uuid.UUID, date time.Time) ([]WaterLogSyncRecord, error)
	GetActiveWaterLogByIDForUser(ctx context.Context, id, userID uuid.UUID) (WaterLogSyncRecord, bool, error)
	GetRawDailyWaterTotalMl(ctx context.Context, userID uuid.UUID, date time.Time) (int64, error)
}
