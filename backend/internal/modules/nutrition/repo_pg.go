package nutrition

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

	"github.com/Javier0703/iron/backend/internal/modules/nutrition/internal/db"
	"github.com/Javier0703/iron/backend/internal/modules/nutrition/internal/repo"
	"github.com/Javier0703/iron/backend/internal/platform/database"
	"github.com/Javier0703/iron/backend/internal/platform/timeutil"
)

// PostgresRepository implements DailyHydrationReader and SyncRepoPort using PostgreSQL and sqlc.
type PostgresRepository struct {
	store *repo.Store
}

// NewPostgresRepository constructs a nutrition PostgresRepository backed by pgx/v5 and sqlc.
func NewPostgresRepository(pool *pgxpool.Pool) *PostgresRepository {
	return &PostgresRepository{store: repo.NewStore(pool)}
}

// GetDailyWaterTotalMl returns total hydration in milliliters for a user and UTC date.
func (r *PostgresRepository) GetDailyWaterTotalMl(ctx context.Context, userID uuid.UUID, date time.Time) (int64, error) {
	total, err := r.store.Queries(ctx).SumDailyWaterMl(ctx, db.SumDailyWaterMlParams{
		UserID:    userID,
		DiaryDate: pgtype.Date{Time: date.UTC(), Valid: true},
	})
	if err != nil {
		return 0, fmt.Errorf("nutrition.GetDailyWaterTotalMl: %w", err)
	}
	return total, nil
}

// GetFoodSyncByID looks up a food row by primary key.
func (r *PostgresRepository) GetFoodSyncByID(ctx context.Context, id uuid.UUID) (FoodSyncRecord, bool, error) {
	row, err := r.store.Queries(ctx).GetFoodByID(ctx, id)
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return FoodSyncRecord{}, false, nil
		}
		return FoodSyncRecord{}, false, fmt.Errorf("nutrition.GetFoodSyncByID: %w", err)
	}
	return mapFoodRow(row), true, nil
}

// UpsertFoodSync inserts or updates a user-owned food item.
func (r *PostgresRepository) UpsertFoodSync(ctx context.Context, userID uuid.UUID, rec FoodSyncRecord, createdAt, updatedAt time.Time) (FoodSyncRecord, error) {
	baseAmt, err := database.Float64ToNumeric(rec.BaseAmountG, 3)
	if err != nil {
		return FoodSyncRecord{}, err
	}
	defServ, err := database.Float64ToNumeric(rec.DefaultServingG, 3)
	if err != nil {
		return FoodSyncRecord{}, err
	}
	kcal, err := database.Float64ToNumeric(rec.Kcal, 2)
	if err != nil {
		return FoodSyncRecord{}, err
	}
	pro, err := database.Float64ToNumeric(rec.ProteinG, 3)
	if err != nil {
		return FoodSyncRecord{}, err
	}
	carbs, err := database.Float64ToNumeric(rec.CarbsG, 3)
	if err != nil {
		return FoodSyncRecord{}, err
	}
	fats, err := database.Float64ToNumeric(rec.FatsG, 3)
	if err != nil {
		return FoodSyncRecord{}, err
	}

	var m Micronutrients
	if rec.Micronutrients != nil {
		m = *rec.Micronutrients
	}
	sugars, err := database.Float64PtrToNumeric(m.SugarsG, 3)
	if err != nil {
		return FoodSyncRecord{}, err
	}
	fiber, err := database.Float64PtrToNumeric(m.FiberG, 3)
	if err != nil {
		return FoodSyncRecord{}, err
	}
	satFat, err := database.Float64PtrToNumeric(m.SaturatedFatG, 3)
	if err != nil {
		return FoodSyncRecord{}, err
	}
	monoFat, err := database.Float64PtrToNumeric(m.MonounsaturatedFatG, 3)
	if err != nil {
		return FoodSyncRecord{}, err
	}
	polyFat, err := database.Float64PtrToNumeric(m.PolyunsaturatedFatG, 3)
	if err != nil {
		return FoodSyncRecord{}, err
	}
	transFat, err := database.Float64PtrToNumeric(m.TransFatG, 3)
	if err != nil {
		return FoodSyncRecord{}, err
	}
	salt, err := database.Float64PtrToNumeric(m.SaltG, 3)
	if err != nil {
		return FoodSyncRecord{}, err
	}
	sodium, err := database.Float64PtrToNumeric(m.SodiumMg, 3)
	if err != nil {
		return FoodSyncRecord{}, err
	}
	chol, err := database.Float64PtrToNumeric(m.CholesterolMg, 3)
	if err != nil {
		return FoodSyncRecord{}, err
	}

	row, err := r.store.Queries(ctx).UpsertFoodSync(ctx, db.UpsertFoodSyncParams{
		ID:                  rec.ID,
		OwnerUserID:         database.UUIDFromPtr(&userID),
		Name:                rec.Name,
		Brand:               database.TextFromPtr(rec.Brand),
		Barcode:             database.TextFromPtr(rec.Barcode),
		Source:              "user",
		BaseAmountG:         baseAmt,
		DefaultServingG:     defServ,
		ServingLabel:        rec.ServingLabel,
		Kcal:                kcal,
		ProteinG:            pro,
		CarbsG:              carbs,
		FatsG:               fats,
		SugarsG:             sugars,
		FiberG:              fiber,
		SaturatedFatG:       satFat,
		MonounsaturatedFatG: monoFat,
		PolyunsaturatedFatG: polyFat,
		TransFatG:           transFat,
		SaltG:               salt,
		SodiumMg:            sodium,
		CholesterolMg:       chol,
		CreatedAt:           database.TimestamptzFromTime(createdAt),
		UpdatedAt:           database.TimestamptzFromTime(updatedAt),
	})
	if err != nil {
		return FoodSyncRecord{}, fmt.Errorf("nutrition.UpsertFoodSync: %w", err)
	}
	return mapFoodRow(row), nil
}

// SoftDeleteFoodSync soft-deletes a user-owned food item.
func (r *PostgresRepository) SoftDeleteFoodSync(ctx context.Context, id, userID uuid.UUID, ts time.Time) (FoodSyncRecord, bool, error) {
	row, err := r.store.Queries(ctx).SoftDeleteFoodSync(ctx, db.SoftDeleteFoodSyncParams{
		ID:          id,
		OwnerUserID: database.UUIDFromPtr(&userID),
		DeletedAt:   database.TimestamptzFromTime(ts),
		UpdatedAt:   database.TimestamptzFromTime(ts),
	})
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return FoodSyncRecord{}, false, nil
		}
		return FoodSyncRecord{}, false, fmt.Errorf("nutrition.SoftDeleteFoodSync: %w", err)
	}
	return mapFoodRow(row), true, nil
}

// PullUserFoodChanges lists user-owned food deltas after cursor.
func (r *PostgresRepository) PullUserFoodChanges(ctx context.Context, userID uuid.UUID, cursorTS time.Time, cursorID uuid.UUID, limit int32) ([]FoodSyncRecord, error) {
	rows, err := r.store.Queries(ctx).PullUserFoodChanges(ctx, db.PullUserFoodChangesParams{
		UserID:   database.UUIDFromPtr(&userID),
		CursorTs: database.TimestamptzFromTime(cursorTS),
		CursorID: cursorID,
		Lim:      limit,
	})
	if err != nil {
		return nil, fmt.Errorf("nutrition.PullUserFoodChanges: %w", err)
	}
	out := make([]FoodSyncRecord, 0, len(rows))
	for _, row := range rows {
		out = append(out, mapFoodRow(row))
	}
	return out, nil
}

// GetRecipeSyncByID looks up a recipe and its active ingredients.
func (r *PostgresRepository) GetRecipeSyncByID(ctx context.Context, id uuid.UUID) (RecipeSyncRecord, uuid.UUID, bool, error) {
	row, err := r.store.Queries(ctx).GetRecipeByID(ctx, id)
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return RecipeSyncRecord{}, uuid.Nil, false, nil
		}
		return RecipeSyncRecord{}, uuid.Nil, false, fmt.Errorf("nutrition.GetRecipeSyncByID: %w", err)
	}
	ings, err := r.listRecipeIngredients(ctx, row.ID)
	if err != nil {
		return RecipeSyncRecord{}, uuid.Nil, false, err
	}
	return mapRecipeRow(row, ings), row.UserID, true, nil
}

// UpsertRecipeSync atomically upserts a recipe and replaces its active ingredients.
func (r *PostgresRepository) UpsertRecipeSync(ctx context.Context, userID uuid.UUID, rec RecipeSyncRecord, createdAt, updatedAt time.Time) (RecipeSyncRecord, error) {
	yieldNum, err := database.Float64ToNumeric(rec.ServingsYield, 2)
	if err != nil {
		return RecipeSyncRecord{}, err
	}
	row, err := r.store.Queries(ctx).UpsertRecipeSync(ctx, db.UpsertRecipeSyncParams{
		ID:            rec.ID,
		UserID:        userID,
		Name:          rec.Name,
		ServingsYield: yieldNum,
		CreatedAt:     database.TimestamptzFromTime(createdAt),
		UpdatedAt:     database.TimestamptzFromTime(updatedAt),
	})
	if err != nil {
		return RecipeSyncRecord{}, fmt.Errorf("nutrition.UpsertRecipeSync: %w", err)
	}

	if err := r.store.Queries(ctx).SoftDeleteRecipeIngredientsByRecipe(ctx, db.SoftDeleteRecipeIngredientsByRecipeParams{
		RecipeID:  row.ID,
		DeletedAt: database.TimestamptzFromTime(updatedAt),
		UpdatedAt: database.TimestamptzFromTime(updatedAt),
	}); err != nil {
		return RecipeSyncRecord{}, fmt.Errorf("nutrition.UpsertRecipeSync clear ingredients: %w", err)
	}

	for _, ing := range rec.Ingredients {
		if ing.Position < 0 || ing.Position > math.MaxInt16 {
			return RecipeSyncRecord{}, fmt.Errorf("invalid ingredient position %d", ing.Position)
		}
		amt, amtErr := database.Float64ToNumeric(ing.AmountG, 3)
		if amtErr != nil {
			return RecipeSyncRecord{}, amtErr
		}
		if err := r.store.Queries(ctx).UpsertRecipeIngredientSync(ctx, db.UpsertRecipeIngredientSyncParams{
			ID:        ing.ID,
			RecipeID:  row.ID,
			FoodID:    ing.FoodID,
			AmountG:   amt,
			Position:  int16(ing.Position), //nolint:gosec // bounded 0..MaxInt16
			CreatedAt: database.TimestamptzFromTime(createdAt),
			UpdatedAt: database.TimestamptzFromTime(updatedAt),
		}); err != nil {
			return RecipeSyncRecord{}, fmt.Errorf("nutrition.UpsertRecipeSync ingredient: %w", err)
		}
	}

	ings, err := r.listRecipeIngredients(ctx, row.ID)
	if err != nil {
		return RecipeSyncRecord{}, err
	}
	return mapRecipeRow(row, ings), nil
}

// SoftDeleteRecipeSync soft-deletes a recipe and its child ingredients.
func (r *PostgresRepository) SoftDeleteRecipeSync(ctx context.Context, id, userID uuid.UUID, ts time.Time) (RecipeSyncRecord, bool, error) {
	row, err := r.store.Queries(ctx).SoftDeleteRecipeSync(ctx, db.SoftDeleteRecipeSyncParams{
		ID:        id,
		UserID:    userID,
		DeletedAt: database.TimestamptzFromTime(ts),
		UpdatedAt: database.TimestamptzFromTime(ts),
	})
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return RecipeSyncRecord{}, false, nil
		}
		return RecipeSyncRecord{}, false, fmt.Errorf("nutrition.SoftDeleteRecipeSync: %w", err)
	}
	if childErr := r.store.Queries(ctx).SoftDeleteRecipeIngredientsByRecipe(ctx, db.SoftDeleteRecipeIngredientsByRecipeParams{
		RecipeID:  id,
		DeletedAt: database.TimestamptzFromTime(ts),
		UpdatedAt: database.TimestamptzFromTime(ts),
	}); childErr != nil {
		return RecipeSyncRecord{}, false, fmt.Errorf("nutrition.SoftDeleteRecipeSync ingredients: %w", childErr)
	}
	return mapRecipeRow(row, nil), true, nil
}

// PullRecipeChanges lists recipe deltas after cursor.
func (r *PostgresRepository) PullRecipeChanges(ctx context.Context, userID uuid.UUID, cursorTS time.Time, cursorID uuid.UUID, limit int32) ([]RecipeSyncRecord, error) {
	rows, err := r.store.Queries(ctx).PullRecipeChanges(ctx, db.PullRecipeChangesParams{
		UserID:   userID,
		CursorTs: database.TimestamptzFromTime(cursorTS),
		CursorID: cursorID,
		Lim:      limit,
	})
	if err != nil {
		return nil, fmt.Errorf("nutrition.PullRecipeChanges: %w", err)
	}
	out := make([]RecipeSyncRecord, 0, len(rows))
	for _, row := range rows {
		var ings []RecipeIngredientSyncRecord
		if !row.DeletedAt.Valid {
			var ingErr error
			ings, ingErr = r.listRecipeIngredients(ctx, row.ID)
			if ingErr != nil {
				return nil, ingErr
			}
		}
		out = append(out, mapRecipeRow(row, ings))
	}
	return out, nil
}

func (r *PostgresRepository) listRecipeIngredients(ctx context.Context, recipeID uuid.UUID) ([]RecipeIngredientSyncRecord, error) {
	rows, err := r.store.Queries(ctx).ListActiveRecipeIngredientsByRecipe(ctx, recipeID)
	if err != nil {
		return nil, fmt.Errorf("nutrition.listRecipeIngredients: %w", err)
	}
	out := make([]RecipeIngredientSyncRecord, 0, len(rows))
	for _, row := range rows {
		out = append(out, RecipeIngredientSyncRecord{
			ID:       row.ID,
			FoodID:   row.FoodID,
			AmountG:  database.NumericToFloat64(row.AmountG),
			Position: int(row.Position),
		})
	}
	return out, nil
}

// GetDiaryEntrySyncByID looks up a diary entry by ID.
func (r *PostgresRepository) GetDiaryEntrySyncByID(ctx context.Context, id uuid.UUID) (DiaryEntrySyncRecord, uuid.UUID, bool, error) {
	row, err := r.store.Queries(ctx).GetDiaryEntryByID(ctx, id)
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return DiaryEntrySyncRecord{}, uuid.Nil, false, nil
		}
		return DiaryEntrySyncRecord{}, uuid.Nil, false, fmt.Errorf("nutrition.GetDiaryEntrySyncByID: %w", err)
	}
	return mapDiaryRow(row), row.UserID, true, nil
}

// UpsertDiaryEntrySync inserts or updates a diary entry.
func (r *PostgresRepository) UpsertDiaryEntrySync(ctx context.Context, userID uuid.UUID, rec DiaryEntrySyncRecord, createdAt, updatedAt time.Time) (DiaryEntrySyncRecord, error) {
	dDate, err := database.DateFromString(rec.DiaryDate)
	if err != nil {
		return DiaryEntrySyncRecord{}, err
	}
	qty, err := database.Float64ToNumeric(rec.QuantityG, 3)
	if err != nil {
		return DiaryEntrySyncRecord{}, err
	}
	servings, err := database.Float64PtrToNumeric(rec.ServingsCount, 2)
	if err != nil {
		return DiaryEntrySyncRecord{}, err
	}
	kcal, err := database.Float64ToNumeric(rec.Kcal, 2)
	if err != nil {
		return DiaryEntrySyncRecord{}, err
	}
	pro, err := database.Float64ToNumeric(rec.ProteinG, 3)
	if err != nil {
		return DiaryEntrySyncRecord{}, err
	}
	carbs, err := database.Float64ToNumeric(rec.CarbsG, 3)
	if err != nil {
		return DiaryEntrySyncRecord{}, err
	}
	fats, err := database.Float64ToNumeric(rec.FatsG, 3)
	if err != nil {
		return DiaryEntrySyncRecord{}, err
	}

	row, err := r.store.Queries(ctx).UpsertDiaryEntrySync(ctx, db.UpsertDiaryEntrySyncParams{
		ID:               rec.ID,
		UserID:           userID,
		DiaryDate:        dDate,
		MealSlotID:       rec.MealSlotID,
		FoodID:           database.UUIDFromPtr(rec.FoodID),
		RecipeID:         database.UUIDFromPtr(rec.RecipeID),
		ItemNameSnapshot: rec.ItemNameSnapshot,
		QuantityG:        qty,
		ServingsCount:    servings,
		Kcal:             kcal,
		ProteinG:         pro,
		CarbsG:           carbs,
		FatsG:            fats,
		CreatedAt:        database.TimestamptzFromTime(createdAt),
		UpdatedAt:        database.TimestamptzFromTime(updatedAt),
	})
	if err != nil {
		return DiaryEntrySyncRecord{}, fmt.Errorf("nutrition.UpsertDiaryEntrySync: %w", err)
	}
	return mapDiaryRow(row), nil
}

// SoftDeleteDiaryEntrySync soft-deletes a diary entry.
func (r *PostgresRepository) SoftDeleteDiaryEntrySync(ctx context.Context, id, userID uuid.UUID, ts time.Time) (DiaryEntrySyncRecord, bool, error) {
	row, err := r.store.Queries(ctx).SoftDeleteDiaryEntrySync(ctx, db.SoftDeleteDiaryEntrySyncParams{
		ID:        id,
		UserID:    userID,
		DeletedAt: database.TimestamptzFromTime(ts),
		UpdatedAt: database.TimestamptzFromTime(ts),
	})
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return DiaryEntrySyncRecord{}, false, nil
		}
		return DiaryEntrySyncRecord{}, false, fmt.Errorf("nutrition.SoftDeleteDiaryEntrySync: %w", err)
	}
	return mapDiaryRow(row), true, nil
}

// PullDiaryEntryChanges lists diary entry deltas after cursor.
func (r *PostgresRepository) PullDiaryEntryChanges(ctx context.Context, userID uuid.UUID, cursorTS time.Time, cursorID uuid.UUID, limit int32) ([]DiaryEntrySyncRecord, error) {
	rows, err := r.store.Queries(ctx).PullDiaryEntryChanges(ctx, db.PullDiaryEntryChangesParams{
		UserID:   userID,
		CursorTs: database.TimestamptzFromTime(cursorTS),
		CursorID: cursorID,
		Lim:      limit,
	})
	if err != nil {
		return nil, fmt.Errorf("nutrition.PullDiaryEntryChanges: %w", err)
	}
	out := make([]DiaryEntrySyncRecord, 0, len(rows))
	for _, row := range rows {
		out = append(out, mapDiaryRow(row))
	}
	return out, nil
}

// GetWaterLogSyncByID looks up a water log by ID.
func (r *PostgresRepository) GetWaterLogSyncByID(ctx context.Context, id uuid.UUID) (WaterLogSyncRecord, uuid.UUID, bool, error) {
	row, err := r.store.Queries(ctx).GetWaterLogByID(ctx, id)
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return WaterLogSyncRecord{}, uuid.Nil, false, nil
		}
		return WaterLogSyncRecord{}, uuid.Nil, false, fmt.Errorf("nutrition.GetWaterLogSyncByID: %w", err)
	}
	return mapWaterRow(row), row.UserID, true, nil
}

// UpsertWaterLogSync inserts or updates a water log.
func (r *PostgresRepository) UpsertWaterLogSync(ctx context.Context, userID uuid.UUID, rec WaterLogSyncRecord, createdAt, updatedAt time.Time) (WaterLogSyncRecord, error) {
	dDate, err := database.DateFromString(rec.DiaryDate)
	if err != nil {
		return WaterLogSyncRecord{}, err
	}
	row, err := r.store.Queries(ctx).UpsertWaterLogSync(ctx, db.UpsertWaterLogSyncParams{
		ID:         rec.ID,
		UserID:     userID,
		DiaryDate:  dDate,
		AmountMl:   rec.AmountMl,
		StepUsedMl: rec.StepUsedMl,
		CreatedAt:  database.TimestamptzFromTime(createdAt),
		UpdatedAt:  database.TimestamptzFromTime(updatedAt),
	})
	if err != nil {
		return WaterLogSyncRecord{}, fmt.Errorf("nutrition.UpsertWaterLogSync: %w", err)
	}
	return mapWaterRow(row), nil
}

// SoftDeleteWaterLogSync soft-deletes a water log.
func (r *PostgresRepository) SoftDeleteWaterLogSync(ctx context.Context, id, userID uuid.UUID, ts time.Time) (WaterLogSyncRecord, bool, error) {
	row, err := r.store.Queries(ctx).SoftDeleteWaterLogSync(ctx, db.SoftDeleteWaterLogSyncParams{
		ID:        id,
		UserID:    userID,
		DeletedAt: database.TimestamptzFromTime(ts),
		UpdatedAt: database.TimestamptzFromTime(ts),
	})
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return WaterLogSyncRecord{}, false, nil
		}
		return WaterLogSyncRecord{}, false, fmt.Errorf("nutrition.SoftDeleteWaterLogSync: %w", err)
	}
	return mapWaterRow(row), true, nil
}

// PullWaterLogChanges lists water log deltas after cursor.
func (r *PostgresRepository) PullWaterLogChanges(ctx context.Context, userID uuid.UUID, cursorTS time.Time, cursorID uuid.UUID, limit int32) ([]WaterLogSyncRecord, error) {
	rows, err := r.store.Queries(ctx).PullWaterLogChanges(ctx, db.PullWaterLogChangesParams{
		UserID:   userID,
		CursorTs: database.TimestamptzFromTime(cursorTS),
		CursorID: cursorID,
		Lim:      limit,
	})
	if err != nil {
		return nil, fmt.Errorf("nutrition.PullWaterLogChanges: %w", err)
	}
	out := make([]WaterLogSyncRecord, 0, len(rows))
	for _, row := range rows {
		out = append(out, mapWaterRow(row))
	}
	return out, nil
}

func mapFoodRow(row db.Food) FoodSyncRecord {
	micro := &Micronutrients{
		SugarsG:             database.NumericToFloat64Ptr(row.SugarsG),
		FiberG:              database.NumericToFloat64Ptr(row.FiberG),
		SaturatedFatG:       database.NumericToFloat64Ptr(row.SaturatedFatG),
		MonounsaturatedFatG: database.NumericToFloat64Ptr(row.MonounsaturatedFatG),
		PolyunsaturatedFatG: database.NumericToFloat64Ptr(row.PolyunsaturatedFatG),
		TransFatG:           database.NumericToFloat64Ptr(row.TransFatG),
		SaltG:               database.NumericToFloat64Ptr(row.SaltG),
		SodiumMg:            database.NumericToFloat64Ptr(row.SodiumMg),
		CholesterolMg:       database.NumericToFloat64Ptr(row.CholesterolMg),
	}
	return FoodSyncRecord{
		ID:              row.ID,
		OwnerUserID:     database.UUIDToPtr(row.OwnerUserID),
		Name:            row.Name,
		Brand:           database.TextToPtr(row.Brand),
		Barcode:         database.TextToPtr(row.Barcode),
		Source:          row.Source,
		BaseAmountG:     database.NumericToFloat64(row.BaseAmountG),
		DefaultServingG: database.NumericToFloat64(row.DefaultServingG),
		ServingLabel:    row.ServingLabel,
		Kcal:            database.NumericToFloat64(row.Kcal),
		ProteinG:        database.NumericToFloat64(row.ProteinG),
		CarbsG:          database.NumericToFloat64(row.CarbsG),
		FatsG:           database.NumericToFloat64(row.FatsG),
		Micronutrients:  micro,
		Version:         row.Version,
		CreatedAtMs:     timeutil.ToUnixMilli(row.CreatedAt.Time),
		UpdatedAtMs:     timeutil.ToUnixMilli(row.UpdatedAt.Time),
		DeletedAtMs:     database.TimestamptzToMillisPtr(row.DeletedAt),
	}
}

func mapRecipeRow(row db.Recipe, ings []RecipeIngredientSyncRecord) RecipeSyncRecord {
	if ings == nil {
		ings = []RecipeIngredientSyncRecord{}
	}
	return RecipeSyncRecord{
		ID:            row.ID,
		Name:          row.Name,
		ServingsYield: database.NumericToFloat64(row.ServingsYield),
		Ingredients:   ings,
		Version:       row.Version,
		CreatedAtMs:   timeutil.ToUnixMilli(row.CreatedAt.Time),
		UpdatedAtMs:   timeutil.ToUnixMilli(row.UpdatedAt.Time),
		DeletedAtMs:   database.TimestamptzToMillisPtr(row.DeletedAt),
	}
}

func mapDiaryRow(row db.DiaryEntry) DiaryEntrySyncRecord {
	return DiaryEntrySyncRecord{
		ID:               row.ID,
		DiaryDate:        database.DateToString(row.DiaryDate),
		MealSlotID:       row.MealSlotID,
		FoodID:           database.UUIDToPtr(row.FoodID),
		RecipeID:         database.UUIDToPtr(row.RecipeID),
		ItemNameSnapshot: row.ItemNameSnapshot,
		QuantityG:        database.NumericToFloat64(row.QuantityG),
		ServingsCount:    database.NumericToFloat64Ptr(row.ServingsCount),
		Kcal:             database.NumericToFloat64(row.Kcal),
		ProteinG:         database.NumericToFloat64(row.ProteinG),
		CarbsG:           database.NumericToFloat64(row.CarbsG),
		FatsG:            database.NumericToFloat64(row.FatsG),
		Version:          row.Version,
		CreatedAtMs:      timeutil.ToUnixMilli(row.CreatedAt.Time),
		UpdatedAtMs:      timeutil.ToUnixMilli(row.UpdatedAt.Time),
		DeletedAtMs:      database.TimestamptzToMillisPtr(row.DeletedAt),
	}
}

func mapWaterRow(row db.WaterLog) WaterLogSyncRecord {
	return WaterLogSyncRecord{
		ID:          row.ID,
		DiaryDate:   database.DateToString(row.DiaryDate),
		AmountMl:    row.AmountMl,
		StepUsedMl:  row.StepUsedMl,
		Version:     row.Version,
		CreatedAtMs: timeutil.ToUnixMilli(row.CreatedAt.Time),
		UpdatedAtMs: timeutil.ToUnixMilli(row.UpdatedAt.Time),
		DeletedAtMs: database.TimestamptzToMillisPtr(row.DeletedAt),
	}
}
