-- +goose Up
-- +goose StatementBegin
CREATE EXTENSION IF NOT EXISTS pg_trgm;

-- =============================================================================
-- 1. AUTH & USERS (All anthropometric values strictly in SI: kg, cm, ml, kcal)
-- =============================================================================

CREATE TABLE users (
    id UUID PRIMARY KEY,
    email TEXT NOT NULL,
    handle TEXT NOT NULL,
    display_name TEXT NOT NULL,
    bio TEXT NOT NULL DEFAULT '',
    specialty TEXT NOT NULL DEFAULT 'general' CHECK (specialty IN ('hypertrophy', 'strength', 'hybrid', 'general')),
    avatar_preset TEXT,
    avatar_url TEXT,
    birth_date DATE,
    biological_sex TEXT CHECK (biological_sex IN ('male', 'female')),
    height_cm NUMERIC(5, 2) CHECK (height_cm IS NULL OR (height_cm >= 80 AND height_cm <= 260)),
    start_weight_kg NUMERIC(6, 2) CHECK (start_weight_kg IS NULL OR (start_weight_kg >= 20 AND start_weight_kg <= 400)),
    goal_weight_kg NUMERIC(6, 2) CHECK (goal_weight_kg IS NULL OR (goal_weight_kg >= 20 AND goal_weight_kg <= 400)),
    created_at TIMESTAMPTZ(3) NOT NULL DEFAULT date_trunc('milliseconds', now()),
    updated_at TIMESTAMPTZ(3) NOT NULL DEFAULT date_trunc('milliseconds', now()),
    deleted_at TIMESTAMPTZ(3),
    version INT NOT NULL DEFAULT 1 CHECK (version >= 1)
);

CREATE UNIQUE INDEX uq_users_email_lower ON users (LOWER(email)) WHERE deleted_at IS NULL;
CREATE UNIQUE INDEX uq_users_handle_lower ON users (LOWER(handle)) WHERE deleted_at IS NULL;
CREATE INDEX idx_users_updated_at ON users (updated_at, id);

CREATE TABLE auth_identities (
    id UUID PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    provider TEXT NOT NULL CHECK (provider IN ('password', 'google', 'apple')),
    provider_subject TEXT NOT NULL,
    password_hash TEXT,
    created_at TIMESTAMPTZ(3) NOT NULL DEFAULT date_trunc('milliseconds', now()),
    updated_at TIMESTAMPTZ(3) NOT NULL DEFAULT date_trunc('milliseconds', now()),
    UNIQUE (provider, provider_subject)
);

CREATE INDEX idx_auth_identities_user_id ON auth_identities (user_id);

CREATE TABLE refresh_tokens (
    id UUID PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    family_id UUID NOT NULL,
    token_hash TEXT NOT NULL UNIQUE,
    expires_at TIMESTAMPTZ(3) NOT NULL,
    revoked_at TIMESTAMPTZ(3),
    replaced_by_id UUID REFERENCES refresh_tokens(id),
    user_agent TEXT,
    ip_address TEXT,
    created_at TIMESTAMPTZ(3) NOT NULL DEFAULT date_trunc('milliseconds', now())
);

CREATE INDEX idx_refresh_tokens_user_id ON refresh_tokens (user_id);
CREATE INDEX idx_refresh_tokens_family_id ON refresh_tokens (family_id);

CREATE TABLE password_reset_tokens (
    id UUID PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    token_hash TEXT NOT NULL UNIQUE,
    expires_at TIMESTAMPTZ(3) NOT NULL,
    consumed_at TIMESTAMPTZ(3),
    created_at TIMESTAMPTZ(3) NOT NULL DEFAULT date_trunc('milliseconds', now())
);

CREATE INDEX idx_password_reset_tokens_user_id ON password_reset_tokens (user_id);

-- Server-enforced plan entitlements (free: 6 custom exercises, 4 custom workouts; vip: NULL = unlimited)
CREATE TABLE user_entitlements (
    id UUID PRIMARY KEY,
    user_id UUID NOT NULL UNIQUE REFERENCES users(id) ON DELETE CASCADE,
    plan_tier TEXT NOT NULL DEFAULT 'free' CHECK (plan_tier IN ('free', 'vip')),
    max_custom_exercises INT DEFAULT 6 CHECK (max_custom_exercises IS NULL OR max_custom_exercises >= 0),
    max_custom_workouts INT DEFAULT 4 CHECK (max_custom_workouts IS NULL OR max_custom_workouts >= 0),
    provider TEXT NOT NULL DEFAULT 'system' CHECK (provider IN ('system', 'revenuecat', 'promo')),
    external_customer_id TEXT,
    valid_until TIMESTAMPTZ(3),
    created_at TIMESTAMPTZ(3) NOT NULL DEFAULT date_trunc('milliseconds', now()),
    updated_at TIMESTAMPTZ(3) NOT NULL DEFAULT date_trunc('milliseconds', now()),
    deleted_at TIMESTAMPTZ(3),
    version INT NOT NULL DEFAULT 1 CHECK (version >= 1)
);

CREATE INDEX idx_user_entitlements_user_updated ON user_entitlements (user_id, updated_at, id);

-- Display & notification preferences (strictly UI formatting; DB storage remains 100% SI)
CREATE TABLE user_preferences (
    id UUID PRIMARY KEY,
    user_id UUID NOT NULL UNIQUE REFERENCES users(id) ON DELETE CASCADE,
    weight_unit TEXT NOT NULL DEFAULT 'kg' CHECK (weight_unit IN ('kg', 'lb')),
    height_unit TEXT NOT NULL DEFAULT 'cm' CHECK (height_unit IN ('cm', 'ft_in')),
    food_unit TEXT NOT NULL DEFAULT 'g' CHECK (food_unit IN ('g', 'oz')),
    energy_unit TEXT NOT NULL DEFAULT 'kcal' CHECK (energy_unit IN ('kcal', 'kj')),
    water_unit TEXT NOT NULL DEFAULT 'ml' CHECK (water_unit IN ('ml', 'fl_oz')),
    time_format TEXT NOT NULL DEFAULT '24h' CHECK (time_format IN ('24h', '12h')),
    week_start TEXT NOT NULL DEFAULT 'monday' CHECK (week_start IN ('monday', 'sunday')),
    decimal_separator TEXT NOT NULL DEFAULT 'comma' CHECK (decimal_separator IN ('comma', 'dot')),
    default_water_step_ml INT NOT NULL DEFAULT 250 CHECK (default_water_step_ml BETWEEN 10 AND 2000),
    meal_reminder_enabled BOOLEAN NOT NULL DEFAULT FALSE,
    meal_reminder_time TEXT NOT NULL DEFAULT '14:00',
    water_reminder_enabled BOOLEAN NOT NULL DEFAULT FALSE,
    health_sync_enabled BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ(3) NOT NULL DEFAULT date_trunc('milliseconds', now()),
    updated_at TIMESTAMPTZ(3) NOT NULL DEFAULT date_trunc('milliseconds', now()),
    deleted_at TIMESTAMPTZ(3),
    version INT NOT NULL DEFAULT 1 CHECK (version >= 1)
);

CREATE INDEX idx_user_preferences_user_updated ON user_preferences (user_id, updated_at, id);

-- Configurable daily meal slots (2..8 editable slots per user)
CREATE TABLE user_meal_slots (
    id UUID PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    slot_index SMALLINT NOT NULL CHECK (slot_index BETWEEN 0 AND 7),
    name TEXT NOT NULL CHECK (char_length(name) BETWEEN 1 AND 40),
    created_at TIMESTAMPTZ(3) NOT NULL DEFAULT date_trunc('milliseconds', now()),
    updated_at TIMESTAMPTZ(3) NOT NULL DEFAULT date_trunc('milliseconds', now()),
    deleted_at TIMESTAMPTZ(3),
    version INT NOT NULL DEFAULT 1 CHECK (version >= 1)
);

CREATE INDEX idx_user_meal_slots_user_updated ON user_meal_slots (user_id, updated_at, id);
CREATE UNIQUE INDEX uq_user_meal_slots_active_idx ON user_meal_slots (user_id, slot_index) WHERE deleted_at IS NULL;

-- Mifflin-St Jeor & Macro Distribution Goals
CREATE TABLE nutrition_goals (
    id UUID PRIMARY KEY,
    user_id UUID NOT NULL UNIQUE REFERENCES users(id) ON DELETE CASCADE,
    target_kcal INT NOT NULL CHECK (target_kcal BETWEEN 800 AND 10000),
    maintenance_kcal INT NOT NULL CHECK (maintenance_kcal BETWEEN 800 AND 10000),
    diet_type TEXT NOT NULL DEFAULT 'balanced' CHECK (diet_type IN ('balanced', 'high_protein', 'ketogenic', 'low_carb', 'custom')),
    protein_pct SMALLINT NOT NULL CHECK (protein_pct BETWEEN 0 AND 100),
    carbs_pct SMALLINT NOT NULL CHECK (carbs_pct BETWEEN 0 AND 100),
    fats_pct SMALLINT NOT NULL CHECK (fats_pct BETWEEN 0 AND 100),
    locked_macro TEXT CHECK (locked_macro IN ('protein', 'carbs', 'fats')),
    exercise_days_per_week SMALLINT NOT NULL DEFAULT 4 CHECK (exercise_days_per_week BETWEEN 1 AND 7),
    goal_delta_pct NUMERIC(5, 2) NOT NULL DEFAULT 0 CHECK (goal_delta_pct BETWEEN -25 AND 25),
    water_goal_ml INT NOT NULL DEFAULT 2500 CHECK (water_goal_ml BETWEEN 500 AND 10000),
    created_at TIMESTAMPTZ(3) NOT NULL DEFAULT date_trunc('milliseconds', now()),
    updated_at TIMESTAMPTZ(3) NOT NULL DEFAULT date_trunc('milliseconds', now()),
    deleted_at TIMESTAMPTZ(3),
    version INT NOT NULL DEFAULT 1 CHECK (version >= 1),
    CONSTRAINT chk_nutrition_goals_macro_sum CHECK (protein_pct + carbs_pct + fats_pct = 100)
);

CREATE INDEX idx_nutrition_goals_user_updated ON nutrition_goals (user_id, updated_at, id);

-- Body weight history in kg with context tags
CREATE TABLE weight_entries (
    id UUID PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    weight_kg NUMERIC(6, 2) NOT NULL CHECK (weight_kg BETWEEN 20 AND 400),
    logged_date DATE NOT NULL,
    recorded_at TIMESTAMPTZ(3) NOT NULL,
    context_tag TEXT NOT NULL DEFAULT 'fasted' CHECK (context_tag IN ('fasted', 'post_workout', 'morning', 'evening', 'other')),
    note TEXT,
    external_source TEXT NOT NULL DEFAULT 'manual' CHECK (external_source IN ('manual', 'apple_health', 'health_connect')),
    created_at TIMESTAMPTZ(3) NOT NULL DEFAULT date_trunc('milliseconds', now()),
    updated_at TIMESTAMPTZ(3) NOT NULL DEFAULT date_trunc('milliseconds', now()),
    deleted_at TIMESTAMPTZ(3),
    version INT NOT NULL DEFAULT 1 CHECK (version >= 1)
);

CREATE INDEX idx_weight_entries_user_updated ON weight_entries (user_id, updated_at, id);
CREATE INDEX idx_weight_entries_user_date ON weight_entries (user_id, logged_date DESC) WHERE deleted_at IS NULL;
-- +goose StatementEnd

-- +goose Down
-- +goose StatementBegin
DROP TABLE IF EXISTS weight_entries;
DROP TABLE IF EXISTS nutrition_goals;
DROP TABLE IF EXISTS user_meal_slots;
DROP TABLE IF EXISTS user_preferences;
DROP TABLE IF EXISTS user_entitlements;
DROP TABLE IF EXISTS password_reset_tokens;
DROP TABLE IF EXISTS refresh_tokens;
DROP TABLE IF EXISTS auth_identities;
DROP TABLE IF EXISTS users;
-- +goose StatementEnd
