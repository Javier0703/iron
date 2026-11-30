-- name: GetDailyActivityMetricsByDate :one
SELECT id, user_id, activity_date, steps_count, distance_m, steps_kcal, active_minutes,
       external_source, created_at, updated_at, version
FROM daily_activity_metrics
WHERE user_id = sqlc.arg(user_id)
  AND activity_date = sqlc.arg(activity_date)
  AND deleted_at IS NULL;
