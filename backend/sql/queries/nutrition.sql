-- name: GetFoodByBarcode :one
SELECT id, owner_user_id, name, brand, barcode, source, base_amount_g, default_serving_g,
       serving_label, kcal, protein_g, carbs_g, fats_g,
       sugars_g, fiber_g, saturated_fat_g, monounsaturated_fat_g, polyunsaturated_fat_g,
       trans_fat_g, salt_g, sodium_mg, cholesterol_mg,
       created_at, updated_at, version
FROM foods
WHERE barcode = sqlc.arg(barcode)
  AND (owner_user_id IS NULL OR owner_user_id = sqlc.arg(user_id))
  AND deleted_at IS NULL
ORDER BY (owner_user_id IS NOT NULL) DESC, updated_at DESC
LIMIT 1;

-- name: ListDiaryEntriesByDate :many
SELECT id, user_id, diary_date, meal_slot_id, food_id, recipe_id, item_name_snapshot,
       quantity_g, servings_count, kcal, protein_g, carbs_g, fats_g,
       created_at, updated_at, version
FROM diary_entries
WHERE user_id = sqlc.arg(user_id)
  AND diary_date = sqlc.arg(diary_date)
  AND deleted_at IS NULL
ORDER BY created_at ASC;

-- name: SumDailyWaterMl :one
SELECT COALESCE(SUM(amount_ml), 0)::BIGINT AS total_water_ml
FROM water_logs
WHERE user_id = sqlc.arg(user_id)
  AND diary_date = sqlc.arg(diary_date)
  AND deleted_at IS NULL;
