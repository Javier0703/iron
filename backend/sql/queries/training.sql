-- name: CountActiveUserCustomExercises :one
SELECT COUNT(*)::BIGINT
FROM exercises
WHERE owner_user_id = sqlc.arg(user_id)
  AND source = 'user'
  AND deleted_at IS NULL;

-- name: CountActiveUserWorkoutTemplates :one
SELECT COUNT(*)::BIGINT
FROM workout_templates
WHERE user_id = sqlc.arg(user_id)
  AND deleted_at IS NULL;

-- name: ListCompletedSessionsInRange :many
SELECT id, user_id, title, mode, status, started_at, ended_at, duration_sec,
       total_volume_kg, estimated_kcal, pr_count, created_at, updated_at, version
FROM workout_sessions
WHERE user_id = sqlc.arg(user_id)
  AND status = 'completed'
  AND started_at >= sqlc.arg(from_ts)
  AND started_at <= sqlc.arg(to_ts)
  AND deleted_at IS NULL
ORDER BY started_at DESC;

-- name: UpsertWgerExercise :execrows
INSERT INTO exercises (
    id, owner_user_id, wger_id, name, name_es, name_en, category, source,
    equipment, primary_muscle, secondary_muscles, front_anatomy_zones, back_anatomy_zones,
    tracking_type, notes, cached_image_path, visual_refs,
    created_at, updated_at, deleted_at, version
) VALUES (
    sqlc.arg(id),
    NULL,
    sqlc.arg(wger_id),
    sqlc.arg(name),
    sqlc.arg(name_es),
    sqlc.arg(name_en),
    sqlc.arg(category),
    'wger',
    sqlc.arg(equipment),
    sqlc.arg(primary_muscle),
    sqlc.arg(secondary_muscles),
    sqlc.arg(front_anatomy_zones),
    sqlc.arg(back_anatomy_zones),
    sqlc.arg(tracking_type),
    sqlc.arg(notes),
    sqlc.arg(cached_image_path),
    sqlc.arg(visual_refs),
    sqlc.arg(now_ts),
    sqlc.arg(now_ts),
    NULL,
    1
)
ON CONFLICT (wger_id) DO UPDATE SET
    name = EXCLUDED.name,
    name_es = EXCLUDED.name_es,
    name_en = EXCLUDED.name_en,
    category = EXCLUDED.category,
    equipment = EXCLUDED.equipment,
    primary_muscle = EXCLUDED.primary_muscle,
    secondary_muscles = EXCLUDED.secondary_muscles,
    front_anatomy_zones = EXCLUDED.front_anatomy_zones,
    back_anatomy_zones = EXCLUDED.back_anatomy_zones,
    tracking_type = EXCLUDED.tracking_type,
    notes = EXCLUDED.notes,
    cached_image_path = EXCLUDED.cached_image_path,
    visual_refs = EXCLUDED.visual_refs,
    deleted_at = NULL,
    updated_at = EXCLUDED.updated_at,
    version = exercises.version + 1
WHERE exercises.owner_user_id IS NULL
  AND (
      exercises.name IS DISTINCT FROM EXCLUDED.name
      OR exercises.name_es IS DISTINCT FROM EXCLUDED.name_es
      OR exercises.name_en IS DISTINCT FROM EXCLUDED.name_en
      OR exercises.category IS DISTINCT FROM EXCLUDED.category
      OR exercises.equipment IS DISTINCT FROM EXCLUDED.equipment
      OR exercises.primary_muscle IS DISTINCT FROM EXCLUDED.primary_muscle
      OR exercises.secondary_muscles IS DISTINCT FROM EXCLUDED.secondary_muscles
      OR exercises.front_anatomy_zones IS DISTINCT FROM EXCLUDED.front_anatomy_zones
      OR exercises.back_anatomy_zones IS DISTINCT FROM EXCLUDED.back_anatomy_zones
      OR exercises.tracking_type IS DISTINCT FROM EXCLUDED.tracking_type
      OR exercises.notes IS DISTINCT FROM EXCLUDED.notes
      OR exercises.cached_image_path IS DISTINCT FROM EXCLUDED.cached_image_path
      OR exercises.visual_refs IS DISTINCT FROM EXCLUDED.visual_refs
      OR exercises.deleted_at IS NOT NULL
  );

-- name: GetCatalogSummary :one
SELECT COUNT(*)::BIGINT AS total_count,
       COALESCE(MAX(updated_at), '1970-01-01T00:00:00Z'::timestamptz)::TIMESTAMPTZ(3) AS max_updated_at
FROM exercises
WHERE owner_user_id IS NULL
  AND source = 'wger'
  AND deleted_at IS NULL
  AND (sqlc.narg(q)::text IS NULL OR name ILIKE '%' || sqlc.narg(q)::text || '%' OR COALESCE(name_es, '') ILIKE '%' || sqlc.narg(q)::text || '%' OR COALESCE(name_en, '') ILIKE '%' || sqlc.narg(q)::text || '%')
  AND (sqlc.narg(primary_muscle)::text IS NULL OR primary_muscle = sqlc.narg(primary_muscle)::text)
  AND (sqlc.narg(equipment)::text IS NULL OR equipment = sqlc.narg(equipment)::text);

-- name: ListCatalogExercises :many
SELECT id, owner_user_id, wger_id, name, source, equipment, primary_muscle, secondary_muscles,
       front_anatomy_zones, back_anatomy_zones, tracking_type, notes, cached_image_path,
       created_at, updated_at, deleted_at, version, name_es, name_en, category, visual_refs
FROM exercises
WHERE owner_user_id IS NULL
  AND source = 'wger'
  AND deleted_at IS NULL
  AND (sqlc.narg(q)::text IS NULL OR name ILIKE '%' || sqlc.narg(q)::text || '%' OR COALESCE(name_es, '') ILIKE '%' || sqlc.narg(q)::text || '%' OR COALESCE(name_en, '') ILIKE '%' || sqlc.narg(q)::text || '%')
  AND (sqlc.narg(primary_muscle)::text IS NULL OR primary_muscle = sqlc.narg(primary_muscle)::text)
  AND (sqlc.narg(equipment)::text IS NULL OR equipment = sqlc.narg(equipment)::text)
  AND (
      updated_at > sqlc.arg(cursor_ts)
      OR (updated_at = sqlc.arg(cursor_ts) AND id > sqlc.arg(cursor_id))
  )
ORDER BY updated_at ASC, id ASC
LIMIT sqlc.arg(lim);

-- name: CountExercisesForUser :one
SELECT COUNT(*)::BIGINT
FROM exercises
WHERE (owner_user_id IS NULL OR owner_user_id = sqlc.arg(user_id))
  AND deleted_at IS NULL
  AND (sqlc.narg(source)::text IS NULL OR source = sqlc.narg(source)::text)
  AND (sqlc.narg(q)::text IS NULL OR name ILIKE '%' || sqlc.narg(q)::text || '%' OR COALESCE(name_es, '') ILIKE '%' || sqlc.narg(q)::text || '%' OR COALESCE(name_en, '') ILIKE '%' || sqlc.narg(q)::text || '%')
  AND (sqlc.narg(primary_muscle)::text IS NULL OR primary_muscle = sqlc.narg(primary_muscle)::text)
  AND (sqlc.narg(equipment)::text IS NULL OR equipment = sqlc.narg(equipment)::text);

-- name: ListExercisesForUser :many
SELECT id, owner_user_id, wger_id, name, source, equipment, primary_muscle, secondary_muscles,
       front_anatomy_zones, back_anatomy_zones, tracking_type, notes, cached_image_path,
       created_at, updated_at, deleted_at, version, name_es, name_en, category, visual_refs
FROM exercises
WHERE (owner_user_id IS NULL OR owner_user_id = sqlc.arg(user_id))
  AND deleted_at IS NULL
  AND (sqlc.narg(source)::text IS NULL OR source = sqlc.narg(source)::text)
  AND (sqlc.narg(q)::text IS NULL OR name ILIKE '%' || sqlc.narg(q)::text || '%' OR COALESCE(name_es, '') ILIKE '%' || sqlc.narg(q)::text || '%' OR COALESCE(name_en, '') ILIKE '%' || sqlc.narg(q)::text || '%')
  AND (sqlc.narg(primary_muscle)::text IS NULL OR primary_muscle = sqlc.narg(primary_muscle)::text)
  AND (sqlc.narg(equipment)::text IS NULL OR equipment = sqlc.narg(equipment)::text)
  AND (
      updated_at > sqlc.arg(cursor_ts)
      OR (updated_at = sqlc.arg(cursor_ts) AND id > sqlc.arg(cursor_id))
  )
ORDER BY updated_at ASC, id ASC
LIMIT sqlc.arg(lim);

-- name: GetExerciseByIDForUser :one
SELECT id, owner_user_id, wger_id, name, source, equipment, primary_muscle, secondary_muscles,
       front_anatomy_zones, back_anatomy_zones, tracking_type, notes, cached_image_path,
       created_at, updated_at, deleted_at, version, name_es, name_en, category, visual_refs
FROM exercises
WHERE id = sqlc.arg(id)
  AND (owner_user_id IS NULL OR owner_user_id = sqlc.arg(user_id))
  AND deleted_at IS NULL;

-- name: GetExerciseByID :one
SELECT id, owner_user_id, wger_id, name, source, equipment, primary_muscle, secondary_muscles,
       front_anatomy_zones, back_anatomy_zones, tracking_type, notes, cached_image_path,
       created_at, updated_at, deleted_at, version, name_es, name_en, category, visual_refs
FROM exercises
WHERE id = sqlc.arg(id);

-- name: UpsertCustomExerciseSync :one
INSERT INTO exercises (
    id, owner_user_id, wger_id, name, name_es, name_en, category, source,
    equipment, primary_muscle, secondary_muscles, front_anatomy_zones, back_anatomy_zones,
    tracking_type, notes, cached_image_path, visual_refs,
    created_at, updated_at, deleted_at, version
) VALUES (
    sqlc.arg(id),
    sqlc.arg(owner_user_id),
    NULL,
    sqlc.arg(name),
    sqlc.arg(name_es),
    sqlc.arg(name_en),
    sqlc.arg(category),
    'user',
    sqlc.arg(equipment),
    sqlc.arg(primary_muscle),
    sqlc.arg(secondary_muscles),
    sqlc.arg(front_anatomy_zones),
    sqlc.arg(back_anatomy_zones),
    sqlc.arg(tracking_type),
    sqlc.arg(notes),
    NULL,
    '{}',
    sqlc.arg(created_at),
    sqlc.arg(updated_at),
    NULL,
    1
)
ON CONFLICT (id) DO UPDATE SET
    name = EXCLUDED.name,
    name_es = EXCLUDED.name_es,
    name_en = EXCLUDED.name_en,
    category = EXCLUDED.category,
    equipment = EXCLUDED.equipment,
    primary_muscle = EXCLUDED.primary_muscle,
    secondary_muscles = EXCLUDED.secondary_muscles,
    front_anatomy_zones = EXCLUDED.front_anatomy_zones,
    back_anatomy_zones = EXCLUDED.back_anatomy_zones,
    tracking_type = EXCLUDED.tracking_type,
    notes = EXCLUDED.notes,
    updated_at = EXCLUDED.updated_at,
    deleted_at = NULL,
    version = exercises.version + 1
WHERE exercises.owner_user_id = EXCLUDED.owner_user_id
RETURNING id, owner_user_id, wger_id, name, source, equipment, primary_muscle, secondary_muscles,
          front_anatomy_zones, back_anatomy_zones, tracking_type, notes, cached_image_path,
          created_at, updated_at, deleted_at, version, name_es, name_en, category, visual_refs;

-- name: SoftDeleteCustomExerciseSync :one
UPDATE exercises
SET deleted_at = sqlc.arg(deleted_at),
    updated_at = sqlc.arg(updated_at),
    version = version + 1
WHERE id = sqlc.arg(id)
  AND owner_user_id = sqlc.arg(owner_user_id)
RETURNING id, owner_user_id, wger_id, name, source, equipment, primary_muscle, secondary_muscles,
          front_anatomy_zones, back_anatomy_zones, tracking_type, notes, cached_image_path,
          created_at, updated_at, deleted_at, version, name_es, name_en, category, visual_refs;

-- name: PullUserExerciseChanges :many
SELECT id, owner_user_id, wger_id, name, source, equipment, primary_muscle, secondary_muscles,
       front_anatomy_zones, back_anatomy_zones, tracking_type, notes, cached_image_path,
       created_at, updated_at, deleted_at, version, name_es, name_en, category, visual_refs
FROM exercises
WHERE owner_user_id = sqlc.arg(user_id)
  AND (
      updated_at > sqlc.arg(cursor_ts)
      OR (updated_at = sqlc.arg(cursor_ts) AND id > sqlc.arg(cursor_id))
  )
ORDER BY updated_at ASC, id ASC
LIMIT sqlc.arg(lim);

-- name: GetTrainingPlanByID :one
SELECT id, owner_user_id, name, source, goal, level, is_active, created_at, updated_at, deleted_at, version
FROM training_plans
WHERE id = sqlc.arg(id);

-- name: DeactivateOtherUserTrainingPlans :exec
UPDATE training_plans
SET is_active = FALSE,
    updated_at = sqlc.arg(updated_at),
    version = version + 1
WHERE owner_user_id = sqlc.arg(owner_user_id)
  AND id <> sqlc.arg(except_id)
  AND is_active = TRUE
  AND deleted_at IS NULL;

-- name: UpsertTrainingPlanSync :one
INSERT INTO training_plans (
    id, owner_user_id, name, source, goal, level, is_active, created_at, updated_at, deleted_at, version
) VALUES (
    sqlc.arg(id),
    sqlc.arg(owner_user_id),
    sqlc.arg(name),
    'user',
    sqlc.arg(goal),
    sqlc.arg(level),
    sqlc.arg(is_active),
    sqlc.arg(created_at),
    sqlc.arg(updated_at),
    NULL,
    1
)
ON CONFLICT (id) DO UPDATE SET
    name = EXCLUDED.name,
    goal = EXCLUDED.goal,
    level = EXCLUDED.level,
    is_active = EXCLUDED.is_active,
    updated_at = EXCLUDED.updated_at,
    deleted_at = NULL,
    version = training_plans.version + 1
WHERE training_plans.owner_user_id = EXCLUDED.owner_user_id
RETURNING id, owner_user_id, name, source, goal, level, is_active, created_at, updated_at, deleted_at, version;

-- name: SoftDeleteTrainingPlanSync :one
UPDATE training_plans
SET deleted_at = sqlc.arg(deleted_at),
    is_active = FALSE,
    updated_at = sqlc.arg(updated_at),
    version = version + 1
WHERE id = sqlc.arg(id)
  AND owner_user_id = sqlc.arg(owner_user_id)
RETURNING id, owner_user_id, name, source, goal, level, is_active, created_at, updated_at, deleted_at, version;

-- name: SoftDeleteTrainingPlanDaysByPlan :exec
UPDATE training_plan_days
SET deleted_at = sqlc.arg(deleted_at),
    updated_at = sqlc.arg(updated_at),
    version = version + 1
WHERE plan_id = sqlc.arg(plan_id)
  AND deleted_at IS NULL;

-- name: UpsertTrainingPlanDaySync :exec
INSERT INTO training_plan_days (
    id, plan_id, day_of_week, is_rest_day, focus_title, estimated_duration_min,
    workout_template_id, created_at, updated_at, deleted_at, version
) VALUES (
    sqlc.arg(id),
    sqlc.arg(plan_id),
    sqlc.arg(day_of_week),
    sqlc.arg(is_rest_day),
    sqlc.arg(focus_title),
    sqlc.arg(estimated_duration_min),
    sqlc.arg(workout_template_id),
    sqlc.arg(created_at),
    sqlc.arg(updated_at),
    NULL,
    1
)
ON CONFLICT (plan_id, day_of_week) DO UPDATE SET
    is_rest_day = EXCLUDED.is_rest_day,
    focus_title = EXCLUDED.focus_title,
    estimated_duration_min = EXCLUDED.estimated_duration_min,
    workout_template_id = EXCLUDED.workout_template_id,
    updated_at = EXCLUDED.updated_at,
    deleted_at = NULL,
    version = training_plan_days.version + 1;

-- name: ListActiveTrainingPlanDaysByPlan :many
SELECT id, plan_id, day_of_week, is_rest_day, focus_title, estimated_duration_min,
       workout_template_id, created_at, updated_at, version
FROM training_plan_days
WHERE plan_id = sqlc.arg(plan_id)
  AND deleted_at IS NULL
ORDER BY day_of_week ASC;

-- name: PullTrainingPlanChanges :many
SELECT id, owner_user_id, name, source, goal, level, is_active, created_at, updated_at, deleted_at, version
FROM training_plans
WHERE owner_user_id = sqlc.arg(user_id)
  AND (
      updated_at > sqlc.arg(cursor_ts)
      OR (updated_at = sqlc.arg(cursor_ts) AND id > sqlc.arg(cursor_id))
  )
ORDER BY updated_at ASC, id ASC
LIMIT sqlc.arg(lim);

-- name: GetWorkoutTemplateByID :one
SELECT id, user_id, name, focus, estimated_duration_min, cloned_from_post_id,
       created_at, updated_at, deleted_at, version
FROM workout_templates
WHERE id = sqlc.arg(id);

-- name: UpsertWorkoutTemplateSync :one
INSERT INTO workout_templates (
    id, user_id, name, focus, estimated_duration_min, cloned_from_post_id,
    created_at, updated_at, deleted_at, version
) VALUES (
    sqlc.arg(id),
    sqlc.arg(user_id),
    sqlc.arg(name),
    sqlc.arg(focus),
    sqlc.arg(estimated_duration_min),
    sqlc.arg(cloned_from_post_id),
    sqlc.arg(created_at),
    sqlc.arg(updated_at),
    NULL,
    1
)
ON CONFLICT (id) DO UPDATE SET
    name = EXCLUDED.name,
    focus = EXCLUDED.focus,
    estimated_duration_min = EXCLUDED.estimated_duration_min,
    cloned_from_post_id = EXCLUDED.cloned_from_post_id,
    updated_at = EXCLUDED.updated_at,
    deleted_at = NULL,
    version = workout_templates.version + 1
WHERE workout_templates.user_id = EXCLUDED.user_id
RETURNING id, user_id, name, focus, estimated_duration_min, cloned_from_post_id,
          created_at, updated_at, deleted_at, version;

-- name: SoftDeleteWorkoutTemplateSync :one
UPDATE workout_templates
SET deleted_at = sqlc.arg(deleted_at),
    updated_at = sqlc.arg(updated_at),
    version = version + 1
WHERE id = sqlc.arg(id)
  AND user_id = sqlc.arg(user_id)
RETURNING id, user_id, name, focus, estimated_duration_min, cloned_from_post_id,
          created_at, updated_at, deleted_at, version;

-- name: SoftDeleteWorkoutTemplateExercisesByTemplate :exec
UPDATE workout_template_exercises
SET deleted_at = sqlc.arg(deleted_at),
    updated_at = sqlc.arg(updated_at),
    version = version + 1
WHERE workout_template_id = sqlc.arg(workout_template_id)
  AND deleted_at IS NULL;

-- name: UpsertWorkoutTemplateExerciseSync :exec
INSERT INTO workout_template_exercises (
    id, workout_template_id, exercise_id, position, target_sets, target_reps_min, target_reps_max,
    rest_seconds, created_at, updated_at, deleted_at, version
) VALUES (
    sqlc.arg(id),
    sqlc.arg(workout_template_id),
    sqlc.arg(exercise_id),
    sqlc.arg(position),
    sqlc.arg(target_sets),
    sqlc.arg(target_reps_min),
    sqlc.arg(target_reps_max),
    sqlc.arg(rest_seconds),
    sqlc.arg(created_at),
    sqlc.arg(updated_at),
    NULL,
    1
)
ON CONFLICT (id) DO UPDATE SET
    exercise_id = EXCLUDED.exercise_id,
    position = EXCLUDED.position,
    target_sets = EXCLUDED.target_sets,
    target_reps_min = EXCLUDED.target_reps_min,
    target_reps_max = EXCLUDED.target_reps_max,
    rest_seconds = EXCLUDED.rest_seconds,
    updated_at = EXCLUDED.updated_at,
    deleted_at = NULL,
    version = workout_template_exercises.version + 1
WHERE workout_template_exercises.workout_template_id = EXCLUDED.workout_template_id;

-- name: ListActiveWorkoutTemplateExercises :many
SELECT id, workout_template_id, exercise_id, position, target_sets, target_reps_min, target_reps_max,
       rest_seconds, created_at, updated_at, version
FROM workout_template_exercises
WHERE workout_template_id = sqlc.arg(workout_template_id)
  AND deleted_at IS NULL
ORDER BY position ASC;

-- name: PullWorkoutTemplateChanges :many
SELECT id, user_id, name, focus, estimated_duration_min, cloned_from_post_id,
       created_at, updated_at, deleted_at, version
FROM workout_templates
WHERE user_id = sqlc.arg(user_id)
  AND (
      updated_at > sqlc.arg(cursor_ts)
      OR (updated_at = sqlc.arg(cursor_ts) AND id > sqlc.arg(cursor_id))
  )
ORDER BY updated_at ASC, id ASC
LIMIT sqlc.arg(lim);

-- name: GetWorkoutSessionByID :one
SELECT id, user_id, title, mode, status, plan_id, workout_template_id, started_at, ended_at,
       duration_sec, total_volume_kg, estimated_kcal, pr_count, notes,
       created_at, updated_at, deleted_at, version
FROM workout_sessions
WHERE id = sqlc.arg(id);

-- name: UpsertWorkoutSessionSync :one
INSERT INTO workout_sessions (
    id, user_id, title, mode, status, plan_id, workout_template_id, started_at, ended_at,
    duration_sec, total_volume_kg, estimated_kcal, pr_count, notes,
    created_at, updated_at, deleted_at, version
) VALUES (
    sqlc.arg(id),
    sqlc.arg(user_id),
    sqlc.arg(title),
    sqlc.arg(mode),
    sqlc.arg(status),
    sqlc.arg(plan_id),
    sqlc.arg(workout_template_id),
    sqlc.arg(started_at),
    sqlc.arg(ended_at),
    sqlc.arg(duration_sec),
    sqlc.arg(total_volume_kg),
    sqlc.arg(estimated_kcal),
    sqlc.arg(pr_count),
    sqlc.arg(notes),
    sqlc.arg(created_at),
    sqlc.arg(updated_at),
    NULL,
    1
)
ON CONFLICT (id) DO UPDATE SET
    title = EXCLUDED.title,
    mode = EXCLUDED.mode,
    status = EXCLUDED.status,
    plan_id = EXCLUDED.plan_id,
    workout_template_id = EXCLUDED.workout_template_id,
    started_at = EXCLUDED.started_at,
    ended_at = EXCLUDED.ended_at,
    duration_sec = EXCLUDED.duration_sec,
    total_volume_kg = EXCLUDED.total_volume_kg,
    estimated_kcal = EXCLUDED.estimated_kcal,
    pr_count = EXCLUDED.pr_count,
    notes = EXCLUDED.notes,
    updated_at = EXCLUDED.updated_at,
    deleted_at = NULL,
    version = workout_sessions.version + 1
WHERE workout_sessions.user_id = EXCLUDED.user_id
RETURNING id, user_id, title, mode, status, plan_id, workout_template_id, started_at, ended_at,
          duration_sec, total_volume_kg, estimated_kcal, pr_count, notes,
          created_at, updated_at, deleted_at, version;

-- name: SoftDeleteWorkoutSessionSync :one
UPDATE workout_sessions
SET deleted_at = sqlc.arg(deleted_at),
    updated_at = sqlc.arg(updated_at),
    version = version + 1
WHERE id = sqlc.arg(id)
  AND user_id = sqlc.arg(user_id)
RETURNING id, user_id, title, mode, status, plan_id, workout_template_id, started_at, ended_at,
          duration_sec, total_volume_kg, estimated_kcal, pr_count, notes,
          created_at, updated_at, deleted_at, version;

-- name: PullWorkoutSessionChanges :many
SELECT id, user_id, title, mode, status, plan_id, workout_template_id, started_at, ended_at,
       duration_sec, total_volume_kg, estimated_kcal, pr_count, notes,
       created_at, updated_at, deleted_at, version
FROM workout_sessions
WHERE user_id = sqlc.arg(user_id)
  AND (
      updated_at > sqlc.arg(cursor_ts)
      OR (updated_at = sqlc.arg(cursor_ts) AND id > sqlc.arg(cursor_id))
  )
ORDER BY updated_at ASC, id ASC
LIMIT sqlc.arg(lim);

-- name: GetWorkoutSetByID :one
SELECT id, user_id, session_id, exercise_id, exercise_order, set_number, weight_kg, reps,
       duration_sec, rest_planned_sec, rpe, is_warmup, is_completed, is_pr,
       created_at, updated_at, deleted_at, version
FROM workout_sets
WHERE id = sqlc.arg(id);

-- name: UpsertWorkoutSetSync :one
INSERT INTO workout_sets (
    id, user_id, session_id, exercise_id, exercise_order, set_number, weight_kg, reps,
    duration_sec, rest_planned_sec, rpe, is_warmup, is_completed, is_pr,
    created_at, updated_at, deleted_at, version
) VALUES (
    sqlc.arg(id),
    sqlc.arg(user_id),
    sqlc.arg(session_id),
    sqlc.arg(exercise_id),
    sqlc.arg(exercise_order),
    sqlc.arg(set_number),
    sqlc.arg(weight_kg),
    sqlc.arg(reps),
    sqlc.arg(duration_sec),
    sqlc.arg(rest_planned_sec),
    sqlc.arg(rpe),
    sqlc.arg(is_warmup),
    sqlc.arg(is_completed),
    sqlc.arg(is_pr),
    sqlc.arg(created_at),
    sqlc.arg(updated_at),
    NULL,
    1
)
ON CONFLICT (id) DO UPDATE SET
    session_id = EXCLUDED.session_id,
    exercise_id = EXCLUDED.exercise_id,
    exercise_order = EXCLUDED.exercise_order,
    set_number = EXCLUDED.set_number,
    weight_kg = EXCLUDED.weight_kg,
    reps = EXCLUDED.reps,
    duration_sec = EXCLUDED.duration_sec,
    rest_planned_sec = EXCLUDED.rest_planned_sec,
    rpe = EXCLUDED.rpe,
    is_warmup = EXCLUDED.is_warmup,
    is_completed = EXCLUDED.is_completed,
    is_pr = EXCLUDED.is_pr,
    updated_at = EXCLUDED.updated_at,
    deleted_at = NULL,
    version = workout_sets.version + 1
WHERE workout_sets.user_id = EXCLUDED.user_id
RETURNING id, user_id, session_id, exercise_id, exercise_order, set_number, weight_kg, reps,
          duration_sec, rest_planned_sec, rpe, is_warmup, is_completed, is_pr,
          created_at, updated_at, deleted_at, version;

-- name: SoftDeleteWorkoutSetSync :one
UPDATE workout_sets
SET deleted_at = sqlc.arg(deleted_at),
    updated_at = sqlc.arg(updated_at),
    version = version + 1
WHERE id = sqlc.arg(id)
  AND user_id = sqlc.arg(user_id)
RETURNING id, user_id, session_id, exercise_id, exercise_order, set_number, weight_kg, reps,
          duration_sec, rest_planned_sec, rpe, is_warmup, is_completed, is_pr,
          created_at, updated_at, deleted_at, version;

-- name: PullWorkoutSetChanges :many
SELECT id, user_id, session_id, exercise_id, exercise_order, set_number, weight_kg, reps,
       duration_sec, rest_planned_sec, rpe, is_warmup, is_completed, is_pr,
       created_at, updated_at, deleted_at, version
FROM workout_sets
WHERE user_id = sqlc.arg(user_id)
  AND (
      updated_at > sqlc.arg(cursor_ts)
      OR (updated_at = sqlc.arg(cursor_ts) AND id > sqlc.arg(cursor_id))
  )
ORDER BY updated_at ASC, id ASC
LIMIT sqlc.arg(lim);

-- name: GetPersonalRecordByID :one
SELECT id, user_id, exercise_id, session_id, record_type, value_kg, achieved_at,
       created_at, updated_at, deleted_at, version
FROM personal_records
WHERE id = sqlc.arg(id);

-- name: UpsertPersonalRecordSync :one
INSERT INTO personal_records (
    id, user_id, exercise_id, session_id, record_type, value_kg, achieved_at,
    created_at, updated_at, deleted_at, version
) VALUES (
    sqlc.arg(id),
    sqlc.arg(user_id),
    sqlc.arg(exercise_id),
    sqlc.arg(session_id),
    sqlc.arg(record_type),
    sqlc.arg(value_kg),
    sqlc.arg(achieved_at),
    sqlc.arg(created_at),
    sqlc.arg(updated_at),
    NULL,
    1
)
ON CONFLICT (id) DO UPDATE SET
    exercise_id = EXCLUDED.exercise_id,
    session_id = EXCLUDED.session_id,
    record_type = EXCLUDED.record_type,
    value_kg = EXCLUDED.value_kg,
    achieved_at = EXCLUDED.achieved_at,
    updated_at = EXCLUDED.updated_at,
    deleted_at = NULL,
    version = personal_records.version + 1
WHERE personal_records.user_id = EXCLUDED.user_id
RETURNING id, user_id, exercise_id, session_id, record_type, value_kg, achieved_at,
          created_at, updated_at, deleted_at, version;

-- name: SoftDeletePersonalRecordSync :one
UPDATE personal_records
SET deleted_at = sqlc.arg(deleted_at),
    updated_at = sqlc.arg(updated_at),
    version = version + 1
WHERE id = sqlc.arg(id)
  AND user_id = sqlc.arg(user_id)
RETURNING id, user_id, exercise_id, session_id, record_type, value_kg, achieved_at,
          created_at, updated_at, deleted_at, version;

-- name: PullPersonalRecordChanges :many
SELECT id, user_id, exercise_id, session_id, record_type, value_kg, achieved_at,
       created_at, updated_at, deleted_at, version
FROM personal_records
WHERE user_id = sqlc.arg(user_id)
  AND (
      updated_at > sqlc.arg(cursor_ts)
      OR (updated_at = sqlc.arg(cursor_ts) AND id > sqlc.arg(cursor_id))
  )
ORDER BY updated_at ASC, id ASC
LIMIT sqlc.arg(lim);
