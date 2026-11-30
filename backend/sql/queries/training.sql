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
