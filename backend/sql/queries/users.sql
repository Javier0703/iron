-- name: GetUserByID :one
SELECT id, email, handle, display_name, bio, specialty, avatar_preset, avatar_url,
       birth_date, biological_sex, height_cm, start_weight_kg, goal_weight_kg,
       created_at, updated_at, version
FROM users
WHERE id = sqlc.arg(user_id)
  AND deleted_at IS NULL;

-- name: CheckHandleTaken :one
SELECT EXISTS (
    SELECT 1
    FROM users
    WHERE LOWER(handle) = LOWER(sqlc.arg(handle))
      AND deleted_at IS NULL
) AS is_taken;

-- name: GetUserEntitlementByUserID :one
SELECT id, user_id, plan_tier, max_custom_exercises, max_custom_workouts, valid_until, version
FROM user_entitlements
WHERE user_id = sqlc.arg(user_id)
  AND deleted_at IS NULL;

-- name: ListActiveMealSlotsByUser :many
SELECT id, user_id, slot_index, name, created_at, updated_at, version
FROM user_meal_slots
WHERE user_id = sqlc.arg(user_id)
  AND deleted_at IS NULL
ORDER BY slot_index ASC;

-- name: ListWeightEntriesInRange :many
SELECT id, user_id, weight_kg, logged_date, recorded_at, context_tag, note, external_source,
       created_at, updated_at, version
FROM weight_entries
WHERE user_id = sqlc.arg(user_id)
  AND logged_date >= sqlc.arg(from_date)
  AND logged_date <= sqlc.arg(to_date)
  AND deleted_at IS NULL
ORDER BY logged_date DESC, recorded_at DESC;
