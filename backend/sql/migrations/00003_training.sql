-- +goose Up
-- +goose StatementBegin
-- =============================================================================
-- 3. TRAINING (wger + custom exercises, 7-day plans, templates, live/free sessions)
-- =============================================================================

CREATE TABLE exercises (
    id UUID PRIMARY KEY,
    owner_user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    wger_id INT UNIQUE,
    name TEXT NOT NULL CHECK (char_length(name) BETWEEN 1 AND 120),
    source TEXT NOT NULL CHECK (source IN ('wger', 'user')),
    equipment TEXT NOT NULL CHECK (equipment IN ('dumbbells', 'barbell', 'machine', 'cable', 'bodyweight', 'kettlebell', 'other')),
    primary_muscle TEXT NOT NULL CHECK (primary_muscle IN ('chest', 'back', 'legs', 'quads', 'hamstrings', 'glutes', 'shoulders', 'arms', 'biceps', 'triceps', 'core')),
    secondary_muscles TEXT[] NOT NULL DEFAULT '{}',
    front_anatomy_zones TEXT[] NOT NULL DEFAULT '{}',
    back_anatomy_zones TEXT[] NOT NULL DEFAULT '{}',
    tracking_type TEXT NOT NULL DEFAULT 'weight_reps' CHECK (tracking_type IN ('weight_reps', 'reps_only', 'duration')),
    notes TEXT,
    cached_image_path TEXT,
    created_at TIMESTAMPTZ(3) NOT NULL DEFAULT date_trunc('milliseconds', now()),
    updated_at TIMESTAMPTZ(3) NOT NULL DEFAULT date_trunc('milliseconds', now()),
    deleted_at TIMESTAMPTZ(3),
    version INT NOT NULL DEFAULT 1 CHECK (version >= 1)
);

CREATE INDEX idx_exercises_owner_updated ON exercises (owner_user_id, updated_at, id);
CREATE INDEX idx_exercises_catalog_updated ON exercises (updated_at, id) WHERE owner_user_id IS NULL;
CREATE INDEX idx_exercises_primary_muscle ON exercises (primary_muscle) WHERE deleted_at IS NULL;
CREATE INDEX idx_exercises_name_trgm ON exercises USING GIN (name gin_trgm_ops) WHERE deleted_at IS NULL;

CREATE TABLE workout_templates (
    id UUID PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    name TEXT NOT NULL CHECK (char_length(name) BETWEEN 1 AND 100),
    focus TEXT NOT NULL DEFAULT 'general',
    estimated_duration_min INT NOT NULL DEFAULT 55 CHECK (estimated_duration_min BETWEEN 5 AND 300),
    cloned_from_post_id UUID,
    created_at TIMESTAMPTZ(3) NOT NULL DEFAULT date_trunc('milliseconds', now()),
    updated_at TIMESTAMPTZ(3) NOT NULL DEFAULT date_trunc('milliseconds', now()),
    deleted_at TIMESTAMPTZ(3),
    version INT NOT NULL DEFAULT 1 CHECK (version >= 1)
);

CREATE INDEX idx_workout_templates_user_updated ON workout_templates (user_id, updated_at, id);

CREATE TABLE workout_template_exercises (
    id UUID PRIMARY KEY,
    workout_template_id UUID NOT NULL REFERENCES workout_templates(id) ON DELETE CASCADE,
    exercise_id UUID NOT NULL REFERENCES exercises(id),
    position SMALLINT NOT NULL DEFAULT 0 CHECK (position >= 0),
    target_sets SMALLINT NOT NULL DEFAULT 3 CHECK (target_sets BETWEEN 1 AND 20),
    target_reps_min SMALLINT,
    target_reps_max SMALLINT,
    rest_seconds INT NOT NULL DEFAULT 90 CHECK (rest_seconds BETWEEN 0 AND 900),
    created_at TIMESTAMPTZ(3) NOT NULL DEFAULT date_trunc('milliseconds', now()),
    updated_at TIMESTAMPTZ(3) NOT NULL DEFAULT date_trunc('milliseconds', now()),
    deleted_at TIMESTAMPTZ(3),
    version INT NOT NULL DEFAULT 1 CHECK (version >= 1)
);

CREATE INDEX idx_workout_template_exercises_tpl ON workout_template_exercises (workout_template_id) WHERE deleted_at IS NULL;

CREATE TABLE training_plans (
    id UUID PRIMARY KEY,
    owner_user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    name TEXT NOT NULL CHECK (char_length(name) BETWEEN 1 AND 100),
    source TEXT NOT NULL CHECK (source IN ('iron', 'user')),
    goal TEXT NOT NULL CHECK (goal IN ('hypertrophy', 'strength', 'cut', 'general')),
    level TEXT NOT NULL CHECK (level IN ('beginner', 'intermediate', 'advanced')),
    is_active BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ(3) NOT NULL DEFAULT date_trunc('milliseconds', now()),
    updated_at TIMESTAMPTZ(3) NOT NULL DEFAULT date_trunc('milliseconds', now()),
    deleted_at TIMESTAMPTZ(3),
    version INT NOT NULL DEFAULT 1 CHECK (version >= 1)
);

CREATE INDEX idx_training_plans_owner_updated ON training_plans (owner_user_id, updated_at, id);
CREATE UNIQUE INDEX uq_training_plans_single_active ON training_plans (owner_user_id) WHERE owner_user_id IS NOT NULL AND is_active = TRUE AND deleted_at IS NULL;

CREATE TABLE training_plan_days (
    id UUID PRIMARY KEY,
    plan_id UUID NOT NULL REFERENCES training_plans(id) ON DELETE CASCADE,
    day_of_week SMALLINT NOT NULL CHECK (day_of_week BETWEEN 1 AND 7),
    is_rest_day BOOLEAN NOT NULL DEFAULT FALSE,
    focus_title TEXT,
    estimated_duration_min INT CHECK (estimated_duration_min IS NULL OR estimated_duration_min BETWEEN 10 AND 240),
    workout_template_id UUID REFERENCES workout_templates(id) ON DELETE SET NULL,
    created_at TIMESTAMPTZ(3) NOT NULL DEFAULT date_trunc('milliseconds', now()),
    updated_at TIMESTAMPTZ(3) NOT NULL DEFAULT date_trunc('milliseconds', now()),
    deleted_at TIMESTAMPTZ(3),
    version INT NOT NULL DEFAULT 1 CHECK (version >= 1),
    UNIQUE (plan_id, day_of_week)
);

CREATE TABLE workout_sessions (
    id UUID PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    title TEXT NOT NULL CHECK (char_length(title) BETWEEN 1 AND 120),
    mode TEXT NOT NULL CHECK (mode IN ('plan_day', 'template', 'free')),
    status TEXT NOT NULL CHECK (status IN ('in_progress', 'completed', 'discarded')),
    plan_id UUID REFERENCES training_plans(id) ON DELETE SET NULL,
    workout_template_id UUID REFERENCES workout_templates(id) ON DELETE SET NULL,
    started_at TIMESTAMPTZ(3) NOT NULL,
    ended_at TIMESTAMPTZ(3),
    duration_sec INT CHECK (duration_sec IS NULL OR duration_sec >= 0),
    total_volume_kg NUMERIC(12, 2) NOT NULL DEFAULT 0 CHECK (total_volume_kg >= 0),
    estimated_kcal INT CHECK (estimated_kcal IS NULL OR estimated_kcal >= 0),
    pr_count INT NOT NULL DEFAULT 0 CHECK (pr_count >= 0),
    notes TEXT,
    created_at TIMESTAMPTZ(3) NOT NULL DEFAULT date_trunc('milliseconds', now()),
    updated_at TIMESTAMPTZ(3) NOT NULL DEFAULT date_trunc('milliseconds', now()),
    deleted_at TIMESTAMPTZ(3),
    version INT NOT NULL DEFAULT 1 CHECK (version >= 1)
);

CREATE INDEX idx_workout_sessions_user_updated ON workout_sessions (user_id, updated_at, id);
CREATE INDEX idx_workout_sessions_user_started ON workout_sessions (user_id, started_at DESC) WHERE deleted_at IS NULL;

CREATE TABLE workout_sets (
    id UUID PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    session_id UUID NOT NULL REFERENCES workout_sessions(id) ON DELETE CASCADE,
    exercise_id UUID NOT NULL REFERENCES exercises(id),
    exercise_order SMALLINT NOT NULL DEFAULT 0 CHECK (exercise_order >= 0),
    set_number SMALLINT NOT NULL CHECK (set_number >= 1),
    weight_kg NUMERIC(7, 2) CHECK (weight_kg IS NULL OR weight_kg >= 0),
    reps INT CHECK (reps IS NULL OR reps >= 0),
    duration_sec INT CHECK (duration_sec IS NULL OR duration_sec >= 0),
    rest_planned_sec INT CHECK (rest_planned_sec IS NULL OR rest_planned_sec >= 0),
    rpe NUMERIC(3, 1) CHECK (rpe IS NULL OR (rpe >= 1 AND rpe <= 10)),
    is_warmup BOOLEAN NOT NULL DEFAULT FALSE,
    is_completed BOOLEAN NOT NULL DEFAULT FALSE,
    is_pr BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ(3) NOT NULL DEFAULT date_trunc('milliseconds', now()),
    updated_at TIMESTAMPTZ(3) NOT NULL DEFAULT date_trunc('milliseconds', now()),
    deleted_at TIMESTAMPTZ(3),
    version INT NOT NULL DEFAULT 1 CHECK (version >= 1)
);

CREATE INDEX idx_workout_sets_user_updated ON workout_sets (user_id, updated_at, id);
CREATE INDEX idx_workout_sets_session_order ON workout_sets (session_id, exercise_order, set_number) WHERE deleted_at IS NULL;

CREATE TABLE personal_records (
    id UUID PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    exercise_id UUID NOT NULL REFERENCES exercises(id),
    session_id UUID NOT NULL REFERENCES workout_sessions(id) ON DELETE CASCADE,
    record_type TEXT NOT NULL CHECK (record_type IN ('max_weight_kg', 'estimated_1rm_kg', 'max_volume_kg')),
    value_kg NUMERIC(10, 2) NOT NULL CHECK (value_kg >= 0),
    achieved_at TIMESTAMPTZ(3) NOT NULL,
    created_at TIMESTAMPTZ(3) NOT NULL DEFAULT date_trunc('milliseconds', now()),
    updated_at TIMESTAMPTZ(3) NOT NULL DEFAULT date_trunc('milliseconds', now()),
    deleted_at TIMESTAMPTZ(3),
    version INT NOT NULL DEFAULT 1 CHECK (version >= 1)
);

CREATE INDEX idx_personal_records_user_exercise ON personal_records (user_id, exercise_id) WHERE deleted_at IS NULL;
-- +goose StatementEnd

-- +goose Down
-- +goose StatementBegin
DROP TABLE IF EXISTS personal_records;
DROP TABLE IF EXISTS workout_sets;
DROP TABLE IF EXISTS workout_sessions;
DROP TABLE IF EXISTS training_plan_days;
DROP TABLE IF EXISTS training_plans;
DROP TABLE IF EXISTS workout_template_exercises;
DROP TABLE IF EXISTS workout_templates;
DROP TABLE IF EXISTS exercises;
-- +goose StatementEnd
