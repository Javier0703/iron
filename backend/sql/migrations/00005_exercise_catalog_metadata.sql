-- +goose Up
-- +goose StatementBegin
ALTER TABLE exercises
    ADD COLUMN name_es TEXT,
    ADD COLUMN name_en TEXT,
    ADD COLUMN category TEXT NOT NULL DEFAULT 'other' CHECK (category IN ('chest', 'back', 'legs', 'shoulders', 'arms', 'core', 'calves', 'cardio', 'other')),
    ADD COLUMN visual_refs TEXT[] NOT NULL DEFAULT '{}';

CREATE INDEX idx_exercises_category ON exercises (category) WHERE deleted_at IS NULL;
-- +goose StatementEnd

-- +goose Down
-- +goose StatementBegin
DROP INDEX IF EXISTS idx_exercises_category;
ALTER TABLE exercises
    DROP COLUMN IF EXISTS visual_refs,
    DROP COLUMN IF EXISTS category,
    DROP COLUMN IF EXISTS name_en,
    DROP COLUMN IF EXISTS name_es;
-- +goose StatementEnd
