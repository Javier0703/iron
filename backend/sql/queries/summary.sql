-- name: GetDailyActivityMetricsByDate :one
SELECT id, user_id, activity_date, steps_count, distance_m, steps_kcal, active_minutes,
       external_source, created_at, updated_at, version
FROM daily_activity_metrics
WHERE user_id = sqlc.arg(user_id)
  AND activity_date = sqlc.arg(activity_date)
  AND deleted_at IS NULL;

-- name: GetDailyActivityByID :one
SELECT id, user_id, activity_date, steps_count, distance_m, steps_kcal, active_minutes,
       external_source, created_at, updated_at, deleted_at, version
FROM daily_activity_metrics
WHERE id = sqlc.arg(id);

-- name: GetDailyActivityByUserAndDate :one
SELECT id, user_id, activity_date, steps_count, distance_m, steps_kcal, active_minutes,
       external_source, created_at, updated_at, deleted_at, version
FROM daily_activity_metrics
WHERE user_id = sqlc.arg(user_id)
  AND activity_date = sqlc.arg(activity_date)
  AND deleted_at IS NULL;

-- name: UpsertDailyActivitySync :one
INSERT INTO daily_activity_metrics (
    id, user_id, activity_date, steps_count, distance_m, steps_kcal, active_minutes,
    external_source, created_at, updated_at, deleted_at, version
) VALUES (
    sqlc.arg(id),
    sqlc.arg(user_id),
    sqlc.arg(activity_date),
    sqlc.arg(steps_count),
    sqlc.arg(distance_m),
    sqlc.arg(steps_kcal),
    sqlc.arg(active_minutes),
    sqlc.arg(external_source),
    sqlc.arg(created_at),
    sqlc.arg(updated_at),
    NULL,
    1
)
ON CONFLICT (id) DO UPDATE SET
    activity_date = EXCLUDED.activity_date,
    steps_count = EXCLUDED.steps_count,
    distance_m = EXCLUDED.distance_m,
    steps_kcal = EXCLUDED.steps_kcal,
    active_minutes = EXCLUDED.active_minutes,
    external_source = EXCLUDED.external_source,
    updated_at = EXCLUDED.updated_at,
    deleted_at = NULL,
    version = daily_activity_metrics.version + 1
WHERE daily_activity_metrics.user_id = EXCLUDED.user_id
RETURNING id, user_id, activity_date, steps_count, distance_m, steps_kcal, active_minutes,
          external_source, created_at, updated_at, deleted_at, version;

-- name: SoftDeleteDailyActivitySync :one
UPDATE daily_activity_metrics
SET deleted_at = sqlc.arg(deleted_at),
    updated_at = sqlc.arg(updated_at),
    version = version + 1
WHERE id = sqlc.arg(id)
  AND user_id = sqlc.arg(user_id)
RETURNING id, user_id, activity_date, steps_count, distance_m, steps_kcal, active_minutes,
          external_source, created_at, updated_at, deleted_at, version;

-- name: PullDailyActivityChanges :many
SELECT id, user_id, activity_date, steps_count, distance_m, steps_kcal, active_minutes,
       external_source, created_at, updated_at, deleted_at, version
FROM daily_activity_metrics
WHERE user_id = sqlc.arg(user_id)
  AND (
      updated_at > sqlc.arg(cursor_ts)
      OR (updated_at = sqlc.arg(cursor_ts) AND id > sqlc.arg(cursor_id))
  )
ORDER BY updated_at ASC, id ASC
LIMIT sqlc.arg(lim);
