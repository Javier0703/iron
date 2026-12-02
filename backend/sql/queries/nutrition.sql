-- name: GetFoodByBarcode :one
SELECT id, owner_user_id, name, brand, barcode, source, base_amount_g, default_serving_g,
       serving_label, kcal, protein_g, carbs_g, fats_g,
       sugars_g, fiber_g, saturated_fat_g, monounsaturated_fat_g, polyunsaturated_fat_g,
       trans_fat_g, salt_g, sodium_mg, cholesterol_mg,
       created_at, updated_at, deleted_at, version
FROM foods
WHERE barcode = sqlc.arg(barcode)
  AND (owner_user_id IS NULL OR owner_user_id = sqlc.arg(user_id))
  AND deleted_at IS NULL
ORDER BY (owner_user_id IS NOT NULL) DESC, updated_at DESC
LIMIT 1;

-- name: ListDiaryEntriesByDate :many
SELECT id, user_id, diary_date, meal_slot_id, food_id, recipe_id, item_name_snapshot,
       quantity_g, servings_count, kcal, protein_g, carbs_g, fats_g,
       created_at, updated_at, deleted_at, version
FROM diary_entries
WHERE user_id = sqlc.arg(user_id)
  AND diary_date = sqlc.arg(diary_date)
  AND deleted_at IS NULL
ORDER BY created_at ASC, id ASC;

-- name: SumDailyWaterMl :one
SELECT COALESCE(SUM(amount_ml), 0)::BIGINT AS total_water_ml
FROM water_logs
WHERE user_id = sqlc.arg(user_id)
  AND diary_date = sqlc.arg(diary_date)
  AND deleted_at IS NULL;

-- name: GetFoodByID :one
SELECT id, owner_user_id, name, brand, barcode, source, base_amount_g, default_serving_g,
       serving_label, kcal, protein_g, carbs_g, fats_g,
       sugars_g, fiber_g, saturated_fat_g, monounsaturated_fat_g, polyunsaturated_fat_g,
       trans_fat_g, salt_g, sodium_mg, cholesterol_mg,
       created_at, updated_at, deleted_at, version
FROM foods
WHERE id = sqlc.arg(id);

-- name: UpsertFoodSync :one
INSERT INTO foods (
    id, owner_user_id, name, brand, barcode, source, base_amount_g, default_serving_g,
    serving_label, kcal, protein_g, carbs_g, fats_g,
    sugars_g, fiber_g, saturated_fat_g, monounsaturated_fat_g, polyunsaturated_fat_g,
    trans_fat_g, salt_g, sodium_mg, cholesterol_mg,
    created_at, updated_at, deleted_at, version
) VALUES (
    sqlc.arg(id),
    sqlc.arg(owner_user_id),
    sqlc.arg(name),
    sqlc.arg(brand),
    sqlc.arg(barcode),
    sqlc.arg(source),
    sqlc.arg(base_amount_g),
    sqlc.arg(default_serving_g),
    sqlc.arg(serving_label),
    sqlc.arg(kcal),
    sqlc.arg(protein_g),
    sqlc.arg(carbs_g),
    sqlc.arg(fats_g),
    sqlc.arg(sugars_g),
    sqlc.arg(fiber_g),
    sqlc.arg(saturated_fat_g),
    sqlc.arg(monounsaturated_fat_g),
    sqlc.arg(polyunsaturated_fat_g),
    sqlc.arg(trans_fat_g),
    sqlc.arg(salt_g),
    sqlc.arg(sodium_mg),
    sqlc.arg(cholesterol_mg),
    sqlc.arg(created_at),
    sqlc.arg(updated_at),
    NULL,
    1
)
ON CONFLICT (id) DO UPDATE SET
    name = EXCLUDED.name,
    brand = EXCLUDED.brand,
    barcode = EXCLUDED.barcode,
    base_amount_g = EXCLUDED.base_amount_g,
    default_serving_g = EXCLUDED.default_serving_g,
    serving_label = EXCLUDED.serving_label,
    kcal = EXCLUDED.kcal,
    protein_g = EXCLUDED.protein_g,
    carbs_g = EXCLUDED.carbs_g,
    fats_g = EXCLUDED.fats_g,
    sugars_g = EXCLUDED.sugars_g,
    fiber_g = EXCLUDED.fiber_g,
    saturated_fat_g = EXCLUDED.saturated_fat_g,
    monounsaturated_fat_g = EXCLUDED.monounsaturated_fat_g,
    polyunsaturated_fat_g = EXCLUDED.polyunsaturated_fat_g,
    trans_fat_g = EXCLUDED.trans_fat_g,
    salt_g = EXCLUDED.salt_g,
    sodium_mg = EXCLUDED.sodium_mg,
    cholesterol_mg = EXCLUDED.cholesterol_mg,
    updated_at = EXCLUDED.updated_at,
    deleted_at = NULL,
    version = foods.version + 1
WHERE foods.owner_user_id = EXCLUDED.owner_user_id
RETURNING id, owner_user_id, name, brand, barcode, source, base_amount_g, default_serving_g,
          serving_label, kcal, protein_g, carbs_g, fats_g,
          sugars_g, fiber_g, saturated_fat_g, monounsaturated_fat_g, polyunsaturated_fat_g,
          trans_fat_g, salt_g, sodium_mg, cholesterol_mg,
          created_at, updated_at, deleted_at, version;

-- name: SoftDeleteFoodSync :one
UPDATE foods
SET deleted_at = sqlc.arg(deleted_at),
    updated_at = sqlc.arg(updated_at),
    version = version + 1
WHERE id = sqlc.arg(id)
  AND owner_user_id = sqlc.arg(owner_user_id)
RETURNING id, owner_user_id, name, brand, barcode, source, base_amount_g, default_serving_g,
          serving_label, kcal, protein_g, carbs_g, fats_g,
          sugars_g, fiber_g, saturated_fat_g, monounsaturated_fat_g, polyunsaturated_fat_g,
          trans_fat_g, salt_g, sodium_mg, cholesterol_mg,
          created_at, updated_at, deleted_at, version;

-- name: PullUserFoodChanges :many
SELECT id, owner_user_id, name, brand, barcode, source, base_amount_g, default_serving_g,
       serving_label, kcal, protein_g, carbs_g, fats_g,
       sugars_g, fiber_g, saturated_fat_g, monounsaturated_fat_g, polyunsaturated_fat_g,
       trans_fat_g, salt_g, sodium_mg, cholesterol_mg,
       created_at, updated_at, deleted_at, version
FROM foods
WHERE owner_user_id = sqlc.arg(user_id)
  AND (
      updated_at > sqlc.arg(cursor_ts)
      OR (updated_at = sqlc.arg(cursor_ts) AND id > sqlc.arg(cursor_id))
  )
ORDER BY updated_at ASC, id ASC
LIMIT sqlc.arg(lim);

-- name: GetRecipeByID :one
SELECT id, user_id, name, servings_yield, created_at, updated_at, deleted_at, version
FROM recipes
WHERE id = sqlc.arg(id);

-- name: UpsertRecipeSync :one
INSERT INTO recipes (
    id, user_id, name, servings_yield, created_at, updated_at, deleted_at, version
) VALUES (
    sqlc.arg(id),
    sqlc.arg(user_id),
    sqlc.arg(name),
    sqlc.arg(servings_yield),
    sqlc.arg(created_at),
    sqlc.arg(updated_at),
    NULL,
    1
)
ON CONFLICT (id) DO UPDATE SET
    name = EXCLUDED.name,
    servings_yield = EXCLUDED.servings_yield,
    updated_at = EXCLUDED.updated_at,
    deleted_at = NULL,
    version = recipes.version + 1
WHERE recipes.user_id = EXCLUDED.user_id
RETURNING id, user_id, name, servings_yield, created_at, updated_at, deleted_at, version;

-- name: SoftDeleteRecipeSync :one
UPDATE recipes
SET deleted_at = sqlc.arg(deleted_at),
    updated_at = sqlc.arg(updated_at),
    version = version + 1
WHERE id = sqlc.arg(id)
  AND user_id = sqlc.arg(user_id)
RETURNING id, user_id, name, servings_yield, created_at, updated_at, deleted_at, version;

-- name: SoftDeleteRecipeIngredientsByRecipe :exec
UPDATE recipe_ingredients
SET deleted_at = sqlc.arg(deleted_at),
    updated_at = sqlc.arg(updated_at),
    version = version + 1
WHERE recipe_id = sqlc.arg(recipe_id)
  AND deleted_at IS NULL;

-- name: UpsertRecipeIngredientSync :exec
INSERT INTO recipe_ingredients (
    id, recipe_id, food_id, amount_g, position, created_at, updated_at, deleted_at, version
) VALUES (
    sqlc.arg(id),
    sqlc.arg(recipe_id),
    sqlc.arg(food_id),
    sqlc.arg(amount_g),
    sqlc.arg(position),
    sqlc.arg(created_at),
    sqlc.arg(updated_at),
    NULL,
    1
)
ON CONFLICT (id) DO UPDATE SET
    food_id = EXCLUDED.food_id,
    amount_g = EXCLUDED.amount_g,
    position = EXCLUDED.position,
    updated_at = EXCLUDED.updated_at,
    deleted_at = NULL,
    version = recipe_ingredients.version + 1
WHERE recipe_ingredients.recipe_id = EXCLUDED.recipe_id;

-- name: ListActiveRecipeIngredientsByRecipe :many
SELECT id, recipe_id, food_id, amount_g, position, created_at, updated_at, version
FROM recipe_ingredients
WHERE recipe_id = sqlc.arg(recipe_id)
  AND deleted_at IS NULL
ORDER BY position ASC;

-- name: PullRecipeChanges :many
SELECT id, user_id, name, servings_yield, created_at, updated_at, deleted_at, version
FROM recipes
WHERE user_id = sqlc.arg(user_id)
  AND (
      updated_at > sqlc.arg(cursor_ts)
      OR (updated_at = sqlc.arg(cursor_ts) AND id > sqlc.arg(cursor_id))
  )
ORDER BY updated_at ASC, id ASC
LIMIT sqlc.arg(lim);

-- name: GetDiaryEntryByID :one
SELECT id, user_id, diary_date, meal_slot_id, food_id, recipe_id, item_name_snapshot,
       quantity_g, servings_count, kcal, protein_g, carbs_g, fats_g,
       created_at, updated_at, deleted_at, version
FROM diary_entries
WHERE id = sqlc.arg(id);

-- name: UpsertDiaryEntrySync :one
INSERT INTO diary_entries (
    id, user_id, diary_date, meal_slot_id, food_id, recipe_id, item_name_snapshot,
    quantity_g, servings_count, kcal, protein_g, carbs_g, fats_g,
    created_at, updated_at, deleted_at, version
) VALUES (
    sqlc.arg(id),
    sqlc.arg(user_id),
    sqlc.arg(diary_date),
    sqlc.arg(meal_slot_id),
    sqlc.arg(food_id),
    sqlc.arg(recipe_id),
    sqlc.arg(item_name_snapshot),
    sqlc.arg(quantity_g),
    sqlc.arg(servings_count),
    sqlc.arg(kcal),
    sqlc.arg(protein_g),
    sqlc.arg(carbs_g),
    sqlc.arg(fats_g),
    sqlc.arg(created_at),
    sqlc.arg(updated_at),
    NULL,
    1
)
ON CONFLICT (id) DO UPDATE SET
    diary_date = EXCLUDED.diary_date,
    meal_slot_id = EXCLUDED.meal_slot_id,
    food_id = EXCLUDED.food_id,
    recipe_id = EXCLUDED.recipe_id,
    item_name_snapshot = EXCLUDED.item_name_snapshot,
    quantity_g = EXCLUDED.quantity_g,
    servings_count = EXCLUDED.servings_count,
    kcal = EXCLUDED.kcal,
    protein_g = EXCLUDED.protein_g,
    carbs_g = EXCLUDED.carbs_g,
    fats_g = EXCLUDED.fats_g,
    updated_at = EXCLUDED.updated_at,
    deleted_at = NULL,
    version = diary_entries.version + 1
WHERE diary_entries.user_id = EXCLUDED.user_id
RETURNING id, user_id, diary_date, meal_slot_id, food_id, recipe_id, item_name_snapshot,
          quantity_g, servings_count, kcal, protein_g, carbs_g, fats_g,
          created_at, updated_at, deleted_at, version;

-- name: SoftDeleteDiaryEntrySync :one
UPDATE diary_entries
SET deleted_at = sqlc.arg(deleted_at),
    updated_at = sqlc.arg(updated_at),
    version = version + 1
WHERE id = sqlc.arg(id)
  AND user_id = sqlc.arg(user_id)
RETURNING id, user_id, diary_date, meal_slot_id, food_id, recipe_id, item_name_snapshot,
          quantity_g, servings_count, kcal, protein_g, carbs_g, fats_g,
          created_at, updated_at, deleted_at, version;

-- name: PullDiaryEntryChanges :many
SELECT id, user_id, diary_date, meal_slot_id, food_id, recipe_id, item_name_snapshot,
       quantity_g, servings_count, kcal, protein_g, carbs_g, fats_g,
       created_at, updated_at, deleted_at, version
FROM diary_entries
WHERE user_id = sqlc.arg(user_id)
  AND (
      updated_at > sqlc.arg(cursor_ts)
      OR (updated_at = sqlc.arg(cursor_ts) AND id > sqlc.arg(cursor_id))
  )
ORDER BY updated_at ASC, id ASC
LIMIT sqlc.arg(lim);

-- name: GetWaterLogByID :one
SELECT id, user_id, diary_date, amount_ml, step_used_ml, created_at, updated_at, deleted_at, version
FROM water_logs
WHERE id = sqlc.arg(id);

-- name: UpsertWaterLogSync :one
INSERT INTO water_logs (
    id, user_id, diary_date, amount_ml, step_used_ml, created_at, updated_at, deleted_at, version
) VALUES (
    sqlc.arg(id),
    sqlc.arg(user_id),
    sqlc.arg(diary_date),
    sqlc.arg(amount_ml),
    sqlc.arg(step_used_ml),
    sqlc.arg(created_at),
    sqlc.arg(updated_at),
    NULL,
    1
)
ON CONFLICT (id) DO UPDATE SET
    diary_date = EXCLUDED.diary_date,
    amount_ml = EXCLUDED.amount_ml,
    step_used_ml = EXCLUDED.step_used_ml,
    updated_at = EXCLUDED.updated_at,
    deleted_at = NULL,
    version = water_logs.version + 1
WHERE water_logs.user_id = EXCLUDED.user_id
RETURNING id, user_id, diary_date, amount_ml, step_used_ml, created_at, updated_at, deleted_at, version;

-- name: SoftDeleteWaterLogSync :one
UPDATE water_logs
SET deleted_at = sqlc.arg(deleted_at),
    updated_at = sqlc.arg(updated_at),
    version = version + 1
WHERE id = sqlc.arg(id)
  AND user_id = sqlc.arg(user_id)
RETURNING id, user_id, diary_date, amount_ml, step_used_ml, created_at, updated_at, deleted_at, version;

-- name: PullWaterLogChanges :many
SELECT id, user_id, diary_date, amount_ml, step_used_ml, created_at, updated_at, deleted_at, version
FROM water_logs
WHERE user_id = sqlc.arg(user_id)
  AND (
      updated_at > sqlc.arg(cursor_ts)
      OR (updated_at = sqlc.arg(cursor_ts) AND id > sqlc.arg(cursor_id))
  )
ORDER BY updated_at ASC, id ASC
LIMIT sqlc.arg(lim);


-- name: GetFoodCatalogSummary :one
SELECT COUNT(*)::BIGINT AS total_count,
       COALESCE(MAX(updated_at), '1970-01-01T00:00:00Z'::timestamptz)::TIMESTAMPTZ(3) AS max_updated_at
FROM foods
WHERE owner_user_id IS NULL
  AND deleted_at IS NULL
  AND (sqlc.narg(source)::text IS NULL OR source = sqlc.narg(source)::text)
  AND (sqlc.narg(q)::text IS NULL OR name ILIKE '%' || sqlc.narg(q)::text || '%' OR COALESCE(brand, '') ILIKE '%' || sqlc.narg(q)::text || '%');

-- name: ListFoodCatalog :many
SELECT id, owner_user_id, name, brand, barcode, source, base_amount_g, default_serving_g,
       serving_label, kcal, protein_g, carbs_g, fats_g,
       sugars_g, fiber_g, saturated_fat_g, monounsaturated_fat_g, polyunsaturated_fat_g,
       trans_fat_g, salt_g, sodium_mg, cholesterol_mg,
       created_at, updated_at, deleted_at, version
FROM foods
WHERE owner_user_id IS NULL
  AND deleted_at IS NULL
  AND (sqlc.narg(source)::text IS NULL OR source = sqlc.narg(source)::text)
  AND (sqlc.narg(q)::text IS NULL OR name ILIKE '%' || sqlc.narg(q)::text || '%' OR COALESCE(brand, '') ILIKE '%' || sqlc.narg(q)::text || '%')
  AND (
      updated_at > sqlc.arg(cursor_ts)
      OR (updated_at = sqlc.arg(cursor_ts) AND id > sqlc.arg(cursor_id))
  )
ORDER BY updated_at ASC, id ASC
LIMIT sqlc.arg(lim);

-- name: SearchFoodsForUser :many
SELECT id, owner_user_id, name, brand, barcode, source, base_amount_g, default_serving_g,
       serving_label, kcal, protein_g, carbs_g, fats_g,
       sugars_g, fiber_g, saturated_fat_g, monounsaturated_fat_g, polyunsaturated_fat_g,
       trans_fat_g, salt_g, sodium_mg, cholesterol_mg,
       created_at, updated_at, deleted_at, version
FROM foods
WHERE deleted_at IS NULL
  AND (
      (sqlc.arg(scope)::text = 'my_foods' AND owner_user_id = sqlc.arg(user_id))
      OR (sqlc.arg(scope)::text = 'library' AND owner_user_id IS NULL)
      OR (sqlc.arg(scope)::text = 'all' AND (owner_user_id IS NULL OR owner_user_id = sqlc.arg(user_id)))
  )
  AND (
      name ILIKE '%' || sqlc.arg(q)::text || '%'
      OR COALESCE(brand, '') ILIKE '%' || sqlc.arg(q)::text || '%'
      OR barcode = sqlc.arg(q)::text
  )
ORDER BY (owner_user_id IS NOT NULL) DESC,
         (barcode = sqlc.arg(q)::text) DESC,
         GREATEST(similarity(name, sqlc.arg(q)::text), similarity(COALESCE(brand, ''), sqlc.arg(q)::text)) DESC,
         updated_at DESC,
         id DESC
LIMIT sqlc.arg(lim);

-- name: ListUserFoods :many
SELECT id, owner_user_id, name, brand, barcode, source, base_amount_g, default_serving_g,
       serving_label, kcal, protein_g, carbs_g, fats_g,
       sugars_g, fiber_g, saturated_fat_g, monounsaturated_fat_g, polyunsaturated_fat_g,
       trans_fat_g, salt_g, sodium_mg, cholesterol_mg,
       created_at, updated_at, deleted_at, version
FROM foods
WHERE owner_user_id = sqlc.arg(user_id)
  AND deleted_at IS NULL
  AND (sqlc.narg(q)::text IS NULL OR name ILIKE '%' || sqlc.narg(q)::text || '%' OR COALESCE(brand, '') ILIKE '%' || sqlc.narg(q)::text || '%')
ORDER BY updated_at DESC, id DESC
LIMIT sqlc.arg(lim);

-- name: GetFoodByIDForUser :one
SELECT id, owner_user_id, name, brand, barcode, source, base_amount_g, default_serving_g,
       serving_label, kcal, protein_g, carbs_g, fats_g,
       sugars_g, fiber_g, saturated_fat_g, monounsaturated_fat_g, polyunsaturated_fat_g,
       trans_fat_g, salt_g, sodium_mg, cholesterol_mg,
       created_at, updated_at, deleted_at, version
FROM foods
WHERE id = sqlc.arg(id)
  AND (owner_user_id IS NULL OR owner_user_id = sqlc.arg(user_id))
  AND deleted_at IS NULL;

-- name: GetPublicFoodByBarcode :one
SELECT id, owner_user_id, name, brand, barcode, source, base_amount_g, default_serving_g,
       serving_label, kcal, protein_g, carbs_g, fats_g,
       sugars_g, fiber_g, saturated_fat_g, monounsaturated_fat_g, polyunsaturated_fat_g,
       trans_fat_g, salt_g, sodium_mg, cholesterol_mg,
       created_at, updated_at, deleted_at, version
FROM foods
WHERE barcode = sqlc.arg(barcode)
  AND owner_user_id IS NULL
  AND deleted_at IS NULL
LIMIT 1;

-- name: UpsertPublicCatalogFoodByBarcode :one
INSERT INTO foods (
    id, owner_user_id, name, brand, barcode, source, base_amount_g, default_serving_g,
    serving_label, kcal, protein_g, carbs_g, fats_g,
    sugars_g, fiber_g, saturated_fat_g, monounsaturated_fat_g, polyunsaturated_fat_g,
    trans_fat_g, salt_g, sodium_mg, cholesterol_mg,
    created_at, updated_at, deleted_at, version
) VALUES (
    sqlc.arg(id),
    NULL,
    sqlc.arg(name),
    sqlc.arg(brand),
    sqlc.arg(barcode),
    sqlc.arg(source),
    sqlc.arg(base_amount_g),
    sqlc.arg(default_serving_g),
    sqlc.arg(serving_label),
    sqlc.arg(kcal),
    sqlc.arg(protein_g),
    sqlc.arg(carbs_g),
    sqlc.arg(fats_g),
    sqlc.arg(sugars_g),
    sqlc.arg(fiber_g),
    sqlc.arg(saturated_fat_g),
    sqlc.arg(monounsaturated_fat_g),
    sqlc.arg(polyunsaturated_fat_g),
    sqlc.arg(trans_fat_g),
    sqlc.arg(salt_g),
    sqlc.arg(sodium_mg),
    sqlc.arg(cholesterol_mg),
    sqlc.arg(created_at),
    sqlc.arg(updated_at),
    NULL,
    1
)
ON CONFLICT (barcode) WHERE owner_user_id IS NULL AND barcode IS NOT NULL AND deleted_at IS NULL
DO UPDATE SET updated_at = foods.updated_at
RETURNING id, owner_user_id, name, brand, barcode, source, base_amount_g, default_serving_g,
          serving_label, kcal, protein_g, carbs_g, fats_g,
          sugars_g, fiber_g, saturated_fat_g, monounsaturated_fat_g, polyunsaturated_fat_g,
          trans_fat_g, salt_g, sodium_mg, cholesterol_mg,
          created_at, updated_at, deleted_at, version;

-- name: InsertCommunityFood :one
INSERT INTO foods (
    id, owner_user_id, name, brand, barcode, source, base_amount_g, default_serving_g,
    serving_label, kcal, protein_g, carbs_g, fats_g,
    sugars_g, fiber_g, saturated_fat_g, monounsaturated_fat_g, polyunsaturated_fat_g,
    trans_fat_g, salt_g, sodium_mg, cholesterol_mg,
    created_at, updated_at, deleted_at, version
) VALUES (
    sqlc.arg(id),
    NULL,
    sqlc.arg(name),
    sqlc.arg(brand),
    sqlc.arg(barcode),
    'community',
    sqlc.arg(base_amount_g),
    sqlc.arg(default_serving_g),
    sqlc.arg(serving_label),
    sqlc.arg(kcal),
    sqlc.arg(protein_g),
    sqlc.arg(carbs_g),
    sqlc.arg(fats_g),
    sqlc.arg(sugars_g),
    sqlc.arg(fiber_g),
    sqlc.arg(saturated_fat_g),
    sqlc.arg(monounsaturated_fat_g),
    sqlc.arg(polyunsaturated_fat_g),
    sqlc.arg(trans_fat_g),
    sqlc.arg(salt_g),
    sqlc.arg(sodium_mg),
    sqlc.arg(cholesterol_mg),
    sqlc.arg(created_at),
    sqlc.arg(updated_at),
    NULL,
    1
)
RETURNING id, owner_user_id, name, brand, barcode, source, base_amount_g, default_serving_g,
          serving_label, kcal, protein_g, carbs_g, fats_g,
          sugars_g, fiber_g, saturated_fat_g, monounsaturated_fat_g, polyunsaturated_fat_g,
          trans_fat_g, salt_g, sodium_mg, cholesterol_mg,
          created_at, updated_at, deleted_at, version;

-- name: ListActiveRecipesByUser :many
SELECT id, user_id, name, servings_yield, created_at, updated_at, deleted_at, version
FROM recipes
WHERE user_id = sqlc.arg(user_id)
  AND deleted_at IS NULL
  AND (sqlc.narg(q)::text IS NULL OR name ILIKE '%' || sqlc.narg(q)::text || '%')
ORDER BY updated_at DESC, id DESC;

-- name: GetActiveRecipeByIDForUser :one
SELECT id, user_id, name, servings_yield, created_at, updated_at, deleted_at, version
FROM recipes
WHERE id = sqlc.arg(id)
  AND user_id = sqlc.arg(user_id)
  AND deleted_at IS NULL;

-- name: ListActiveRecipeIngredientsWithFood :many
SELECT ri.id, ri.recipe_id, ri.food_id, ri.amount_g, ri.position,
       f.name AS food_name, f.base_amount_g, f.kcal, f.protein_g, f.carbs_g, f.fats_g,
       f.sugars_g, f.fiber_g, f.saturated_fat_g, f.monounsaturated_fat_g, f.polyunsaturated_fat_g,
       f.trans_fat_g, f.salt_g, f.sodium_mg, f.cholesterol_mg
FROM recipe_ingredients ri
JOIN foods f ON f.id = ri.food_id
WHERE ri.recipe_id = sqlc.arg(recipe_id)
  AND ri.deleted_at IS NULL
ORDER BY ri.position ASC, ri.id ASC;

-- name: GetActiveDiaryEntryByIDForUser :one
SELECT id, user_id, diary_date, meal_slot_id, food_id, recipe_id, item_name_snapshot,
       quantity_g, servings_count, kcal, protein_g, carbs_g, fats_g,
       created_at, updated_at, deleted_at, version
FROM diary_entries
WHERE id = sqlc.arg(id)
  AND user_id = sqlc.arg(user_id)
  AND deleted_at IS NULL;

-- name: ListWaterLogsByDate :many
SELECT id, user_id, diary_date, amount_ml, step_used_ml, created_at, updated_at, deleted_at, version
FROM water_logs
WHERE user_id = sqlc.arg(user_id)
  AND diary_date = sqlc.arg(diary_date)
  AND deleted_at IS NULL
ORDER BY created_at ASC, id ASC;

-- name: GetActiveWaterLogByIDForUser :one
SELECT id, user_id, diary_date, amount_ml, step_used_ml, created_at, updated_at, deleted_at, version
FROM water_logs
WHERE id = sqlc.arg(id)
  AND user_id = sqlc.arg(user_id)
  AND deleted_at IS NULL;
