-- name: GetUserByID :one
SELECT id, email, handle, display_name, bio, specialty, avatar_preset, avatar_url,
       birth_date, biological_sex, height_cm, start_weight_kg, goal_weight_kg,
       created_at, updated_at, version
FROM users
WHERE id = sqlc.arg(user_id)
  AND deleted_at IS NULL;

-- name: GetUserByIDIncludeDeleted :one
SELECT id, email, handle, display_name, bio, specialty, avatar_preset, avatar_url,
       birth_date, biological_sex, height_cm, start_weight_kg, goal_weight_kg,
       created_at, updated_at, deleted_at, version
FROM users
WHERE id = sqlc.arg(user_id);

-- name: GetUserByEmail :one
SELECT id, email, handle, display_name, bio, specialty, avatar_preset, avatar_url,
       birth_date, biological_sex, height_cm, start_weight_kg, goal_weight_kg,
       created_at, updated_at, version
FROM users
WHERE LOWER(email) = LOWER(sqlc.arg(email))
  AND deleted_at IS NULL;

-- name: InsertUser :one
INSERT INTO users (
    id, email, handle, display_name, bio, specialty, avatar_preset, avatar_url,
    birth_date, biological_sex, height_cm, start_weight_kg, goal_weight_kg,
    created_at, updated_at, deleted_at, version
) VALUES (
    sqlc.arg(id),
    sqlc.arg(email),
    sqlc.arg(handle),
    sqlc.arg(display_name),
    sqlc.arg(bio),
    sqlc.arg(specialty),
    sqlc.arg(avatar_preset),
    sqlc.arg(avatar_url),
    sqlc.arg(birth_date),
    sqlc.arg(biological_sex),
    sqlc.arg(height_cm),
    sqlc.arg(start_weight_kg),
    sqlc.arg(goal_weight_kg),
    sqlc.arg(now_ts),
    sqlc.arg(now_ts),
    NULL,
    1
)
RETURNING id, email, handle, display_name, bio, specialty, avatar_preset, avatar_url,
          birth_date, biological_sex, height_cm, start_weight_kg, goal_weight_kg,
          created_at, updated_at, version;

-- name: UpdateUserProfile :one
UPDATE users
SET handle = sqlc.arg(handle),
    display_name = sqlc.arg(display_name),
    bio = sqlc.arg(bio),
    specialty = sqlc.arg(specialty),
    avatar_preset = sqlc.arg(avatar_preset),
    birth_date = sqlc.arg(birth_date),
    biological_sex = sqlc.arg(biological_sex),
    height_cm = sqlc.arg(height_cm),
    start_weight_kg = sqlc.arg(start_weight_kg),
    goal_weight_kg = sqlc.arg(goal_weight_kg),
    updated_at = sqlc.arg(updated_at),
    version = version + 1
WHERE id = sqlc.arg(user_id)
  AND deleted_at IS NULL
RETURNING id, email, handle, display_name, bio, specialty, avatar_preset, avatar_url,
          birth_date, biological_sex, height_cm, start_weight_kg, goal_weight_kg,
          created_at, updated_at, version;

-- name: UpdateUserHandle :one
UPDATE users
SET handle = sqlc.arg(handle),
    updated_at = sqlc.arg(updated_at),
    version = version + 1
WHERE id = sqlc.arg(user_id)
  AND deleted_at IS NULL
RETURNING id, email, handle, display_name, bio, specialty, avatar_preset, avatar_url,
          birth_date, biological_sex, height_cm, start_weight_kg, goal_weight_kg,
          created_at, updated_at, version;

-- name: UpdateUserProfileSync :one
UPDATE users
SET handle = sqlc.arg(handle),
    display_name = sqlc.arg(display_name),
    bio = sqlc.arg(bio),
    specialty = sqlc.arg(specialty),
    avatar_preset = sqlc.arg(avatar_preset),
    birth_date = sqlc.arg(birth_date),
    biological_sex = sqlc.arg(biological_sex),
    height_cm = sqlc.arg(height_cm),
    start_weight_kg = sqlc.arg(start_weight_kg),
    goal_weight_kg = sqlc.arg(goal_weight_kg),
    updated_at = sqlc.arg(updated_at),
    version = version + 1
WHERE id = sqlc.arg(user_id)
  AND deleted_at IS NULL
RETURNING id, email, handle, display_name, bio, specialty, avatar_preset, avatar_url,
          birth_date, biological_sex, height_cm, start_weight_kg, goal_weight_kg,
          created_at, updated_at, deleted_at, version;

-- name: PullUserProfileChanges :many
SELECT id, email, handle, display_name, bio, specialty, avatar_preset, avatar_url,
       birth_date, biological_sex, height_cm, start_weight_kg, goal_weight_kg,
       created_at, updated_at, deleted_at, version
FROM users
WHERE id = sqlc.arg(user_id)
  AND (
      updated_at > sqlc.arg(cursor_ts)
      OR (updated_at = sqlc.arg(cursor_ts) AND id > sqlc.arg(cursor_id))
  )
ORDER BY updated_at ASC, id ASC
LIMIT sqlc.arg(lim);

-- name: CheckHandleTaken :one
SELECT EXISTS (
    SELECT 1
    FROM users
    WHERE LOWER(handle) = LOWER(sqlc.arg(handle))
      AND deleted_at IS NULL
) AS is_taken;

-- name: CheckHandleTakenByOther :one
SELECT EXISTS (
    SELECT 1
    FROM users
    WHERE LOWER(handle) = LOWER(sqlc.arg(handle))
      AND id <> sqlc.arg(user_id)
      AND deleted_at IS NULL
) AS is_taken;

-- name: GetUserEntitlementByUserID :one
SELECT id, user_id, plan_tier, max_custom_exercises, max_custom_workouts, valid_until, version
FROM user_entitlements
WHERE user_id = sqlc.arg(user_id)
  AND deleted_at IS NULL;

-- name: InsertUserEntitlement :one
INSERT INTO user_entitlements (
    id, user_id, plan_tier, max_custom_exercises, max_custom_workouts, provider,
    external_customer_id, valid_until, created_at, updated_at, deleted_at, version
) VALUES (
    sqlc.arg(id),
    sqlc.arg(user_id),
    sqlc.arg(plan_tier),
    sqlc.arg(max_custom_exercises),
    sqlc.arg(max_custom_workouts),
    sqlc.arg(provider),
    NULL,
    sqlc.arg(valid_until),
    sqlc.arg(now_ts),
    sqlc.arg(now_ts),
    NULL,
    1
)
RETURNING id, user_id, plan_tier, max_custom_exercises, max_custom_workouts, valid_until, version;

-- name: GetUserPreferencesByUserID :one
SELECT id, user_id, weight_unit, height_unit, food_unit, energy_unit, water_unit,
       time_format, week_start, decimal_separator, default_water_step_ml,
       meal_reminder_enabled, meal_reminder_time, water_reminder_enabled, health_sync_enabled,
       created_at, updated_at, deleted_at, version
FROM user_preferences
WHERE user_id = sqlc.arg(user_id)
  AND deleted_at IS NULL;

-- name: GetUserPreferencesByID :one
SELECT id, user_id, weight_unit, height_unit, food_unit, energy_unit, water_unit,
       time_format, week_start, decimal_separator, default_water_step_ml,
       meal_reminder_enabled, meal_reminder_time, water_reminder_enabled, health_sync_enabled,
       created_at, updated_at, deleted_at, version
FROM user_preferences
WHERE id = sqlc.arg(id);

-- name: InsertUserPreferences :one
INSERT INTO user_preferences (
    id, user_id, weight_unit, height_unit, food_unit, energy_unit, water_unit,
    time_format, week_start, decimal_separator, default_water_step_ml,
    meal_reminder_enabled, meal_reminder_time, water_reminder_enabled, health_sync_enabled,
    created_at, updated_at, deleted_at, version
) VALUES (
    sqlc.arg(id),
    sqlc.arg(user_id),
    sqlc.arg(weight_unit),
    sqlc.arg(height_unit),
    sqlc.arg(food_unit),
    sqlc.arg(energy_unit),
    sqlc.arg(water_unit),
    sqlc.arg(time_format),
    sqlc.arg(week_start),
    sqlc.arg(decimal_separator),
    sqlc.arg(default_water_step_ml),
    sqlc.arg(meal_reminder_enabled),
    sqlc.arg(meal_reminder_time),
    sqlc.arg(water_reminder_enabled),
    sqlc.arg(health_sync_enabled),
    sqlc.arg(now_ts),
    sqlc.arg(now_ts),
    NULL,
    1
)
RETURNING id, user_id, weight_unit, height_unit, food_unit, energy_unit, water_unit,
          time_format, week_start, decimal_separator, default_water_step_ml,
          meal_reminder_enabled, meal_reminder_time, water_reminder_enabled, health_sync_enabled,
          created_at, updated_at, deleted_at, version;

-- name: UpsertUserPreferencesByUser :one
INSERT INTO user_preferences (
    id, user_id, weight_unit, height_unit, food_unit, energy_unit, water_unit,
    time_format, week_start, decimal_separator, default_water_step_ml,
    meal_reminder_enabled, meal_reminder_time, water_reminder_enabled, health_sync_enabled,
    created_at, updated_at, deleted_at, version
) VALUES (
    sqlc.arg(id),
    sqlc.arg(user_id),
    sqlc.arg(weight_unit),
    sqlc.arg(height_unit),
    sqlc.arg(food_unit),
    sqlc.arg(energy_unit),
    sqlc.arg(water_unit),
    sqlc.arg(time_format),
    sqlc.arg(week_start),
    sqlc.arg(decimal_separator),
    sqlc.arg(default_water_step_ml),
    sqlc.arg(meal_reminder_enabled),
    sqlc.arg(meal_reminder_time),
    sqlc.arg(water_reminder_enabled),
    sqlc.arg(health_sync_enabled),
    sqlc.arg(updated_at),
    sqlc.arg(updated_at),
    NULL,
    1
)
ON CONFLICT (user_id) DO UPDATE SET
    weight_unit = EXCLUDED.weight_unit,
    height_unit = EXCLUDED.height_unit,
    food_unit = EXCLUDED.food_unit,
    energy_unit = EXCLUDED.energy_unit,
    water_unit = EXCLUDED.water_unit,
    time_format = EXCLUDED.time_format,
    week_start = EXCLUDED.week_start,
    decimal_separator = EXCLUDED.decimal_separator,
    default_water_step_ml = EXCLUDED.default_water_step_ml,
    meal_reminder_enabled = EXCLUDED.meal_reminder_enabled,
    meal_reminder_time = EXCLUDED.meal_reminder_time,
    water_reminder_enabled = EXCLUDED.water_reminder_enabled,
    health_sync_enabled = EXCLUDED.health_sync_enabled,
    updated_at = EXCLUDED.updated_at,
    deleted_at = NULL,
    version = user_preferences.version + 1
RETURNING id, user_id, weight_unit, height_unit, food_unit, energy_unit, water_unit,
          time_format, week_start, decimal_separator, default_water_step_ml,
          meal_reminder_enabled, meal_reminder_time, water_reminder_enabled, health_sync_enabled,
          created_at, updated_at, deleted_at, version;

-- name: SoftDeleteUserPreferencesSync :execrows
UPDATE user_preferences
SET deleted_at = sqlc.arg(deleted_at),
    updated_at = sqlc.arg(updated_at),
    version = version + 1
WHERE id = sqlc.arg(id)
  AND user_id = sqlc.arg(user_id);

-- name: PullUserPreferencesChanges :many
SELECT id, user_id, weight_unit, height_unit, food_unit, energy_unit, water_unit,
       time_format, week_start, decimal_separator, default_water_step_ml,
       meal_reminder_enabled, meal_reminder_time, water_reminder_enabled, health_sync_enabled,
       created_at, updated_at, deleted_at, version
FROM user_preferences
WHERE user_id = sqlc.arg(user_id)
  AND (
      updated_at > sqlc.arg(cursor_ts)
      OR (updated_at = sqlc.arg(cursor_ts) AND id > sqlc.arg(cursor_id))
  )
ORDER BY updated_at ASC, id ASC
LIMIT sqlc.arg(lim);

-- name: ListActiveMealSlotsByUser :many
SELECT id, user_id, slot_index, name, created_at, updated_at, version
FROM user_meal_slots
WHERE user_id = sqlc.arg(user_id)
  AND deleted_at IS NULL
ORDER BY slot_index ASC;

-- name: GetMealSlotByID :one
SELECT id, user_id, slot_index, name, created_at, updated_at, deleted_at, version
FROM user_meal_slots
WHERE id = sqlc.arg(id);

-- name: GetActiveMealSlotByIDAndUser :one
SELECT id, user_id, slot_index, name, created_at, updated_at, version
FROM user_meal_slots
WHERE id = sqlc.arg(id)
  AND user_id = sqlc.arg(user_id)
  AND deleted_at IS NULL;

-- name: SoftDeleteAllActiveMealSlotsByUser :exec
UPDATE user_meal_slots
SET deleted_at = sqlc.arg(deleted_at),
    updated_at = sqlc.arg(deleted_at),
    version = version + 1
WHERE user_id = sqlc.arg(user_id)
  AND deleted_at IS NULL;

-- name: UpsertMealSlotForReplace :execrows
INSERT INTO user_meal_slots (
    id, user_id, slot_index, name, created_at, updated_at, deleted_at, version
) VALUES (
    sqlc.arg(id),
    sqlc.arg(user_id),
    sqlc.arg(slot_index),
    sqlc.arg(name),
    sqlc.arg(updated_at),
    sqlc.arg(updated_at),
    NULL,
    1
)
ON CONFLICT (id) DO UPDATE SET
    slot_index = EXCLUDED.slot_index,
    name = EXCLUDED.name,
    updated_at = EXCLUDED.updated_at,
    deleted_at = NULL,
    version = user_meal_slots.version + 1
WHERE user_meal_slots.user_id = EXCLUDED.user_id;

-- name: UpsertMealSlotSync :one
INSERT INTO user_meal_slots (
    id, user_id, slot_index, name, created_at, updated_at, deleted_at, version
) VALUES (
    sqlc.arg(id),
    sqlc.arg(user_id),
    sqlc.arg(slot_index),
    sqlc.arg(name),
    sqlc.arg(created_at),
    sqlc.arg(updated_at),
    NULL,
    1
)
ON CONFLICT (id) DO UPDATE SET
    slot_index = EXCLUDED.slot_index,
    name = EXCLUDED.name,
    updated_at = EXCLUDED.updated_at,
    deleted_at = NULL,
    version = user_meal_slots.version + 1
WHERE user_meal_slots.user_id = EXCLUDED.user_id
RETURNING id, user_id, slot_index, name, created_at, updated_at, deleted_at, version;

-- name: SoftDeleteMealSlotSync :execrows
UPDATE user_meal_slots
SET deleted_at = sqlc.arg(deleted_at),
    updated_at = sqlc.arg(updated_at),
    version = version + 1
WHERE id = sqlc.arg(id)
  AND user_id = sqlc.arg(user_id);

-- name: PullMealSlotChanges :many
SELECT id, user_id, slot_index, name, created_at, updated_at, deleted_at, version
FROM user_meal_slots
WHERE user_id = sqlc.arg(user_id)
  AND (
      updated_at > sqlc.arg(cursor_ts)
      OR (updated_at = sqlc.arg(cursor_ts) AND id > sqlc.arg(cursor_id))
  )
ORDER BY updated_at ASC, id ASC
LIMIT sqlc.arg(lim);

-- name: GetNutritionGoalsByUserID :one
SELECT id, user_id, target_kcal, maintenance_kcal, diet_type, protein_pct, carbs_pct, fats_pct,
       locked_macro, exercise_days_per_week, goal_delta_pct, water_goal_ml,
       created_at, updated_at, deleted_at, version
FROM nutrition_goals
WHERE user_id = sqlc.arg(user_id)
  AND deleted_at IS NULL;

-- name: GetNutritionGoalByID :one
SELECT id, user_id, target_kcal, maintenance_kcal, diet_type, protein_pct, carbs_pct, fats_pct,
       locked_macro, exercise_days_per_week, goal_delta_pct, water_goal_ml,
       created_at, updated_at, deleted_at, version
FROM nutrition_goals
WHERE id = sqlc.arg(id);

-- name: UpsertNutritionGoalsByUser :one
INSERT INTO nutrition_goals (
    id, user_id, target_kcal, maintenance_kcal, diet_type, protein_pct, carbs_pct, fats_pct,
    locked_macro, exercise_days_per_week, goal_delta_pct, water_goal_ml,
    created_at, updated_at, deleted_at, version
) VALUES (
    sqlc.arg(id),
    sqlc.arg(user_id),
    sqlc.arg(target_kcal),
    sqlc.arg(maintenance_kcal),
    sqlc.arg(diet_type),
    sqlc.arg(protein_pct),
    sqlc.arg(carbs_pct),
    sqlc.arg(fats_pct),
    sqlc.arg(locked_macro),
    sqlc.arg(exercise_days_per_week),
    sqlc.arg(goal_delta_pct),
    sqlc.arg(water_goal_ml),
    sqlc.arg(updated_at),
    sqlc.arg(updated_at),
    NULL,
    1
)
ON CONFLICT (user_id) DO UPDATE SET
    target_kcal = EXCLUDED.target_kcal,
    maintenance_kcal = EXCLUDED.maintenance_kcal,
    diet_type = EXCLUDED.diet_type,
    protein_pct = EXCLUDED.protein_pct,
    carbs_pct = EXCLUDED.carbs_pct,
    fats_pct = EXCLUDED.fats_pct,
    locked_macro = EXCLUDED.locked_macro,
    exercise_days_per_week = EXCLUDED.exercise_days_per_week,
    goal_delta_pct = EXCLUDED.goal_delta_pct,
    water_goal_ml = EXCLUDED.water_goal_ml,
    updated_at = EXCLUDED.updated_at,
    deleted_at = NULL,
    version = nutrition_goals.version + 1
RETURNING id, user_id, target_kcal, maintenance_kcal, diet_type, protein_pct, carbs_pct, fats_pct,
          locked_macro, exercise_days_per_week, goal_delta_pct, water_goal_ml,
          created_at, updated_at, deleted_at, version;

-- name: SoftDeleteNutritionGoalSync :execrows
UPDATE nutrition_goals
SET deleted_at = sqlc.arg(deleted_at),
    updated_at = sqlc.arg(updated_at),
    version = version + 1
WHERE id = sqlc.arg(id)
  AND user_id = sqlc.arg(user_id);

-- name: PullNutritionGoalChanges :many
SELECT id, user_id, target_kcal, maintenance_kcal, diet_type, protein_pct, carbs_pct, fats_pct,
       locked_macro, exercise_days_per_week, goal_delta_pct, water_goal_ml,
       created_at, updated_at, deleted_at, version
FROM nutrition_goals
WHERE user_id = sqlc.arg(user_id)
  AND (
      updated_at > sqlc.arg(cursor_ts)
      OR (updated_at = sqlc.arg(cursor_ts) AND id > sqlc.arg(cursor_id))
  )
ORDER BY updated_at ASC, id ASC
LIMIT sqlc.arg(lim);

-- name: ListWeightEntriesInRange :many
SELECT id, user_id, weight_kg, logged_date, recorded_at, context_tag, note, external_source,
       created_at, updated_at, version
FROM weight_entries
WHERE user_id = sqlc.arg(user_id)
  AND logged_date >= sqlc.arg(from_date)
  AND logged_date <= sqlc.arg(to_date)
  AND deleted_at IS NULL
ORDER BY logged_date DESC, recorded_at DESC;

-- name: GetLatestWeightEntryByUser :one
SELECT id, user_id, weight_kg, logged_date, recorded_at, context_tag, note, external_source,
       created_at, updated_at, version
FROM weight_entries
WHERE user_id = sqlc.arg(user_id)
  AND deleted_at IS NULL
ORDER BY logged_date DESC, recorded_at DESC
LIMIT 1;

-- name: GetWeightEntryByID :one
SELECT id, user_id, weight_kg, logged_date, recorded_at, context_tag, note, external_source,
       created_at, updated_at, deleted_at, version
FROM weight_entries
WHERE id = sqlc.arg(id);

-- name: InsertWeightEntry :one
INSERT INTO weight_entries (
    id, user_id, weight_kg, logged_date, recorded_at, context_tag, note, external_source,
    created_at, updated_at, deleted_at, version
) VALUES (
    sqlc.arg(id),
    sqlc.arg(user_id),
    sqlc.arg(weight_kg),
    sqlc.arg(logged_date),
    sqlc.arg(recorded_at),
    sqlc.arg(context_tag),
    sqlc.arg(note),
    sqlc.arg(external_source),
    sqlc.arg(now_ts),
    sqlc.arg(now_ts),
    NULL,
    1
)
RETURNING id, user_id, weight_kg, logged_date, recorded_at, context_tag, note, external_source,
          created_at, updated_at, version;

-- name: UpdateWeightEntry :one
UPDATE weight_entries
SET weight_kg = sqlc.arg(weight_kg),
    logged_date = sqlc.arg(logged_date),
    recorded_at = sqlc.arg(recorded_at),
    context_tag = sqlc.arg(context_tag),
    note = sqlc.arg(note),
    updated_at = sqlc.arg(updated_at),
    version = version + 1
WHERE id = sqlc.arg(id)
  AND user_id = sqlc.arg(user_id)
  AND deleted_at IS NULL
RETURNING id, user_id, weight_kg, logged_date, recorded_at, context_tag, note, external_source,
          created_at, updated_at, version;

-- name: SoftDeleteWeightEntry :execrows
UPDATE weight_entries
SET deleted_at = sqlc.arg(deleted_at),
    updated_at = sqlc.arg(updated_at),
    version = version + 1
WHERE id = sqlc.arg(id)
  AND user_id = sqlc.arg(user_id)
  AND deleted_at IS NULL;

-- name: UpsertWeightEntrySync :one
INSERT INTO weight_entries (
    id, user_id, weight_kg, logged_date, recorded_at, context_tag, note, external_source,
    created_at, updated_at, deleted_at, version
) VALUES (
    sqlc.arg(id),
    sqlc.arg(user_id),
    sqlc.arg(weight_kg),
    sqlc.arg(logged_date),
    sqlc.arg(recorded_at),
    sqlc.arg(context_tag),
    sqlc.arg(note),
    sqlc.arg(external_source),
    sqlc.arg(created_at),
    sqlc.arg(updated_at),
    NULL,
    1
)
ON CONFLICT (id) DO UPDATE SET
    weight_kg = EXCLUDED.weight_kg,
    logged_date = EXCLUDED.logged_date,
    recorded_at = EXCLUDED.recorded_at,
    context_tag = EXCLUDED.context_tag,
    note = EXCLUDED.note,
    external_source = EXCLUDED.external_source,
    updated_at = EXCLUDED.updated_at,
    deleted_at = NULL,
    version = weight_entries.version + 1
WHERE weight_entries.user_id = EXCLUDED.user_id
RETURNING id, user_id, weight_kg, logged_date, recorded_at, context_tag, note, external_source,
          created_at, updated_at, deleted_at, version;

-- name: SoftDeleteWeightEntrySync :one
UPDATE weight_entries
SET deleted_at = sqlc.arg(deleted_at),
    updated_at = sqlc.arg(updated_at),
    version = version + 1
WHERE id = sqlc.arg(id)
  AND user_id = sqlc.arg(user_id)
RETURNING id, user_id, weight_kg, logged_date, recorded_at, context_tag, note, external_source,
          created_at, updated_at, deleted_at, version;

-- name: PullWeightEntryChanges :many
SELECT id, user_id, weight_kg, logged_date, recorded_at, context_tag, note, external_source,
       created_at, updated_at, deleted_at, version
FROM weight_entries
WHERE user_id = sqlc.arg(user_id)
  AND (
      updated_at > sqlc.arg(cursor_ts)
      OR (updated_at = sqlc.arg(cursor_ts) AND id > sqlc.arg(cursor_id))
  )
ORDER BY updated_at ASC, id ASC
LIMIT sqlc.arg(lim);
