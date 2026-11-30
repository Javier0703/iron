-- name: ListDiscoverWorkoutPosts :many
SELECT id, author_user_id, session_id, title, caption, duration_min, total_volume_kg,
       pr_highlight, exercises_snapshot, likes_count, comments_count,
       created_at, updated_at, version
FROM workout_posts
WHERE deleted_at IS NULL
ORDER BY created_at DESC, id DESC
LIMIT sqlc.arg(page_limit);

-- name: IsFollowingAthlete :one
SELECT EXISTS (
    SELECT 1
    FROM athlete_follows
    WHERE follower_user_id = sqlc.arg(user_id)
      AND followed_user_id = sqlc.arg(target_user_id)
) AS is_following;
