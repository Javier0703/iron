-- +goose Up
-- +goose StatementBegin
-- =============================================================================
-- 2. NUTRITION (SI base: g, ml, mg, kcal; 3 macros + 9 optional micronutrients)
-- =============================================================================

CREATE TABLE foods (
    id UUID PRIMARY KEY,
    owner_user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    name TEXT NOT NULL CHECK (char_length(name) BETWEEN 1 AND 140),
    brand TEXT,
    barcode TEXT,
    source TEXT NOT NULL CHECK (source IN ('system', 'openfoodfacts', 'community', 'user')),
    base_amount_g NUMERIC(10, 3) NOT NULL DEFAULT 100 CHECK (base_amount_g > 0),
    default_serving_g NUMERIC(10, 3) NOT NULL DEFAULT 100 CHECK (default_serving_g > 0),
    serving_label TEXT NOT NULL DEFAULT 'g' CHECK (serving_label IN ('g', 'ml', 'unit', 'serving', 'tbsp', 'tsp')),
    kcal NUMERIC(10, 2) NOT NULL CHECK (kcal >= 0),
    protein_g NUMERIC(10, 3) NOT NULL CHECK (protein_g >= 0),
    carbs_g NUMERIC(10, 3) NOT NULL CHECK (carbs_g >= 0),
    fats_g NUMERIC(10, 3) NOT NULL CHECK (fats_g >= 0),
    -- 9 optional micronutrients per base_amount_g
    sugars_g NUMERIC(10, 3) CHECK (sugars_g IS NULL OR sugars_g >= 0),
    fiber_g NUMERIC(10, 3) CHECK (fiber_g IS NULL OR fiber_g >= 0),
    saturated_fat_g NUMERIC(10, 3) CHECK (saturated_fat_g IS NULL OR saturated_fat_g >= 0),
    monounsaturated_fat_g NUMERIC(10, 3) CHECK (monounsaturated_fat_g IS NULL OR monounsaturated_fat_g >= 0),
    polyunsaturated_fat_g NUMERIC(10, 3) CHECK (polyunsaturated_fat_g IS NULL OR polyunsaturated_fat_g >= 0),
    trans_fat_g NUMERIC(10, 3) CHECK (trans_fat_g IS NULL OR trans_fat_g >= 0),
    salt_g NUMERIC(10, 3) CHECK (salt_g IS NULL OR salt_g >= 0),
    sodium_mg NUMERIC(10, 3) CHECK (sodium_mg IS NULL OR sodium_mg >= 0),
    cholesterol_mg NUMERIC(10, 3) CHECK (cholesterol_mg IS NULL OR cholesterol_mg >= 0),
    created_at TIMESTAMPTZ(3) NOT NULL DEFAULT date_trunc('milliseconds', now()),
    updated_at TIMESTAMPTZ(3) NOT NULL DEFAULT date_trunc('milliseconds', now()),
    deleted_at TIMESTAMPTZ(3),
    version INT NOT NULL DEFAULT 1 CHECK (version >= 1)
);

CREATE INDEX idx_foods_barcode ON foods (barcode) WHERE barcode IS NOT NULL AND deleted_at IS NULL;
CREATE UNIQUE INDEX uq_foods_catalog_barcode ON foods (barcode) WHERE owner_user_id IS NULL AND barcode IS NOT NULL AND deleted_at IS NULL;
CREATE INDEX idx_foods_owner_updated ON foods (owner_user_id, updated_at, id);
CREATE INDEX idx_foods_name_trgm ON foods USING GIN (name gin_trgm_ops) WHERE deleted_at IS NULL;

CREATE TABLE recipes (
    id UUID PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    name TEXT NOT NULL CHECK (char_length(name) BETWEEN 1 AND 140),
    servings_yield NUMERIC(8, 2) NOT NULL DEFAULT 1 CHECK (servings_yield > 0),
    created_at TIMESTAMPTZ(3) NOT NULL DEFAULT date_trunc('milliseconds', now()),
    updated_at TIMESTAMPTZ(3) NOT NULL DEFAULT date_trunc('milliseconds', now()),
    deleted_at TIMESTAMPTZ(3),
    version INT NOT NULL DEFAULT 1 CHECK (version >= 1)
);

CREATE INDEX idx_recipes_user_updated ON recipes (user_id, updated_at, id);

CREATE TABLE recipe_ingredients (
    id UUID PRIMARY KEY,
    recipe_id UUID NOT NULL REFERENCES recipes(id) ON DELETE CASCADE,
    food_id UUID NOT NULL REFERENCES foods(id),
    amount_g NUMERIC(10, 3) NOT NULL CHECK (amount_g > 0),
    position SMALLINT NOT NULL DEFAULT 0 CHECK (position >= 0),
    created_at TIMESTAMPTZ(3) NOT NULL DEFAULT date_trunc('milliseconds', now()),
    updated_at TIMESTAMPTZ(3) NOT NULL DEFAULT date_trunc('milliseconds', now()),
    deleted_at TIMESTAMPTZ(3),
    version INT NOT NULL DEFAULT 1 CHECK (version >= 1)
);

CREATE INDEX idx_recipe_ingredients_recipe_id ON recipe_ingredients (recipe_id) WHERE deleted_at IS NULL;

CREATE TABLE diary_entries (
    id UUID PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    diary_date DATE NOT NULL,
    meal_slot_id UUID NOT NULL REFERENCES user_meal_slots(id),
    food_id UUID REFERENCES foods(id),
    recipe_id UUID REFERENCES recipes(id),
    item_name_snapshot TEXT NOT NULL,
    quantity_g NUMERIC(10, 3) NOT NULL CHECK (quantity_g > 0),
    servings_count NUMERIC(8, 2),
    kcal NUMERIC(10, 2) NOT NULL CHECK (kcal >= 0),
    protein_g NUMERIC(10, 3) NOT NULL CHECK (protein_g >= 0),
    carbs_g NUMERIC(10, 3) NOT NULL CHECK (carbs_g >= 0),
    fats_g NUMERIC(10, 3) NOT NULL CHECK (fats_g >= 0),
    created_at TIMESTAMPTZ(3) NOT NULL DEFAULT date_trunc('milliseconds', now()),
    updated_at TIMESTAMPTZ(3) NOT NULL DEFAULT date_trunc('milliseconds', now()),
    deleted_at TIMESTAMPTZ(3),
    version INT NOT NULL DEFAULT 1 CHECK (version >= 1),
    CONSTRAINT chk_diary_entries_source CHECK ((food_id IS NOT NULL AND recipe_id IS NULL) OR (food_id IS NULL AND recipe_id IS NOT NULL))
);

CREATE INDEX idx_diary_entries_user_updated ON diary_entries (user_id, updated_at, id);
CREATE INDEX idx_diary_entries_user_date ON diary_entries (user_id, diary_date) WHERE deleted_at IS NULL;

CREATE TABLE water_logs (
    id UUID PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    diary_date DATE NOT NULL,
    amount_ml INT NOT NULL CHECK (amount_ml BETWEEN -2000 AND 5000 AND amount_ml <> 0),
    step_used_ml INT NOT NULL DEFAULT 250 CHECK (step_used_ml BETWEEN 10 AND 2000),
    created_at TIMESTAMPTZ(3) NOT NULL DEFAULT date_trunc('milliseconds', now()),
    updated_at TIMESTAMPTZ(3) NOT NULL DEFAULT date_trunc('milliseconds', now()),
    deleted_at TIMESTAMPTZ(3),
    version INT NOT NULL DEFAULT 1 CHECK (version >= 1)
);

CREATE INDEX idx_water_logs_user_updated ON water_logs (user_id, updated_at, id);
CREATE INDEX idx_water_logs_user_date ON water_logs (user_id, diary_date) WHERE deleted_at IS NULL;
-- +goose StatementEnd

-- +goose Down
-- +goose StatementBegin
DROP TABLE IF EXISTS water_logs;
DROP TABLE IF EXISTS diary_entries;
DROP TABLE IF EXISTS recipe_ingredients;
DROP TABLE IF EXISTS recipes;
DROP TABLE IF EXISTS foods;
-- +goose StatementEnd
