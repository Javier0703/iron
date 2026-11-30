-- +goose Up
-- +goose StatementBegin
-- =============================================================================
-- 4. SOCIAL (Decoupled community module), SUMMARY ACTIVITY & OFFLINE SYNC
-- =============================================================================

CREATE TABLE athlete_follows (
    follower_user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    followed_user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    created_at TIMESTAMPTZ(3) NOT NULL DEFAULT date_trunc('milliseconds', now()),
    PRIMARY KEY (follower_user_id, followed_user_id),
    CONSTRAINT chk_athlete_follows_not_self CHECK (follower_user_id <> followed_user_id)
);

CREATE INDEX idx_athlete_follows_followed ON athlete_follows (followed_user_id);

CREATE TABLE workout_posts (
    id UUID PRIMARY KEY,
    author_user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    session_id UUID NOT NULL,
    title TEXT NOT NULL CHECK (char_length(title) BETWEEN 1 AND 120),
    caption TEXT,
    duration_min INT NOT NULL DEFAULT 0 CHECK (duration_min >= 0),
    total_volume_kg NUMERIC(12, 2) NOT NULL DEFAULT 0 CHECK (total_volume_kg >= 0),
    pr_highlight TEXT,
    exercises_snapshot JSONB NOT NULL DEFAULT '[]'::jsonb,
    likes_count INT NOT NULL DEFAULT 0 CHECK (likes_count >= 0),
    comments_count INT NOT NULL DEFAULT 0 CHECK (comments_count >= 0),
    created_at TIMESTAMPTZ(3) NOT NULL DEFAULT date_trunc('milliseconds', now()),
    updated_at TIMESTAMPTZ(3) NOT NULL DEFAULT date_trunc('milliseconds', now()),
    deleted_at TIMESTAMPTZ(3),
    version INT NOT NULL DEFAULT 1 CHECK (version >= 1)
);

CREATE INDEX idx_workout_posts_author_created ON workout_posts (author_user_id, created_at DESC) WHERE deleted_at IS NULL;
CREATE INDEX idx_workout_posts_feed_created ON workout_posts (created_at DESC, id) WHERE deleted_at IS NULL;

CREATE TABLE post_likes (
    post_id UUID NOT NULL REFERENCES workout_posts(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    created_at TIMESTAMPTZ(3) NOT NULL DEFAULT date_trunc('milliseconds', now()),
    PRIMARY KEY (post_id, user_id)
);

CREATE INDEX idx_post_likes_user_id ON post_likes (user_id);

CREATE TABLE post_comments (
    id UUID PRIMARY KEY,
    post_id UUID NOT NULL REFERENCES workout_posts(id) ON DELETE CASCADE,
    author_user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    body TEXT NOT NULL CHECK (char_length(body) BETWEEN 1 AND 500),
    created_at TIMESTAMPTZ(3) NOT NULL DEFAULT date_trunc('milliseconds', now()),
    updated_at TIMESTAMPTZ(3) NOT NULL DEFAULT date_trunc('milliseconds', now()),
    deleted_at TIMESTAMPTZ(3),
    version INT NOT NULL DEFAULT 1 CHECK (version >= 1)
);

CREATE INDEX idx_post_comments_post_created ON post_comments (post_id, created_at ASC) WHERE deleted_at IS NULL;

-- Daily steps & non-workout activity metrics (Phase 1 manual/local + Phase 2 HealthKit/Health Connect)
CREATE TABLE daily_activity_metrics (
    id UUID PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    activity_date DATE NOT NULL,
    steps_count INT NOT NULL DEFAULT 0 CHECK (steps_count >= 0),
    distance_m INT NOT NULL DEFAULT 0 CHECK (distance_m >= 0),
    steps_kcal INT NOT NULL DEFAULT 0 CHECK (steps_kcal >= 0),
    active_minutes INT NOT NULL DEFAULT 0 CHECK (active_minutes >= 0),
    external_source TEXT NOT NULL DEFAULT 'manual' CHECK (external_source IN ('manual', 'apple_health', 'health_connect')),
    created_at TIMESTAMPTZ(3) NOT NULL DEFAULT date_trunc('milliseconds', now()),
    updated_at TIMESTAMPTZ(3) NOT NULL DEFAULT date_trunc('milliseconds', now()),
    deleted_at TIMESTAMPTZ(3),
    version INT NOT NULL DEFAULT 1 CHECK (version >= 1)
);

CREATE UNIQUE INDEX uq_daily_activity_user_date ON daily_activity_metrics (user_id, activity_date) WHERE deleted_at IS NULL;
CREATE INDEX idx_daily_activity_user_updated ON daily_activity_metrics (user_id, updated_at, id);

-- Idempotency log for /api/v1/sync/push
CREATE TABLE sync_idempotency_log (
    operation_id UUID PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    entity_type TEXT NOT NULL,
    entity_id UUID NOT NULL,
    op_type TEXT NOT NULL CHECK (op_type IN ('UPSERT', 'DELETE')),
    status TEXT NOT NULL CHECK (status IN ('applied', 'stale_conflict', 'rejected')),
    server_version INT NOT NULL DEFAULT 1,
    processed_at TIMESTAMPTZ(3) NOT NULL DEFAULT date_trunc('milliseconds', now())
);

CREATE INDEX idx_sync_idempotency_user_processed ON sync_idempotency_log (user_id, processed_at DESC);
-- +goose StatementEnd

-- +goose Down
-- +goose StatementBegin
DROP TABLE IF EXISTS sync_idempotency_log;
DROP TABLE IF EXISTS daily_activity_metrics;
DROP TABLE IF EXISTS post_comments;
DROP TABLE IF EXISTS post_likes;
DROP TABLE IF EXISTS workout_posts;
DROP TABLE IF EXISTS athlete_follows;
-- +goose StatementEnd
