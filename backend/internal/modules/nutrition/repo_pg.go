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

// PostgresRepository implements RepositoryPort, DailyHydrationReader, and SyncRepoPort using PostgreSQL and sqlc.
type PostgresRepository struct {
	store *repo.Store
}

// NewPostgresRepository constructs a nutrition PostgresRepository backed by pgx/v5 and sqlc.
func NewPostgresRepository(pool *pgxpool.Pool) *PostgresRepository {
	return &PostgresRepository{store: repo.NewStore(pool)}
}

// RunInTx executes fn inside a PostgreSQL transaction or nested savepoint.
func (r *PostgresRepository) RunInTx(ctx context.Context, fn func(ctx context.Context) error) error {
	return r.store.RunInTx(ctx, fn)
}

// ExecuteSeedSQL executes an idempotent static seed SQL script inside a PostgreSQL transaction.
func (r *PostgresRepository) ExecuteSeedSQL(ctx context.Context, sqlText string) error {
	return r.store.ExecuteSeedSQL(ctx, sqlText)
}

// GetDailyWaterTotalMl returns total hydration in milliliters (clamped >= 0) for a user and UTC date.
func (r *PostgresRepository) GetDailyWaterTotalMl(ctx context.Context, userID uuid.UUID, date time.Time) (int64, error) {
	total, err := r.GetRawDailyWaterTotalMl(ctx, userID, date)
	if err != nil {
		return 0, err
	}
	if total < 0 {
		return 0, nil
	}
	return total, nil
}

// GetRawDailyWaterTotalMl returns the unclamped sum of active water_logs for a user and UTC date.
func (r *PostgresRepository) GetRawDailyWaterTotalMl(ctx context.Context, userID uuid.UUID, date time.Time) (int64, error) {
	total, err := r.store.Queries(ctx).SumDailyWaterMl(ctx, db.SumDailyWaterMlParams{
		UserID:    userID,
		DiaryDate: pgtype.Date{Time: date.UTC(), Valid: true},
	})
	if err != nil {
		return 0, fmt.Errorf("nutrition.GetRawDailyWaterTotalMl: %w", err)
	}
	return total, nil
}

// -----------------------------------------------------------------------------
// Foods
// -----------------------------------------------------------------------------

// GetFoodCatalogSummary returns count and max updated_at for public catalog ETag computation.
func (r *PostgresRepository) GetFoodCatalogSummary(ctx context.Context, filter FoodCatalogFilter) (FoodCatalogSummary, error) {
	src := ""
	if filter.Source != "" && filter.Source != "all" {
		src = filter.Source
	}
	row, err := r.store.Queries(ctx).GetFoodCatalogSummary(ctx, db.GetFoodCatalogSummaryParams{
		Source: database.TextFromNonEmpty(src),
		Q:      database.TextFromNonEmpty(filter.Query),
	})
	if err != nil {
		return FoodCatalogSummary{}, fmt.Errorf("nutrition.GetFoodCatalogSummary: %w", err)
	}
	maxTS := time.Unix(0, 0).UTC()
	if row.MaxUpdatedAt.Valid {
		maxTS = timeutil.TruncateMillisUTC(row.MaxUpdatedAt.Time)
	}
	return FoodCatalogSummary{
		TotalCount:   row.TotalCount,
		MaxUpdatedAt: maxTS,
	}, nil
}

// ListFoodCatalog returns keyset-paginated public catalog foods ordered by (updated_at, id).
func (r *PostgresRepository) ListFoodCatalog(ctx context.Context, filter FoodCatalogFilter, limit int32) ([]FoodSyncRecord, error) {
	src := ""
	if filter.Source != "" && filter.Source != "all" {
		src = filter.Source
	}
	rows, err := r.store.Queries(ctx).ListFoodCatalog(ctx, db.ListFoodCatalogParams{
		Source:   database.TextFromNonEmpty(src),
		Q:        database.TextFromNonEmpty(filter.Query),
		CursorTs: database.TimestamptzFromTime(filter.CursorTS),
		CursorID: filter.CursorID,
		Lim:      limit,
	})
	if err != nil {
		return nil, fmt.Errorf("nutrition.ListFoodCatalog: %w", err)
	}
	return mapFoodRows(rows), nil
}

// SearchFoodsForUser searches user-owned and/or public catalog foods using pg_trgm similarity and exact barcode match.
func (r *PostgresRepository) SearchFoodsForUser(ctx context.Context, userID uuid.UUID, q, scope string, limit int32) ([]FoodSyncRecord, error) {
	rows, err := r.store.Queries(ctx).SearchFoodsForUser(ctx, db.SearchFoodsForUserParams{
		Scope:  scope,
		UserID: database.UUIDFromPtr(&userID),
		Q:      q,
		Lim:    limit,
	})
	if err != nil {
		return nil, fmt.Errorf("nutrition.SearchFoodsForUser: %w", err)
	}
	return mapFoodRows(rows), nil
}

// ListUserFoods lists active foods owned by userID.
func (r *PostgresRepository) ListUserFoods(ctx context.Context, userID uuid.UUID, q string, limit int32) ([]FoodSyncRecord, error) {
	rows, err := r.store.Queries(ctx).ListUserFoods(ctx, db.ListUserFoodsParams{
		UserID: database.UUIDFromPtr(&userID),
		Q:      database.TextFromNonEmpty(q),
		Lim:    limit,
	})
	if err != nil {
		return nil, fmt.Errorf("nutrition.ListUserFoods: %w", err)
	}
	return mapFoodRows(rows), nil
}

// GetFoodByIDForUser returns an active food visible to userID (public or user-owned).
func (r *PostgresRepository) GetFoodByIDForUser(ctx context.Context, id, userID uuid.UUID) (FoodSyncRecord, bool, error) {
	row, err := r.store.Queries(ctx).GetFoodByIDForUser(ctx, db.GetFoodByIDForUserParams{
		ID:     id,
		UserID: database.UUIDFromPtr(&userID),
	})
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return FoodSyncRecord{}, false, nil
		}
		return FoodSyncRecord{}, false, fmt.Errorf("nutrition.GetFoodByIDForUser: %w", err)
	}
	return mapFoodRow(row), true, nil
}

// GetFoodByBarcodeForUser looks up an active food by barcode, prioritizing user-owned items over public catalog items.
func (r *PostgresRepository) GetFoodByBarcodeForUser(ctx context.Context, userID uuid.UUID, barcode string) (FoodSyncRecord, bool, error) {
	row, err := r.store.Queries(ctx).GetFoodByBarcode(ctx, db.GetFoodByBarcodeParams{
		Barcode: database.TextFromNonEmpty(barcode),
		UserID:  database.UUIDFromPtr(&userID),
	})
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return FoodSyncRecord{}, false, nil
		}
		return FoodSyncRecord{}, false, fmt.Errorf("nutrition.GetFoodByBarcodeForUser: %w", err)
	}
	return mapFoodRow(row), true, nil
}

// UpsertPublicCatalogFoodByBarcode idempotently persists a public OpenFoodFacts/catalog food by unique barcode.
func (r *PostgresRepository) UpsertPublicCatalogFoodByBarcode(ctx context.Context, rec FoodSyncRecord, now time.Time) (FoodSyncRecord, error) {
	nums, err := toFoodNumericSet(rec)
	if err != nil {
		return FoodSyncRecord{}, err
	}
	row, err := r.store.Queries(ctx).UpsertPublicCatalogFoodByBarcode(ctx, db.UpsertPublicCatalogFoodByBarcodeParams{
		ID:                  rec.ID,
		Name:                rec.Name,
		Brand:               database.TextFromPtr(rec.Brand),
		Barcode:             database.TextFromPtr(rec.Barcode),
		Source:              rec.Source,
		BaseAmountG:         nums.baseAmt,
		DefaultServingG:     nums.defServ,
		ServingLabel:        rec.ServingLabel,
		Kcal:                nums.kcal,
		ProteinG:            nums.pro,
		CarbsG:              nums.carbs,
		FatsG:               nums.fats,
		SugarsG:             nums.sugars,
		FiberG:              nums.fiber,
		SaturatedFatG:       nums.satFat,
		MonounsaturatedFatG: nums.monoFat,
		PolyunsaturatedFatG: nums.polyFat,
		TransFatG:           nums.transFat,
		SaltG:               nums.salt,
		SodiumMg:            nums.sodium,
		CholesterolMg:       nums.chol,
		CreatedAt:           database.TimestamptzFromTime(now),
		UpdatedAt:           database.TimestamptzFromTime(now),
	})
	if err != nil {
		return FoodSyncRecord{}, fmt.Errorf("nutrition.UpsertPublicCatalogFoodByBarcode: %w", err)
	}
	return mapFoodRow(row), nil
}

// InsertCommunityFood creates a public community food and surfaces barcode collisions as ErrBarcodeConflict.
func (r *PostgresRepository) InsertCommunityFood(ctx context.Context, rec FoodSyncRecord, now time.Time) (FoodSyncRecord, error) {
	nums, err := toFoodNumericSet(rec)
	if err != nil {
		return FoodSyncRecord{}, err
	}
	row, err := r.store.Queries(ctx).InsertCommunityFood(ctx, db.InsertCommunityFoodParams{
		ID:                  rec.ID,
		Name:                rec.Name,
		Brand:               database.TextFromPtr(rec.Brand),
		Barcode:             database.TextFromPtr(rec.Barcode),
		BaseAmountG:         nums.baseAmt,
		DefaultServingG:     nums.defServ,
		ServingLabel:        rec.ServingLabel,
		Kcal:                nums.kcal,
		ProteinG:            nums.pro,
		CarbsG:              nums.carbs,
		FatsG:               nums.fats,
		SugarsG:             nums.sugars,
		FiberG:              nums.fiber,
		SaturatedFatG:       nums.satFat,
		MonounsaturatedFatG: nums.monoFat,
		PolyunsaturatedFatG: nums.polyFat,
		TransFatG:           nums.transFat,
		SaltG:               nums.salt,
		SodiumMg:            nums.sodium,
		CholesterolMg:       nums.chol,
		CreatedAt:           database.TimestamptzFromTime(now),
		UpdatedAt:           database.TimestamptzFromTime(now),
	})
	if err != nil {
		if constraint, ok := database.IsUniqueViolation(err); ok && constraint == "uq_foods_catalog_barcode" {
			return FoodSyncRecord{}, ErrBarcodeConflict
		}
		return FoodSyncRecord{}, fmt.Errorf("nutrition.InsertCommunityFood: %w", err)
	}
	return mapFoodRow(row), nil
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
	nums, err := toFoodNumericSet(rec)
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
		BaseAmountG:         nums.baseAmt,
		DefaultServingG:     nums.defServ,
		ServingLabel:        rec.ServingLabel,
		Kcal:                nums.kcal,
		ProteinG:            nums.pro,
		CarbsG:              nums.carbs,
		FatsG:               nums.fats,
		SugarsG:             nums.sugars,
		FiberG:              nums.fiber,
		SaturatedFatG:       nums.satFat,
		MonounsaturatedFatG: nums.monoFat,
		PolyunsaturatedFatG: nums.polyFat,
		TransFatG:           nums.transFat,
		SaltG:               nums.salt,
		SodiumMg:            nums.sodium,
		CholesterolMg:       nums.chol,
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
	return mapFoodRows(rows), nil
}

// -----------------------------------------------------------------------------
// Recipes
// -----------------------------------------------------------------------------

// ListActiveRecipesByUser lists active recipes owned by userID with optional name query.
func (r *PostgresRepository) ListActiveRecipesByUser(ctx context.Context, userID uuid.UUID, q string) ([]RecipeSyncRecord, error) {
	rows, err := r.store.Queries(ctx).ListActiveRecipesByUser(ctx, db.ListActiveRecipesByUserParams{
		UserID: userID,
		Q:      database.TextFromNonEmpty(q),
	})
	if err != nil {
		return nil, fmt.Errorf("nutrition.ListActiveRecipesByUser: %w", err)
	}
	out := make([]RecipeSyncRecord, 0, len(rows))
	for _, row := range rows {
		ings, ingErr := r.listRecipeIngredients(ctx, row.ID)
		if ingErr != nil {
			return nil, ingErr
		}
		out = append(out, mapRecipeRow(row, ings))
	}
	return out, nil
}

// GetActiveRecipeByIDForUser returns an active recipe owned by userID.
func (r *PostgresRepository) GetActiveRecipeByIDForUser(ctx context.Context, id, userID uuid.UUID) (RecipeSyncRecord, bool, error) {
	row, err := r.store.Queries(ctx).GetActiveRecipeByIDForUser(ctx, db.GetActiveRecipeByIDForUserParams{
		ID:     id,
		UserID: userID,
	})
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return RecipeSyncRecord{}, false, nil
		}
		return RecipeSyncRecord{}, false, fmt.Errorf("nutrition.GetActiveRecipeByIDForUser: %w", err)
	}
	ings, ingErr := r.listRecipeIngredients(ctx, row.ID)
	if ingErr != nil {
		return RecipeSyncRecord{}, false, ingErr
	}
	return mapRecipeRow(row, ings), true, nil
}

// ListActiveRecipeIngredientsWithFood returns active recipe ingredients joined with food nutrition facts.
func (r *PostgresRepository) ListActiveRecipeIngredientsWithFood(ctx context.Context, recipeID uuid.UUID) ([]RecipeIngredientRow, error) {
	rows, err := r.store.Queries(ctx).ListActiveRecipeIngredientsWithFood(ctx, recipeID)
	if err != nil {
		return nil, fmt.Errorf("nutrition.ListActiveRecipeIngredientsWithFood: %w", err)
	}
	out := make([]RecipeIngredientRow, 0, len(rows))
	for _, row := range rows {
		out = append(out, RecipeIngredientRow{
			ID:          row.ID,
			RecipeID:    row.RecipeID,
			FoodID:      row.FoodID,
			FoodName:    row.FoodName,
			AmountG:     database.NumericToFloat64(row.AmountG),
			Position:    int(row.Position),
			BaseAmountG: database.NumericToFloat64(row.BaseAmountG),
			Kcal:        database.NumericToFloat64(row.Kcal),
			ProteinG:    database.NumericToFloat64(row.ProteinG),
			CarbsG:      database.NumericToFloat64(row.CarbsG),
			FatsG:       database.NumericToFloat64(row.FatsG),
			Micronutrients: &Micronutrients{
				SugarsG:             database.NumericToFloat64Ptr(row.SugarsG),
				FiberG:              database.NumericToFloat64Ptr(row.FiberG),
				SaturatedFatG:       database.NumericToFloat64Ptr(row.SaturatedFatG),
				MonounsaturatedFatG: database.NumericToFloat64Ptr(row.MonounsaturatedFatG),
				PolyunsaturatedFatG: database.NumericToFloat64Ptr(row.PolyunsaturatedFatG),
				TransFatG:           database.NumericToFloat64Ptr(row.TransFatG),
				SaltG:               database.NumericToFloat64Ptr(row.SaltG),
				SodiumMg:            database.NumericToFloat64Ptr(row.SodiumMg),
				CholesterolMg:       database.NumericToFloat64Ptr(row.CholesterolMg),
			},
		})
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

	var saved RecipeSyncRecord
	txErr := r.store.RunInTx(ctx, func(txCtx context.Context) error {
		q := r.store.Queries(txCtx)
		row, upErr := q.UpsertRecipeSync(txCtx, db.UpsertRecipeSyncParams{
			ID:            rec.ID,
			UserID:        userID,
			Name:          rec.Name,
			ServingsYield: yieldNum,
			CreatedAt:     database.TimestamptzFromTime(createdAt),
			UpdatedAt:     database.TimestamptzFromTime(updatedAt),
		})
		if upErr != nil {
			return fmt.Errorf("nutrition.UpsertRecipeSync: %w", upErr)
		}

		if clrErr := q.SoftDeleteRecipeIngredientsByRecipe(txCtx, db.SoftDeleteRecipeIngredientsByRecipeParams{
			RecipeID:  row.ID,
			DeletedAt: database.TimestamptzFromTime(updatedAt),
			UpdatedAt: database.TimestamptzFromTime(updatedAt),
		}); clrErr != nil {
			return fmt.Errorf("nutrition.UpsertRecipeSync clear ingredients: %w", clrErr)
		}

		for _, ing := range rec.Ingredients {
			if ing.Position < 0 || ing.Position > math.MaxInt16 {
				return fmt.Errorf("invalid ingredient position %d", ing.Position)
			}
			amt, amtErr := database.Float64ToNumeric(ing.AmountG, 3)
			if amtErr != nil {
				return amtErr
			}
			if ingErr := q.UpsertRecipeIngredientSync(txCtx, db.UpsertRecipeIngredientSyncParams{
				ID:        ing.ID,
				RecipeID:  row.ID,
				FoodID:    ing.FoodID,
				AmountG:   amt,
				Position:  int16(ing.Position), //nolint:gosec // bounded 0..MaxInt16
				CreatedAt: database.TimestamptzFromTime(createdAt),
				UpdatedAt: database.TimestamptzFromTime(updatedAt),
			}); ingErr != nil {
				return fmt.Errorf("nutrition.UpsertRecipeSync ingredient: %w", ingErr)
			}
		}

		ings, listErr := r.listRecipeIngredients(txCtx, row.ID)
		if listErr != nil {
			return listErr
		}
		saved = mapRecipeRow(row, ings)
		return nil
	})
	if txErr != nil {
		return RecipeSyncRecord{}, txErr
	}
	return saved, nil
}

// SoftDeleteRecipeSync soft-deletes a recipe and its child ingredients atomically.
func (r *PostgresRepository) SoftDeleteRecipeSync(ctx context.Context, id, userID uuid.UUID, ts time.Time) (RecipeSyncRecord, bool, error) {
	var deleted RecipeSyncRecord
	var ok bool
	txErr := r.store.RunInTx(ctx, func(txCtx context.Context) error {
		q := r.store.Queries(txCtx)
		row, err := q.SoftDeleteRecipeSync(txCtx, db.SoftDeleteRecipeSyncParams{
			ID:        id,
			UserID:    userID,
			DeletedAt: database.TimestamptzFromTime(ts),
			UpdatedAt: database.TimestamptzFromTime(ts),
		})
		if err != nil {
			if errors.Is(err, pgx.ErrNoRows) {
				ok = false
				return nil
			}
			return fmt.Errorf("nutrition.SoftDeleteRecipeSync: %w", err)
		}
		if childErr := q.SoftDeleteRecipeIngredientsByRecipe(txCtx, db.SoftDeleteRecipeIngredientsByRecipeParams{
			RecipeID:  id,
			DeletedAt: database.TimestamptzFromTime(ts),
			UpdatedAt: database.TimestamptzFromTime(ts),
		}); childErr != nil {
			return fmt.Errorf("nutrition.SoftDeleteRecipeSync ingredients: %w", childErr)
		}
		deleted = mapRecipeRow(row, nil)
		ok = true
		return nil
	})
	if txErr != nil {
		return RecipeSyncRecord{}, false, txErr
	}
	return deleted, ok, nil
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

// -----------------------------------------------------------------------------
// Diary Entries
// -----------------------------------------------------------------------------

// ListDiaryEntriesByDate lists active diary entries for a user and UTC date.
func (r *PostgresRepository) ListDiaryEntriesByDate(ctx context.Context, userID uuid.UUID, date time.Time) ([]DiaryEntrySyncRecord, error) {
	rows, err := r.store.Queries(ctx).ListDiaryEntriesByDate(ctx, db.ListDiaryEntriesByDateParams{
		UserID:    userID,
		DiaryDate: pgtype.Date{Time: date.UTC(), Valid: true},
	})
	if err != nil {
		return nil, fmt.Errorf("nutrition.ListDiaryEntriesByDate: %w", err)
	}
	out := make([]DiaryEntrySyncRecord, 0, len(rows))
	for _, row := range rows {
		out = append(out, mapDiaryRow(row))
	}
	return out, nil
}

// GetActiveDiaryEntryByIDForUser returns an active diary entry owned by userID.
func (r *PostgresRepository) GetActiveDiaryEntryByIDForUser(ctx context.Context, id, userID uuid.UUID) (DiaryEntrySyncRecord, bool, error) {
	row, err := r.store.Queries(ctx).GetActiveDiaryEntryByIDForUser(ctx, db.GetActiveDiaryEntryByIDForUserParams{
		ID:     id,
		UserID: userID,
	})
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return DiaryEntrySyncRecord{}, false, nil
		}
		return DiaryEntrySyncRecord{}, false, fmt.Errorf("nutrition.GetActiveDiaryEntryByIDForUser: %w", err)
	}
	return mapDiaryRow(row), true, nil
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

// -----------------------------------------------------------------------------
// Water Logs
// -----------------------------------------------------------------------------

// ListWaterLogsByDate lists active water logs for a user and UTC date.
func (r *PostgresRepository) ListWaterLogsByDate(ctx context.Context, userID uuid.UUID, date time.Time) ([]WaterLogSyncRecord, error) {
	rows, err := r.store.Queries(ctx).ListWaterLogsByDate(ctx, db.ListWaterLogsByDateParams{
		UserID:    userID,
		DiaryDate: pgtype.Date{Time: date.UTC(), Valid: true},
	})
	if err != nil {
		return nil, fmt.Errorf("nutrition.ListWaterLogsByDate: %w", err)
	}
	out := make([]WaterLogSyncRecord, 0, len(rows))
	for _, row := range rows {
		out = append(out, mapWaterRow(row))
	}
	return out, nil
}

// GetActiveWaterLogByIDForUser returns an active water log owned by userID.
func (r *PostgresRepository) GetActiveWaterLogByIDForUser(ctx context.Context, id, userID uuid.UUID) (WaterLogSyncRecord, bool, error) {
	row, err := r.store.Queries(ctx).GetActiveWaterLogByIDForUser(ctx, db.GetActiveWaterLogByIDForUserParams{
		ID:     id,
		UserID: userID,
	})
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return WaterLogSyncRecord{}, false, nil
		}
		return WaterLogSyncRecord{}, false, fmt.Errorf("nutrition.GetActiveWaterLogByIDForUser: %w", err)
	}
	return mapWaterRow(row), true, nil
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

// -----------------------------------------------------------------------------
// Mapping helpers
// -----------------------------------------------------------------------------

type foodNumericSet struct {
	baseAmt  pgtype.Numeric
	defServ  pgtype.Numeric
	kcal     pgtype.Numeric
	pro      pgtype.Numeric
	carbs    pgtype.Numeric
	fats     pgtype.Numeric
	sugars   pgtype.Numeric
	fiber    pgtype.Numeric
	satFat   pgtype.Numeric
	monoFat  pgtype.Numeric
	polyFat  pgtype.Numeric
	transFat pgtype.Numeric
	salt     pgtype.Numeric
	sodium   pgtype.Numeric
	chol     pgtype.Numeric
}

func toFoodNumericSet(rec FoodSyncRecord) (foodNumericSet, error) {
	var err error
	var s foodNumericSet
	if s.baseAmt, err = database.Float64ToNumeric(rec.BaseAmountG, 3); err != nil {
		return foodNumericSet{}, err
	}
	if s.defServ, err = database.Float64ToNumeric(rec.DefaultServingG, 3); err != nil {
		return foodNumericSet{}, err
	}
	if s.kcal, err = database.Float64ToNumeric(rec.Kcal, 2); err != nil {
		return foodNumericSet{}, err
	}
	if s.pro, err = database.Float64ToNumeric(rec.ProteinG, 3); err != nil {
		return foodNumericSet{}, err
	}
	if s.carbs, err = database.Float64ToNumeric(rec.CarbsG, 3); err != nil {
		return foodNumericSet{}, err
	}
	if s.fats, err = database.Float64ToNumeric(rec.FatsG, 3); err != nil {
		return foodNumericSet{}, err
	}

	var m Micronutrients
	if rec.Micronutrients != nil {
		m = *rec.Micronutrients
	}
	if s.sugars, err = database.Float64PtrToNumeric(m.SugarsG, 3); err != nil {
		return foodNumericSet{}, err
	}
	if s.fiber, err = database.Float64PtrToNumeric(m.FiberG, 3); err != nil {
		return foodNumericSet{}, err
	}
	if s.satFat, err = database.Float64PtrToNumeric(m.SaturatedFatG, 3); err != nil {
		return foodNumericSet{}, err
	}
	if s.monoFat, err = database.Float64PtrToNumeric(m.MonounsaturatedFatG, 3); err != nil {
		return foodNumericSet{}, err
	}
	if s.polyFat, err = database.Float64PtrToNumeric(m.PolyunsaturatedFatG, 3); err != nil {
		return foodNumericSet{}, err
	}
	if s.transFat, err = database.Float64PtrToNumeric(m.TransFatG, 3); err != nil {
		return foodNumericSet{}, err
	}
	if s.salt, err = database.Float64PtrToNumeric(m.SaltG, 3); err != nil {
		return foodNumericSet{}, err
	}
	if s.sodium, err = database.Float64PtrToNumeric(m.SodiumMg, 3); err != nil {
		return foodNumericSet{}, err
	}
	if s.chol, err = database.Float64PtrToNumeric(m.CholesterolMg, 3); err != nil {
		return foodNumericSet{}, err
	}
	return s, nil
}

func mapFoodRows(rows []db.Food) []FoodSyncRecord {
	out := make([]FoodSyncRecord, 0, len(rows))
	for _, row := range rows {
		out = append(out, mapFoodRow(row))
	}
	return out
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
