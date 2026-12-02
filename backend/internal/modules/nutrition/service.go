package nutrition

import (
	"context"
	"crypto/sha256"
	"encoding/hex"
	"fmt"
	"math"
	"regexp"
	"strings"
	"time"
	"unicode/utf8"

	"github.com/google/uuid"

	"github.com/Javier0703/iron/backend/internal/modules/users"
	"github.com/Javier0703/iron/backend/internal/platform/timeutil"
)

var barcodeRegex = regexp.MustCompile(`^[A-Za-z0-9._:-]{4,64}$`)

// Service implements IRON's nutrition domain logic (3-tier food cascade, recipes, diary, and hydration).
type Service struct {
	repo      RepositoryPort
	mealSlots users.MealSlotOwnershipChecker
	ext       ExternalFoodProvider
	now       func() time.Time
}

// NewService constructs a nutrition Service.
func NewService(repo RepositoryPort, mealSlots users.MealSlotOwnershipChecker, ext ExternalFoodProvider) *Service {
	return &Service{
		repo:      repo,
		mealSlots: mealSlots,
		ext:       ext,
		now:       timeutil.NowUTC,
	}
}

// -----------------------------------------------------------------------------
// Catalog & Search (Layer 1 & Layer 2)
// -----------------------------------------------------------------------------

// GetFoodCatalog returns a paginated, ETag-cacheable snapshot of the public food catalog (owner_user_id IS NULL).
func (s *Service) GetFoodCatalog(ctx context.Context, filter FoodCatalogFilter) (FoodCatalogResponse, error) {
	if err := validateCatalogFilter(&filter, 100); err != nil {
		return FoodCatalogResponse{}, err
	}

	summary, err := s.repo.GetFoodCatalogSummary(ctx, filter)
	if err != nil {
		return FoodCatalogResponse{}, err
	}

	etag := computeFoodCatalogETag(summary, filter)

	items, err := s.repo.ListFoodCatalog(ctx, filter, int32(filter.Limit+1)) //nolint:gosec // bounded 1..500
	if err != nil {
		return FoodCatalogResponse{}, err
	}

	hasMore := false
	if len(items) > filter.Limit {
		hasMore = true
		items = items[:filter.Limit]
	}

	var nextTS *string
	var nextID *uuid.UUID
	if len(items) > 0 {
		last := items[len(items)-1]
		ts := timeutil.FormatCursorISO(timeutil.FromUnixMilli(last.UpdatedAtMs))
		id := last.ID
		nextTS = &ts
		nextID = &id
	}

	return FoodCatalogResponse{
		Items:        items,
		NextCursorTS: nextTS,
		NextCursorID: nextID,
		HasMore:      hasMore,
		TotalCount:   summary.TotalCount,
		ETag:         etag,
	}, nil
}

// SearchFoods searches Layer-1 IRON foods (user-owned + public catalog) by text or barcode.
func (s *Service) SearchFoods(ctx context.Context, userID uuid.UUID, query, scope string, limit int) ([]FoodSyncRecord, error) {
	q := strings.TrimSpace(query)
	if n := utf8.RuneCountInString(q); n < 1 || n > 120 {
		return nil, newValidationError("query 'q' must be between 1 and 120 characters", map[string]any{"field": "q"})
	}
	sc := strings.TrimSpace(scope)
	if sc == "" {
		sc = "all"
	}
	switch sc {
	case "all", "my_foods", "library":
	default:
		return nil, newValidationError("scope must be one of: all, my_foods, library", map[string]any{"field": "scope"})
	}
	if limit == 0 {
		limit = 30
	}
	if limit < 1 || limit > 100 {
		return nil, newValidationError("limit must be between 1 and 100", map[string]any{"field": "limit"})
	}
	return s.repo.SearchFoodsForUser(ctx, userID, q, sc, int32(limit)) //nolint:gosec // bounded 1..100
}

// ListMyFoods lists active foods owned by the authenticated user.
func (s *Service) ListMyFoods(ctx context.Context, userID uuid.UUID, query string, limit int) ([]FoodSyncRecord, error) {
	q := strings.TrimSpace(query)
	if utf8.RuneCountInString(q) > 120 {
		return nil, newValidationError("query 'q' must be at most 120 characters", map[string]any{"field": "q"})
	}
	if limit == 0 {
		limit = 30
	}
	if limit < 1 || limit > 100 {
		return nil, newValidationError("limit must be between 1 and 100", map[string]any{"field": "limit"})
	}
	return s.repo.ListUserFoods(ctx, userID, q, int32(limit)) //nolint:gosec // bounded 1..100
}

// GetFoodByID returns a public food or a custom food owned by userID.
func (s *Service) GetFoodByID(ctx context.Context, userID, foodID uuid.UUID) (FoodSyncRecord, error) {
	item, found, err := s.repo.GetFoodByIDForUser(ctx, foodID, userID)
	if err != nil {
		return FoodSyncRecord{}, err
	}
	if !found {
		return FoodSyncRecord{}, ErrFoodNotFound
	}
	return item, nil
}

// GetFoodByBarcode resolves a barcode via Layer 1 (local DB) and Layer 2 (OpenFoodFacts + idempotent auto-cache).
func (s *Service) GetFoodByBarcode(ctx context.Context, userID uuid.UUID, rawBarcode string) (FoodSyncRecord, error) {
	barcode := strings.TrimSpace(rawBarcode)
	if !barcodeRegex.MatchString(barcode) {
		return FoodSyncRecord{}, newValidationError("invalid barcode format", map[string]any{"field": "barcode"})
	}

	// Layer 1: DB lookup (user custom food first, then public catalog)
	if local, found, err := s.repo.GetFoodByBarcodeForUser(ctx, userID, barcode); err != nil {
		return FoodSyncRecord{}, err
	} else if found {
		return local, nil
	}

	// Layer 2: External OpenFoodFacts fallback + idempotent auto-cache
	if s.ext == nil {
		return FoodSyncRecord{}, ErrFoodNotFound
	}

	extFood, found, err := s.ext.LookupByBarcode(ctx, barcode)
	if err != nil {
		return FoodSyncRecord{}, fmt.Errorf("%w: %w", ErrUpstreamUnavailable, err)
	}
	if !found {
		return FoodSyncRecord{}, ErrFoodNotFound
	}

	newID, idErr := uuid.NewV7()
	if idErr != nil {
		return FoodSyncRecord{}, fmt.Errorf("nutrition.GetFoodByBarcode uuid: %w", idErr)
	}

	codeCopy := barcode
	now := s.now()
	cached, saveErr := s.repo.UpsertPublicCatalogFoodByBarcode(ctx, FoodSyncRecord{
		ID:              newID,
		OwnerUserID:     nil,
		Name:            extFood.Name,
		Brand:           extFood.Brand,
		Barcode:         &codeCopy,
		Source:          "openfoodfacts",
		BaseAmountG:     extFood.BaseAmountG,
		DefaultServingG: extFood.DefaultServingG,
		ServingLabel:    extFood.ServingLabel,
		Kcal:            extFood.Kcal,
		ProteinG:        extFood.ProteinG,
		CarbsG:          extFood.CarbsG,
		FatsG:           extFood.FatsG,
		Micronutrients:  extFood.Micronutrients,
	}, now)
	if saveErr != nil {
		return FoodSyncRecord{}, saveErr
	}
	return cached, nil
}

// -----------------------------------------------------------------------------
// Layer 3: Custom & Community Foods CRUD
// -----------------------------------------------------------------------------

// CreateFood creates a user-owned custom food or contributes a new barcode food to the public community catalog.
func (s *Service) CreateFood(ctx context.Context, userID uuid.UUID, in CreateFoodInput) (FoodSyncRecord, error) {
	var foodID uuid.UUID
	if in.ID != nil {
		if *in.ID == uuid.Nil {
			return FoodSyncRecord{}, newValidationError("id cannot be nil UUID", map[string]any{"field": "id"})
		}
		foodID = *in.ID
	} else {
		genID, err := uuid.NewV7()
		if err != nil {
			return FoodSyncRecord{}, fmt.Errorf("nutrition.CreateFood uuid: %w", err)
		}
		foodID = genID
	}

	defServing := in.BaseAmountG
	if in.DefaultServingG != nil {
		defServing = *in.DefaultServingG
	}

	var kcalVal float64
	if in.Kcal != nil {
		kcalVal = *in.Kcal
	} else {
		if !isFiniteRange(in.ProteinG, 10000) || !isFiniteRange(in.CarbsG, 10000) || !isFiniteRange(in.FatsG, 10000) {
			return FoodSyncRecord{}, newValidationError("macros must be finite non-negative numbers", nil)
		}
		kcalVal = computeAutoKcal(in.ProteinG, in.CarbsG, in.FatsG)
	}

	rec := FoodSyncRecord{
		ID:              foodID,
		Name:            in.Name,
		Brand:           in.Brand,
		Barcode:         in.Barcode,
		BaseAmountG:     in.BaseAmountG,
		DefaultServingG: defServing,
		ServingLabel:    in.ServingLabel,
		Kcal:            kcalVal,
		ProteinG:        in.ProteinG,
		CarbsG:          in.CarbsG,
		FatsG:           in.FatsG,
		Micronutrients:  in.Micronutrients,
	}

	cleaned, err := validateAndNormalizeFood(rec)
	if err != nil {
		return FoodSyncRecord{}, err
	}

	now := s.now()
	if in.ContributeToCommunity {
		if cleaned.Barcode == nil {
			return FoodSyncRecord{}, newValidationError("barcode is required when contributing to community catalog", map[string]any{"field": "barcode"})
		}
		cleaned.Source = "community"
		cleaned.OwnerUserID = nil
		return s.repo.InsertCommunityFood(ctx, cleaned, now)
	}

	if existing, found, getErr := s.repo.GetFoodSyncByID(ctx, foodID); getErr != nil {
		return FoodSyncRecord{}, getErr
	} else if found && (existing.OwnerUserID == nil || *existing.OwnerUserID != userID) {
		return FoodSyncRecord{}, ErrForbidden
	}

	cleaned.Source = "user"
	cleaned.OwnerUserID = &userID
	return s.repo.UpsertFoodSync(ctx, userID, cleaned, now, now)
}

// UpdateFood partially updates a user-owned food item, supporting explicit null clearing for optional fields.
func (s *Service) UpdateFood(ctx context.Context, userID, foodID uuid.UUID, in UpdateFoodInput) (FoodSyncRecord, error) {
	existing, found, err := s.repo.GetFoodSyncByID(ctx, foodID)
	if err != nil {
		return FoodSyncRecord{}, err
	}
	if !found || existing.DeletedAtMs != nil {
		return FoodSyncRecord{}, ErrFoodNotFound
	}
	if existing.OwnerUserID == nil || *existing.OwnerUserID != userID {
		return FoodSyncRecord{}, ErrForbidden
	}

	if in.Name != nil {
		existing.Name = *in.Name
	}
	if in.ClearBrand {
		existing.Brand = nil
	} else if in.Brand != nil {
		existing.Brand = in.Brand
	}
	if in.ClearBarcode {
		existing.Barcode = nil
	} else if in.Barcode != nil {
		existing.Barcode = in.Barcode
	}
	if in.BaseAmountG != nil {
		existing.BaseAmountG = *in.BaseAmountG
	}
	if in.DefaultServingG != nil {
		existing.DefaultServingG = *in.DefaultServingG
	}
	if in.ServingLabel != nil {
		existing.ServingLabel = *in.ServingLabel
	}
	if in.Kcal != nil {
		existing.Kcal = *in.Kcal
	}
	if in.ProteinG != nil {
		existing.ProteinG = *in.ProteinG
	}
	if in.CarbsG != nil {
		existing.CarbsG = *in.CarbsG
	}
	if in.FatsG != nil {
		existing.FatsG = *in.FatsG
	}

	if in.ClearMicronutrients {
		existing.Micronutrients = &Micronutrients{}
	} else if in.Micronutrients != nil {
		if existing.Micronutrients == nil {
			existing.Micronutrients = &Micronutrients{}
		}
		applyMicronutrientsPatch(existing.Micronutrients, in.Micronutrients)
	}

	cleaned, valErr := validateAndNormalizeFood(existing)
	if valErr != nil {
		return FoodSyncRecord{}, valErr
	}

	now := s.now()
	createdAt := timeutil.FromUnixMilli(existing.CreatedAtMs)
	return s.repo.UpsertFoodSync(ctx, userID, cleaned, createdAt, now)
}

// DeleteFood soft-deletes a user-owned food item.
func (s *Service) DeleteFood(ctx context.Context, userID, foodID uuid.UUID) error {
	existing, found, err := s.repo.GetFoodSyncByID(ctx, foodID)
	if err != nil {
		return err
	}
	if !found || existing.DeletedAtMs != nil {
		return ErrFoodNotFound
	}
	if existing.OwnerUserID == nil || *existing.OwnerUserID != userID {
		return ErrForbidden
	}

	_, ok, delErr := s.repo.SoftDeleteFoodSync(ctx, foodID, userID, s.now())
	if delErr != nil {
		return delErr
	}
	if !ok {
		return ErrFoodNotFound
	}
	return nil
}

// -----------------------------------------------------------------------------
// Recipes CRUD
// -----------------------------------------------------------------------------

// ListRecipes lists active composite recipes owned by userID with computed per-serving macros and micronutrients.
func (s *Service) ListRecipes(ctx context.Context, userID uuid.UUID, query string) ([]RecipeView, error) {
	q := strings.TrimSpace(query)
	if utf8.RuneCountInString(q) > 120 {
		return nil, newValidationError("query 'q' must be at most 120 characters", map[string]any{"field": "q"})
	}
	rows, err := s.repo.ListActiveRecipesByUser(ctx, userID, q)
	if err != nil {
		return nil, err
	}
	out := make([]RecipeView, 0, len(rows))
	for _, rec := range rows {
		view, viewErr := s.buildRecipeView(ctx, rec)
		if viewErr != nil {
			return nil, viewErr
		}
		out = append(out, view)
	}
	return out, nil
}

// GetRecipe returns an active composite recipe owned by userID.
func (s *Service) GetRecipe(ctx context.Context, userID, recipeID uuid.UUID) (RecipeView, error) {
	rec, found, err := s.repo.GetActiveRecipeByIDForUser(ctx, recipeID, userID)
	if err != nil {
		return RecipeView{}, err
	}
	if !found {
		return RecipeView{}, ErrNotFound
	}
	return s.buildRecipeView(ctx, rec)
}

// CreateRecipe creates a new composite recipe and its ingredients inside an atomic transaction.
func (s *Service) CreateRecipe(ctx context.Context, userID uuid.UUID, in UpsertRecipeInput) (RecipeView, error) {
	var recipeID uuid.UUID
	if in.ID != nil {
		if *in.ID == uuid.Nil {
			return RecipeView{}, newValidationError("id cannot be nil UUID", map[string]any{"field": "id"})
		}
		recipeID = *in.ID
	} else {
		genID, err := uuid.NewV7()
		if err != nil {
			return RecipeView{}, fmt.Errorf("nutrition.CreateRecipe uuid: %w", err)
		}
		recipeID = genID
	}

	if existing, ownerID, found, err := s.repo.GetRecipeSyncByID(ctx, recipeID); err != nil {
		return RecipeView{}, err
	} else if found && ownerID != userID {
		return RecipeView{}, ErrForbidden
	} else if found && existing.DeletedAtMs == nil {
		// Allow idempotent upsert if client supplies same ID it owns; preserve createdAt below.
		_ = existing
	}

	rec, err := s.prepareRecipeRecord(ctx, userID, recipeID, in)
	if err != nil {
		return RecipeView{}, err
	}

	now := s.now()
	var saved RecipeSyncRecord
	txErr := s.repo.RunInTx(ctx, func(txCtx context.Context) error {
		var upErr error
		saved, upErr = s.repo.UpsertRecipeSync(txCtx, userID, rec, now, now)
		return upErr
	})
	if txErr != nil {
		return RecipeView{}, txErr
	}
	return s.buildRecipeView(ctx, saved)
}

// UpdateRecipe replaces recipe metadata and ingredients atomically for a user-owned recipe.
func (s *Service) UpdateRecipe(ctx context.Context, userID, recipeID uuid.UUID, in UpsertRecipeInput) (RecipeView, error) {
	existing, ownerID, found, err := s.repo.GetRecipeSyncByID(ctx, recipeID)
	if err != nil {
		return RecipeView{}, err
	}
	if !found || existing.DeletedAtMs != nil {
		return RecipeView{}, ErrNotFound
	}
	if ownerID != userID {
		return RecipeView{}, ErrForbidden
	}

	rec, err := s.prepareRecipeRecord(ctx, userID, recipeID, in)
	if err != nil {
		return RecipeView{}, err
	}

	createdAt := timeutil.FromUnixMilli(existing.CreatedAtMs)
	now := s.now()
	var saved RecipeSyncRecord
	txErr := s.repo.RunInTx(ctx, func(txCtx context.Context) error {
		var upErr error
		saved, upErr = s.repo.UpsertRecipeSync(txCtx, userID, rec, createdAt, now)
		return upErr
	})
	if txErr != nil {
		return RecipeView{}, txErr
	}
	return s.buildRecipeView(ctx, saved)
}

// DeleteRecipe soft-deletes a user-owned recipe and its child ingredients.
func (s *Service) DeleteRecipe(ctx context.Context, userID, recipeID uuid.UUID) error {
	existing, ownerID, found, err := s.repo.GetRecipeSyncByID(ctx, recipeID)
	if err != nil {
		return err
	}
	if !found || existing.DeletedAtMs != nil {
		return ErrNotFound
	}
	if ownerID != userID {
		return ErrForbidden
	}

	_, ok, delErr := s.repo.SoftDeleteRecipeSync(ctx, recipeID, userID, s.now())
	if delErr != nil {
		return delErr
	}
	if !ok {
		return ErrNotFound
	}
	return nil
}

func (s *Service) prepareRecipeRecord(ctx context.Context, userID, recipeID uuid.UUID, in UpsertRecipeInput) (RecipeSyncRecord, error) {
	name := strings.TrimSpace(in.Name)
	if n := utf8.RuneCountInString(name); n < 1 || n > 140 {
		return RecipeSyncRecord{}, newValidationError("recipe name must be between 1 and 140 characters", map[string]any{"field": "name"})
	}
	if !isFiniteExclusiveMin(in.ServingsYield, 1000) {
		return RecipeSyncRecord{}, newValidationError("servings_yield must be > 0 and <= 1000", map[string]any{"field": "servings_yield"})
	}
	if len(in.Ingredients) == 0 || len(in.Ingredients) > 100 {
		return RecipeSyncRecord{}, newValidationError("recipe must have between 1 and 100 ingredients", map[string]any{"field": "ingredients"})
	}

	seenFoods := make(map[uuid.UUID]struct{}, len(in.Ingredients))
	ings := make([]RecipeIngredientSyncRecord, 0, len(in.Ingredients))
	for idx, ing := range in.Ingredients {
		if ing.FoodID == uuid.Nil {
			return RecipeSyncRecord{}, newValidationError("ingredient food_id is required", map[string]any{"index": idx})
		}
		if !isFiniteExclusiveMin(ing.AmountG, 100000) {
			return RecipeSyncRecord{}, newValidationError("ingredient amount_g must be > 0 and <= 100000", map[string]any{"index": idx})
		}
		if ing.Position < 0 || ing.Position > math.MaxInt16 {
			return RecipeSyncRecord{}, newValidationError("ingredient position out of range", map[string]any{"index": idx})
		}

		if _, verified := seenFoods[ing.FoodID]; !verified {
			food, found, err := s.repo.GetFoodSyncByID(ctx, ing.FoodID)
			if err != nil {
				return RecipeSyncRecord{}, err
			}
			if !found || food.DeletedAtMs != nil {
				return RecipeSyncRecord{}, newValidationError("referenced food_id was not found", map[string]any{"food_id": ing.FoodID.String()})
			}
			if food.OwnerUserID != nil && *food.OwnerUserID != userID {
				return RecipeSyncRecord{}, ErrForbidden
			}
			seenFoods[ing.FoodID] = struct{}{}
		}

		var ingID uuid.UUID
		if ing.ID != nil {
			if *ing.ID == uuid.Nil {
				return RecipeSyncRecord{}, newValidationError("ingredient id cannot be nil UUID", map[string]any{"index": idx})
			}
			ingID = *ing.ID
		} else {
			genID, err := uuid.NewV7()
			if err != nil {
				return RecipeSyncRecord{}, fmt.Errorf("nutrition.prepareRecipeRecord ingredient uuid: %w", err)
			}
			ingID = genID
		}

		ings = append(ings, RecipeIngredientSyncRecord{
			ID:       ingID,
			FoodID:   ing.FoodID,
			AmountG:  roundTo(ing.AmountG, 3),
			Position: ing.Position,
		})
	}

	return RecipeSyncRecord{
		ID:            recipeID,
		Name:          name,
		ServingsYield: roundTo(in.ServingsYield, 2),
		Ingredients:   ings,
	}, nil
}

func (s *Service) buildRecipeView(ctx context.Context, rec RecipeSyncRecord) (RecipeView, error) {
	rows, err := s.repo.ListActiveRecipeIngredientsWithFood(ctx, rec.ID)
	if err != nil {
		return RecipeView{}, err
	}

	var totalWeight, totalKcal, totalPro, totalCarbs, totalFats float64
	var microAcc microAccumulator
	views := make([]RecipeIngredientView, 0, len(rows))

	for _, row := range rows {
		views = append(views, RecipeIngredientView{
			ID:       row.ID,
			FoodID:   row.FoodID,
			FoodName: row.FoodName,
			AmountG:  row.AmountG,
			Position: row.Position,
		})
		totalWeight += row.AmountG
		if row.BaseAmountG <= 0 {
			continue
		}
		factor := row.AmountG / row.BaseAmountG
		totalKcal += row.Kcal * factor
		totalPro += row.ProteinG * factor
		totalCarbs += row.CarbsG * factor
		totalFats += row.FatsG * factor
		microAcc.addScaled(row.Micronutrients, factor)
	}

	yield := rec.ServingsYield
	if yield <= 0 {
		yield = 1
	}

	return RecipeView{
		ID:             rec.ID,
		Name:           rec.Name,
		ServingsYield:  rec.ServingsYield,
		TotalWeightG:   roundTo(totalWeight, 3),
		KcalPerServing: roundTo(totalKcal/yield, 2),
		ProteinG:       roundTo(totalPro/yield, 3),
		CarbsG:         roundTo(totalCarbs/yield, 3),
		FatsG:          roundTo(totalFats/yield, 3),
		Micronutrients: microAcc.scaled(1.0 / yield),
		Ingredients:    views,
		Version:        rec.Version,
		CreatedAtMs:    rec.CreatedAtMs,
		UpdatedAtMs:    rec.UpdatedAtMs,
		DeletedAtMs:    rec.DeletedAtMs,
	}, nil
}

// -----------------------------------------------------------------------------
// Diary & Daily Summary
// -----------------------------------------------------------------------------

// GetDailyDiary returns diary entries, water logs, and aggregated daily kcal, macros, and micronutrients.
func (s *Service) GetDailyDiary(ctx context.Context, userID uuid.UUID, dateStr string) (DailyDiaryResponse, error) {
	date, normalizedDate, err := parseISODate(dateStr, "date")
	if err != nil {
		return DailyDiaryResponse{}, err
	}

	entries, err := s.repo.ListDiaryEntriesByDate(ctx, userID, date)
	if err != nil {
		return DailyDiaryResponse{}, err
	}
	waterLogs, err := s.repo.ListWaterLogsByDate(ctx, userID, date)
	if err != nil {
		return DailyDiaryResponse{}, err
	}

	var totalKcal, totalPro, totalCarbs, totalFats float64
	var microAcc microAccumulator
	foodCache := make(map[uuid.UUID]FoodSyncRecord)
	recipeCache := make(map[uuid.UUID]RecipeView)

	for _, entry := range entries {
		totalKcal += entry.Kcal
		totalPro += entry.ProteinG
		totalCarbs += entry.CarbsG
		totalFats += entry.FatsG

		if entry.FoodID != nil && *entry.FoodID != uuid.Nil {
			f, ok := foodCache[*entry.FoodID]
			if !ok {
				loaded, found, fErr := s.repo.GetFoodSyncByID(ctx, *entry.FoodID)
				if fErr != nil {
					return DailyDiaryResponse{}, fErr
				}
				if found {
					f = loaded
					foodCache[*entry.FoodID] = f
					ok = true
				}
			}
			if ok && f.BaseAmountG > 0 {
				microAcc.addScaled(f.Micronutrients, entry.QuantityG/f.BaseAmountG)
			}
		} else if entry.RecipeID != nil && *entry.RecipeID != uuid.Nil {
			rv, ok := recipeCache[*entry.RecipeID]
			if !ok {
				rec, _, found, rErr := s.repo.GetRecipeSyncByID(ctx, *entry.RecipeID)
				if rErr != nil {
					return DailyDiaryResponse{}, rErr
				}
				if found {
					built, bErr := s.buildRecipeView(ctx, rec)
					if bErr != nil {
						return DailyDiaryResponse{}, bErr
					}
					rv = built
					recipeCache[*entry.RecipeID] = rv
					ok = true
				}
			}
			if ok {
				factor := resolveRecipeEntryFactor(rv, entry.QuantityG, entry.ServingsCount)
				microAcc.addScaled(rv.Micronutrients, factor)
			}
		}
	}

	var totalWater int64
	for _, wl := range waterLogs {
		totalWater += int64(wl.AmountMl)
	}
	if totalWater < 0 {
		totalWater = 0
	}

	totalMicros := microAcc.scaled(1.0)
	if totalMicros == nil {
		totalMicros = &Micronutrients{}
	}

	return DailyDiaryResponse{
		DiaryDate:           normalizedDate,
		TotalKcal:           roundTo(totalKcal, 2),
		TotalProteinG:       roundTo(totalPro, 3),
		TotalCarbsG:         roundTo(totalCarbs, 3),
		TotalFatsG:          roundTo(totalFats, 3),
		TotalWaterMl:        totalWater,
		TotalMicronutrients: totalMicros,
		Entries:             entries,
		WaterLogs:           waterLogs,
	}, nil
}

// CreateDiaryEntry logs a food or recipe entry into an owned meal slot.
func (s *Service) CreateDiaryEntry(ctx context.Context, userID uuid.UUID, in CreateDiaryEntryInput) (DiaryEntrySyncRecord, error) {
	var entryID uuid.UUID
	if in.ID != nil {
		if *in.ID == uuid.Nil {
			return DiaryEntrySyncRecord{}, newValidationError("id cannot be nil UUID", map[string]any{"field": "id"})
		}
		entryID = *in.ID
	} else {
		genID, err := uuid.NewV7()
		if err != nil {
			return DiaryEntrySyncRecord{}, fmt.Errorf("nutrition.CreateDiaryEntry uuid: %w", err)
		}
		entryID = genID
	}

	if existing, ownerID, found, err := s.repo.GetDiaryEntrySyncByID(ctx, entryID); err != nil {
		return DiaryEntrySyncRecord{}, err
	} else if found && ownerID != userID {
		return DiaryEntrySyncRecord{}, ErrForbidden
	} else if found && existing.DeletedAtMs == nil {
		_ = existing
	}

	rec, err := s.buildDiaryEntryRecord(ctx, userID, entryID, in.DiaryDate, in.MealSlotID, in.FoodID, in.RecipeID, in.QuantityG, in.ServingsCount)
	if err != nil {
		return DiaryEntrySyncRecord{}, err
	}

	now := s.now()
	return s.repo.UpsertDiaryEntrySync(ctx, userID, rec, now, now)
}

// UpdateDiaryEntry updates an owned diary entry, recomputing snapshot and macros when source or quantity changes.
func (s *Service) UpdateDiaryEntry(ctx context.Context, userID, entryID uuid.UUID, in UpdateDiaryEntryInput) (DiaryEntrySyncRecord, error) {
	existing, ownerID, found, err := s.repo.GetDiaryEntrySyncByID(ctx, entryID)
	if err != nil {
		return DiaryEntrySyncRecord{}, err
	}
	if !found || existing.DeletedAtMs != nil {
		return DiaryEntrySyncRecord{}, ErrNotFound
	}
	if ownerID != userID {
		return DiaryEntrySyncRecord{}, ErrForbidden
	}

	diaryDate := existing.DiaryDate
	if in.DiaryDate != nil {
		diaryDate = *in.DiaryDate
	}
	mealSlotID := existing.MealSlotID
	if in.MealSlotID != nil {
		mealSlotID = *in.MealSlotID
	}
	foodID := existing.FoodID
	if in.ClearFoodID {
		foodID = nil
	} else if in.FoodID != nil {
		foodID = in.FoodID
	}
	recipeID := existing.RecipeID
	if in.ClearRecipeID {
		recipeID = nil
	} else if in.RecipeID != nil {
		recipeID = in.RecipeID
	}
	qtyG := existing.QuantityG
	if in.QuantityG != nil {
		qtyG = *in.QuantityG
	}
	servingsCount := existing.ServingsCount
	if in.ClearServingsCount {
		servingsCount = nil
	} else if in.ServingsCount != nil {
		servingsCount = in.ServingsCount
	}

	rec, err := s.buildDiaryEntryRecord(ctx, userID, entryID, diaryDate, mealSlotID, foodID, recipeID, qtyG, servingsCount)
	if err != nil {
		return DiaryEntrySyncRecord{}, err
	}

	createdAt := timeutil.FromUnixMilli(existing.CreatedAtMs)
	return s.repo.UpsertDiaryEntrySync(ctx, userID, rec, createdAt, s.now())
}

// DeleteDiaryEntry soft-deletes a user-owned diary entry.
func (s *Service) DeleteDiaryEntry(ctx context.Context, userID, entryID uuid.UUID) error {
	existing, ownerID, found, err := s.repo.GetDiaryEntrySyncByID(ctx, entryID)
	if err != nil {
		return err
	}
	if !found || existing.DeletedAtMs != nil {
		return ErrNotFound
	}
	if ownerID != userID {
		return ErrForbidden
	}

	_, ok, delErr := s.repo.SoftDeleteDiaryEntrySync(ctx, entryID, userID, s.now())
	if delErr != nil {
		return delErr
	}
	if !ok {
		return ErrNotFound
	}
	return nil
}

func (s *Service) buildDiaryEntryRecord(
	ctx context.Context,
	userID, entryID uuid.UUID,
	diaryDate string,
	mealSlotID uuid.UUID,
	foodID, recipeID *uuid.UUID,
	quantityG float64,
	servingsCount *float64,
) (DiaryEntrySyncRecord, error) {
	_, normalizedDate, err := parseISODate(diaryDate, "diary_date")
	if err != nil {
		return DiaryEntrySyncRecord{}, err
	}
	if mealSlotID == uuid.Nil {
		return DiaryEntrySyncRecord{}, newValidationError("meal_slot_id is required", map[string]any{"field": "meal_slot_id"})
	}
	if s.mealSlots != nil {
		ownsSlot, slotErr := s.mealSlots.OwnsActiveMealSlot(ctx, userID, mealSlotID)
		if slotErr != nil {
			return DiaryEntrySyncRecord{}, slotErr
		}
		if !ownsSlot {
			return DiaryEntrySyncRecord{}, ErrForbidden
		}
	}

	hasFood := foodID != nil && *foodID != uuid.Nil
	hasRecipe := recipeID != nil && *recipeID != uuid.Nil
	if hasFood == hasRecipe {
		return DiaryEntrySyncRecord{}, newValidationError("exactly one of food_id or recipe_id must be provided", nil)
	}
	if !isFiniteExclusiveMin(quantityG, 100000) {
		return DiaryEntrySyncRecord{}, newValidationError("quantity_g must be > 0 and <= 100000", map[string]any{"field": "quantity_g"})
	}
	var cleanServings *float64
	if servingsCount != nil {
		if !isFiniteExclusiveMin(*servingsCount, 1000) {
			return DiaryEntrySyncRecord{}, newValidationError("servings_count must be > 0 and <= 1000", map[string]any{"field": "servings_count"})
		}
		v := roundTo(*servingsCount, 2)
		cleanServings = &v
	}

	var nameSnapshot string
	var kcal, pro, carbs, fats float64

	if hasFood {
		food, found, fErr := s.repo.GetFoodSyncByID(ctx, *foodID)
		if fErr != nil {
			return DiaryEntrySyncRecord{}, fErr
		}
		if !found || food.DeletedAtMs != nil {
			return DiaryEntrySyncRecord{}, newValidationError("referenced food_id was not found", map[string]any{"field": "food_id"})
		}
		if food.OwnerUserID != nil && *food.OwnerUserID != userID {
			return DiaryEntrySyncRecord{}, ErrForbidden
		}
		if food.BaseAmountG <= 0 {
			return DiaryEntrySyncRecord{}, newValidationError("referenced food has invalid base_amount_g", map[string]any{"field": "food_id"})
		}
		factor := quantityG / food.BaseAmountG
		nameSnapshot = food.Name
		kcal = roundTo(food.Kcal*factor, 2)
		pro = roundTo(food.ProteinG*factor, 3)
		carbs = roundTo(food.CarbsG*factor, 3)
		fats = roundTo(food.FatsG*factor, 3)
		recipeID = nil
	} else {
		rec, ownerID, found, rErr := s.repo.GetRecipeSyncByID(ctx, *recipeID)
		if rErr != nil {
			return DiaryEntrySyncRecord{}, rErr
		}
		if !found || rec.DeletedAtMs != nil {
			return DiaryEntrySyncRecord{}, newValidationError("referenced recipe_id was not found", map[string]any{"field": "recipe_id"})
		}
		if ownerID != userID {
			return DiaryEntrySyncRecord{}, ErrForbidden
		}
		rv, bErr := s.buildRecipeView(ctx, rec)
		if bErr != nil {
			return DiaryEntrySyncRecord{}, bErr
		}
		factor := resolveRecipeEntryFactor(rv, quantityG, cleanServings)
		nameSnapshot = rv.Name
		kcal = roundTo(rv.KcalPerServing*factor, 2)
		pro = roundTo(rv.ProteinG*factor, 3)
		carbs = roundTo(rv.CarbsG*factor, 3)
		fats = roundTo(rv.FatsG*factor, 3)
		foodID = nil
	}

	return DiaryEntrySyncRecord{
		ID:               entryID,
		DiaryDate:        normalizedDate,
		MealSlotID:       mealSlotID,
		FoodID:           foodID,
		RecipeID:         recipeID,
		ItemNameSnapshot: nameSnapshot,
		QuantityG:        roundTo(quantityG, 3),
		ServingsCount:    cleanServings,
		Kcal:             kcal,
		ProteinG:         pro,
		CarbsG:           carbs,
		FatsG:            fats,
	}, nil
}

func resolveRecipeEntryFactor(rv RecipeView, quantityG float64, servingsCount *float64) float64 {
	if servingsCount != nil && *servingsCount > 0 {
		return *servingsCount
	}
	if rv.TotalWeightG > 0 && rv.ServingsYield > 0 {
		perServingWeight := rv.TotalWeightG / rv.ServingsYield
		if perServingWeight > 0 {
			return quantityG / perServingWeight
		}
	}
	return quantityG
}

// -----------------------------------------------------------------------------
// Water Logs
// -----------------------------------------------------------------------------

// ListWaterLogs lists active hydration logs and daily total in ml for a calendar date.
func (s *Service) ListWaterLogs(ctx context.Context, userID uuid.UUID, dateStr string) (WaterLogListResponse, error) {
	date, normalizedDate, err := parseISODate(dateStr, "date")
	if err != nil {
		return WaterLogListResponse{}, err
	}
	items, err := s.repo.ListWaterLogsByDate(ctx, userID, date)
	if err != nil {
		return WaterLogListResponse{}, err
	}
	total, err := s.repo.GetDailyWaterTotalMl(ctx, userID, date)
	if err != nil {
		return WaterLogListResponse{}, err
	}
	return WaterLogListResponse{
		DiaryDate:    normalizedDate,
		TotalWaterMl: total,
		Items:        items,
	}, nil
}

// CreateWaterLog records a hydration delta in ml while preventing negative daily hydration totals.
func (s *Service) CreateWaterLog(ctx context.Context, userID uuid.UUID, in CreateWaterLogInput) (WaterLogSyncRecord, error) {
	date, normalizedDate, err := parseISODate(in.DiaryDate, "diary_date")
	if err != nil {
		return WaterLogSyncRecord{}, err
	}
	if err := validateWaterLogRange(in.AmountMl, in.StepUsedMl); err != nil {
		return WaterLogSyncRecord{}, err
	}

	var logID uuid.UUID
	if in.ID != nil {
		if *in.ID == uuid.Nil {
			return WaterLogSyncRecord{}, newValidationError("id cannot be nil UUID", map[string]any{"field": "id"})
		}
		logID = *in.ID
	} else {
		genID, idErr := uuid.NewV7()
		if idErr != nil {
			return WaterLogSyncRecord{}, fmt.Errorf("nutrition.CreateWaterLog uuid: %w", idErr)
		}
		logID = genID
	}

	if _, ownerID, found, getErr := s.repo.GetWaterLogSyncByID(ctx, logID); getErr != nil {
		return WaterLogSyncRecord{}, getErr
	} else if found && ownerID != userID {
		return WaterLogSyncRecord{}, ErrForbidden
	}

	var saved WaterLogSyncRecord
	txErr := s.repo.RunInTx(ctx, func(txCtx context.Context) error {
		curTotal, sumErr := s.repo.GetRawDailyWaterTotalMl(txCtx, userID, date)
		if sumErr != nil {
			return sumErr
		}
		if curTotal+int64(in.AmountMl) < 0 {
			return newValidationError("water delta cannot make daily hydration total negative", map[string]any{"field": "amount_ml"})
		}
		now := s.now()
		var upErr error
		saved, upErr = s.repo.UpsertWaterLogSync(txCtx, userID, WaterLogSyncRecord{
			ID:         logID,
			DiaryDate:  normalizedDate,
			AmountMl:   in.AmountMl,
			StepUsedMl: in.StepUsedMl,
		}, now, now)
		return upErr
	})
	if txErr != nil {
		return WaterLogSyncRecord{}, txErr
	}
	return saved, nil
}

// UpdateWaterLog updates an owned hydration log entry while guarding against negative daily totals.
func (s *Service) UpdateWaterLog(ctx context.Context, userID, logID uuid.UUID, in UpdateWaterLogInput) (WaterLogSyncRecord, error) {
	existing, ownerID, found, err := s.repo.GetWaterLogSyncByID(ctx, logID)
	if err != nil {
		return WaterLogSyncRecord{}, err
	}
	if !found || existing.DeletedAtMs != nil {
		return WaterLogSyncRecord{}, ErrNotFound
	}
	if ownerID != userID {
		return WaterLogSyncRecord{}, ErrForbidden
	}

	diaryDate := existing.DiaryDate
	if in.DiaryDate != nil {
		diaryDate = *in.DiaryDate
	}
	date, normalizedDate, err := parseISODate(diaryDate, "diary_date")
	if err != nil {
		return WaterLogSyncRecord{}, err
	}
	amountMl := existing.AmountMl
	if in.AmountMl != nil {
		amountMl = *in.AmountMl
	}
	stepMl := existing.StepUsedMl
	if in.StepUsedMl != nil {
		stepMl = *in.StepUsedMl
	}
	if err := validateWaterLogRange(amountMl, stepMl); err != nil {
		return WaterLogSyncRecord{}, err
	}

	var saved WaterLogSyncRecord
	txErr := s.repo.RunInTx(ctx, func(txCtx context.Context) error {
		if normalizedDate == existing.DiaryDate {
			curTotal, sumErr := s.repo.GetRawDailyWaterTotalMl(txCtx, userID, date)
			if sumErr != nil {
				return sumErr
			}
			if curTotal-int64(existing.AmountMl)+int64(amountMl) < 0 {
				return newValidationError("water update cannot make daily hydration total negative", map[string]any{"field": "amount_ml"})
			}
		} else {
			oldDate, _, parseErr := parseISODate(existing.DiaryDate, "diary_date")
			if parseErr != nil {
				return parseErr
			}
			oldTotal, oldErr := s.repo.GetRawDailyWaterTotalMl(txCtx, userID, oldDate)
			if oldErr != nil {
				return oldErr
			}
			if oldTotal-int64(existing.AmountMl) < 0 {
				return newValidationError("moving water log would make source date total negative", map[string]any{"field": "diary_date"})
			}
			newTotal, newErr := s.repo.GetRawDailyWaterTotalMl(txCtx, userID, date)
			if newErr != nil {
				return newErr
			}
			if newTotal+int64(amountMl) < 0 {
				return newValidationError("water update cannot make target date total negative", map[string]any{"field": "amount_ml"})
			}
		}

		createdAt := timeutil.FromUnixMilli(existing.CreatedAtMs)
		var upErr error
		saved, upErr = s.repo.UpsertWaterLogSync(txCtx, userID, WaterLogSyncRecord{
			ID:         logID,
			DiaryDate:  normalizedDate,
			AmountMl:   amountMl,
			StepUsedMl: stepMl,
		}, createdAt, s.now())
		return upErr
	})
	if txErr != nil {
		return WaterLogSyncRecord{}, txErr
	}
	return saved, nil
}

// DeleteWaterLog soft-deletes a user-owned water log entry.
func (s *Service) DeleteWaterLog(ctx context.Context, userID, logID uuid.UUID) error {
	existing, ownerID, found, err := s.repo.GetWaterLogSyncByID(ctx, logID)
	if err != nil {
		return err
	}
	if !found || existing.DeletedAtMs != nil {
		return ErrNotFound
	}
	if ownerID != userID {
		return ErrForbidden
	}

	_, ok, delErr := s.repo.SoftDeleteWaterLogSync(ctx, logID, userID, s.now())
	if delErr != nil {
		return delErr
	}
	if !ok {
		return ErrNotFound
	}
	return nil
}

// -----------------------------------------------------------------------------
// Validation & Calculation Helpers (Shared with Sync Adapter)
// -----------------------------------------------------------------------------

func validateCatalogFilter(filter *FoodCatalogFilter, defaultLimit int) error {
	filter.Query = strings.TrimSpace(filter.Query)
	if utf8.RuneCountInString(filter.Query) > 120 {
		return newValidationError("query 'q' must be at most 120 characters", map[string]any{"field": "q"})
	}
	filter.Source = strings.TrimSpace(filter.Source)
	switch filter.Source {
	case "", "all", "system", "community", "openfoodfacts":
	default:
		return newValidationError("invalid source filter", map[string]any{"field": "source"})
	}
	if filter.Limit == 0 {
		filter.Limit = defaultLimit
	}
	if filter.Limit < 1 || filter.Limit > 500 {
		return newValidationError("limit must be between 1 and 500", map[string]any{"field": "limit"})
	}
	if filter.CursorTS.IsZero() {
		filter.CursorTS = time.Unix(0, 0).UTC()
	} else {
		filter.CursorTS = timeutil.TruncateMillisUTC(filter.CursorTS)
	}
	return nil
}

func computeFoodCatalogETag(summary FoodCatalogSummary, filter FoodCatalogFilter) string {
	raw := fmt.Sprintf("cnt=%d|max=%d|q=%s|src=%s|cts=%d|cid=%s|lim=%d",
		summary.TotalCount,
		timeutil.ToUnixMilli(summary.MaxUpdatedAt),
		filter.Query,
		filter.Source,
		timeutil.ToUnixMilli(filter.CursorTS),
		filter.CursorID.String(),
		filter.Limit,
	)
	sum := sha256.Sum256([]byte(raw))
	return `"` + hex.EncodeToString(sum[:16]) + `"`
}

func validateAndNormalizeFood(rec FoodSyncRecord) (FoodSyncRecord, error) {
	name := strings.TrimSpace(rec.Name)
	if n := utf8.RuneCountInString(name); n < 1 || n > 140 {
		return FoodSyncRecord{}, newValidationError("food name must be between 1 and 140 characters", map[string]any{"field": "name"})
	}

	var brand *string
	if rec.Brand != nil {
		b := strings.TrimSpace(*rec.Brand)
		if utf8.RuneCountInString(b) > 100 {
			return FoodSyncRecord{}, newValidationError("brand must be at most 100 characters", map[string]any{"field": "brand"})
		}
		if b != "" {
			brand = &b
		}
	}

	var barcode *string
	if rec.Barcode != nil {
		code := strings.TrimSpace(*rec.Barcode)
		if code != "" {
			if !barcodeRegex.MatchString(code) {
				return FoodSyncRecord{}, newValidationError("invalid barcode format", map[string]any{"field": "barcode"})
			}
			barcode = &code
		}
	}

	if !isFiniteExclusiveMin(rec.BaseAmountG, 10000) {
		return FoodSyncRecord{}, newValidationError("base_amount_g must be > 0 and <= 10000", map[string]any{"field": "base_amount_g"})
	}
	defServing := rec.DefaultServingG
	if defServing == 0 {
		defServing = rec.BaseAmountG
	}
	if !isFiniteExclusiveMin(defServing, 10000) {
		return FoodSyncRecord{}, newValidationError("default_serving_g must be > 0 and <= 10000", map[string]any{"field": "default_serving_g"})
	}

	label := strings.TrimSpace(rec.ServingLabel)
	if label == "" {
		label = "g"
	}
	switch label {
	case "g", "ml", "unit", "serving", "tbsp", "tsp":
	default:
		return FoodSyncRecord{}, newValidationError("invalid serving_label", map[string]any{"field": "serving_label"})
	}

	if !isFiniteRange(rec.Kcal, 100000) {
		return FoodSyncRecord{}, newValidationError("kcal must be between 0 and 100000", map[string]any{"field": "kcal"})
	}
	if !isFiniteRange(rec.ProteinG, 10000) {
		return FoodSyncRecord{}, newValidationError("protein_g must be between 0 and 10000", map[string]any{"field": "protein_g"})
	}
	if !isFiniteRange(rec.CarbsG, 10000) {
		return FoodSyncRecord{}, newValidationError("carbs_g must be between 0 and 10000", map[string]any{"field": "carbs_g"})
	}
	if !isFiniteRange(rec.FatsG, 10000) {
		return FoodSyncRecord{}, newValidationError("fats_g must be between 0 and 10000", map[string]any{"field": "fats_g"})
	}

	cleanMicros, err := validateAndNormalizeMicronutrients(rec.Micronutrients)
	if err != nil {
		return FoodSyncRecord{}, err
	}

	rec.Name = name
	rec.Brand = brand
	rec.Barcode = barcode
	rec.BaseAmountG = roundTo(rec.BaseAmountG, 3)
	rec.DefaultServingG = roundTo(defServing, 3)
	rec.ServingLabel = label
	rec.Kcal = roundTo(rec.Kcal, 2)
	rec.ProteinG = roundTo(rec.ProteinG, 3)
	rec.CarbsG = roundTo(rec.CarbsG, 3)
	rec.FatsG = roundTo(rec.FatsG, 3)
	rec.Micronutrients = cleanMicros
	return rec, nil
}

func validateAndNormalizeMicronutrients(m *Micronutrients) (*Micronutrients, error) {
	if m == nil {
		return &Micronutrients{}, nil
	}
	out := &Micronutrients{}
	fields := []struct {
		name string
		src  *float64
		dst  **float64
		max  float64
	}{
		{"sugars_g", m.SugarsG, &out.SugarsG, 10000},
		{"fiber_g", m.FiberG, &out.FiberG, 10000},
		{"saturated_fat_g", m.SaturatedFatG, &out.SaturatedFatG, 10000},
		{"monounsaturated_fat_g", m.MonounsaturatedFatG, &out.MonounsaturatedFatG, 10000},
		{"polyunsaturated_fat_g", m.PolyunsaturatedFatG, &out.PolyunsaturatedFatG, 10000},
		{"trans_fat_g", m.TransFatG, &out.TransFatG, 10000},
		{"salt_g", m.SaltG, &out.SaltG, 10000},
		{"sodium_mg", m.SodiumMg, &out.SodiumMg, 1000000},
		{"cholesterol_mg", m.CholesterolMg, &out.CholesterolMg, 1000000},
	}
	for _, f := range fields {
		if f.src == nil {
			continue
		}
		if !isFiniteRange(*f.src, f.max) {
			return nil, newValidationError(fmt.Sprintf("%s must be finite and >= 0", f.name), map[string]any{"field": f.name})
		}
		v := roundTo(*f.src, 3)
		*f.dst = &v
	}
	return out, nil
}

func applyMicronutrientsPatch(dst *Micronutrients, patch *MicronutrientsPatch) {
	if patch == nil {
		return
	}
	apply := func(target **float64, val *float64, clear bool) {
		if clear {
			*target = nil
		} else if val != nil {
			v := *val
			*target = &v
		}
	}
	apply(&dst.SugarsG, patch.SugarsG, patch.ClearSugars)
	apply(&dst.FiberG, patch.FiberG, patch.ClearFiber)
	apply(&dst.SaturatedFatG, patch.SaturatedFatG, patch.ClearSaturatedFat)
	apply(&dst.MonounsaturatedFatG, patch.MonounsaturatedFatG, patch.ClearMonounsaturated)
	apply(&dst.PolyunsaturatedFatG, patch.PolyunsaturatedFatG, patch.ClearPolyunsaturated)
	apply(&dst.TransFatG, patch.TransFatG, patch.ClearTransFat)
	apply(&dst.SaltG, patch.SaltG, patch.ClearSalt)
	apply(&dst.SodiumMg, patch.SodiumMg, patch.ClearSodium)
	apply(&dst.CholesterolMg, patch.CholesterolMg, patch.ClearCholesterol)
}

func validateWaterLogRange(amountMl, stepUsedMl int32) error {
	if amountMl == 0 || amountMl < -2000 || amountMl > 5000 {
		return newValidationError("amount_ml must be between -2000 and 5000 and non-zero", map[string]any{"field": "amount_ml"})
	}
	if stepUsedMl < 10 || stepUsedMl > 2000 {
		return newValidationError("step_used_ml must be between 10 and 2000", map[string]any{"field": "step_used_ml"})
	}
	return nil
}

func parseISODate(raw, field string) (time.Time, string, error) {
	trimmed := strings.TrimSpace(raw)
	parsed, err := time.Parse("2006-01-02", trimmed)
	if err != nil {
		return time.Time{}, "", newValidationError(fmt.Sprintf("%s must be YYYY-MM-DD", field), map[string]any{"field": field})
	}
	utc := parsed.UTC()
	return utc, utc.Format("2006-01-02"), nil
}

func isFiniteRange(v, maxVal float64) bool {
	return !math.IsNaN(v) && !math.IsInf(v, 0) && v >= 0 && v <= maxVal
}

func isFiniteExclusiveMin(v, maxVal float64) bool {
	return !math.IsNaN(v) && !math.IsInf(v, 0) && v > 0 && v <= maxVal
}

func computeAutoKcal(proteinG, carbsG, fatsG float64) float64 {
	return roundTo(proteinG*4+carbsG*4+fatsG*9, 2)
}

func roundTo(v float64, decimals int) float64 {
	pow := math.Pow10(decimals)
	return math.Round(v*pow) / pow
}

type microAccumulator struct {
	sugars      float64
	hasSugars   bool
	fiber       float64
	hasFiber    bool
	satFat      float64
	hasSatFat   bool
	monoFat     float64
	hasMonoFat  bool
	polyFat     float64
	hasPolyFat  bool
	transFat    float64
	hasTransFat bool
	salt        float64
	hasSalt     bool
	sodium      float64
	hasSodium   bool
	chol        float64
	hasChol     bool
}

func (a *microAccumulator) addScaled(m *Micronutrients, factor float64) {
	if m == nil || factor <= 0 || math.IsNaN(factor) || math.IsInf(factor, 0) {
		return
	}
	add := func(src *float64, acc *float64, has *bool) {
		if src != nil {
			*acc += *src * factor
			*has = true
		}
	}
	add(m.SugarsG, &a.sugars, &a.hasSugars)
	add(m.FiberG, &a.fiber, &a.hasFiber)
	add(m.SaturatedFatG, &a.satFat, &a.hasSatFat)
	add(m.MonounsaturatedFatG, &a.monoFat, &a.hasMonoFat)
	add(m.PolyunsaturatedFatG, &a.polyFat, &a.hasPolyFat)
	add(m.TransFatG, &a.transFat, &a.hasTransFat)
	add(m.SaltG, &a.salt, &a.hasSalt)
	add(m.SodiumMg, &a.sodium, &a.hasSodium)
	add(m.CholesterolMg, &a.chol, &a.hasChol)
}

func (a *microAccumulator) scaled(factor float64) *Micronutrients {
	if !a.hasSugars && !a.hasFiber && !a.hasSatFat && !a.hasMonoFat && !a.hasPolyFat && !a.hasTransFat && !a.hasSalt && !a.hasSodium && !a.hasChol {
		return nil
	}
	opt := func(val float64, has bool) *float64 {
		if !has {
			return nil
		}
		v := roundTo(val*factor, 3)
		return &v
	}
	return &Micronutrients{
		SugarsG:             opt(a.sugars, a.hasSugars),
		FiberG:              opt(a.fiber, a.hasFiber),
		SaturatedFatG:       opt(a.satFat, a.hasSatFat),
		MonounsaturatedFatG: opt(a.monoFat, a.hasMonoFat),
		PolyunsaturatedFatG: opt(a.polyFat, a.hasPolyFat),
		TransFatG:           opt(a.transFat, a.hasTransFat),
		SaltG:               opt(a.salt, a.hasSalt),
		SodiumMg:            opt(a.sodium, a.hasSodium),
		CholesterolMg:       opt(a.chol, a.hasChol),
	}
}
