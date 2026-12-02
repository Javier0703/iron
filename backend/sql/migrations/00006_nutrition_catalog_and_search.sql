-- +goose Up
-- +goose StatementBegin
CREATE INDEX IF NOT EXISTS idx_foods_brand_trgm
    ON foods USING GIN (brand gin_trgm_ops)
    WHERE brand IS NOT NULL AND deleted_at IS NULL;

CREATE INDEX IF NOT EXISTS idx_foods_public_catalog_updated
    ON foods (updated_at, id)
    WHERE owner_user_id IS NULL AND deleted_at IS NULL;

CREATE INDEX IF NOT EXISTS idx_recipes_user_active
    ON recipes (user_id, updated_at DESC)
    WHERE deleted_at IS NULL;

CREATE INDEX IF NOT EXISTS idx_diary_entries_user_date_slot
    ON diary_entries (user_id, diary_date, meal_slot_id)
    WHERE deleted_at IS NULL;
-- +goose StatementEnd

-- +goose Down
-- +goose StatementBegin
DROP INDEX IF EXISTS idx_diary_entries_user_date_slot;
DROP INDEX IF EXISTS idx_recipes_user_active;
DROP INDEX IF EXISTS idx_foods_public_catalog_updated;
DROP INDEX IF EXISTS idx_foods_brand_trgm;
-- +goose StatementEnd
