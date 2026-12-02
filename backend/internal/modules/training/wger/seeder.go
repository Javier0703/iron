package wger

import (
	"context"
	"fmt"
	"io/fs"
	"sort"
	"strings"
	"time"

	"github.com/Javier0703/iron/backend/internal/modules/training"
	"github.com/Javier0703/iron/backend/internal/platform/timeutil"
	sqlassets "github.com/Javier0703/iron/backend/sql"
)

// CatalogWriter persists normalized wger exercises or idempotent static seed scripts.
type CatalogWriter interface {
	UpsertWgerExercise(ctx context.Context, item training.WgerExerciseUpsert, now time.Time) (changed bool, err error)
	ExecuteSeedSQL(ctx context.Context, sqlText string) error
}

// SeedStats summarizes one seeder execution.
type SeedStats struct {
	Fetched           int `json:"fetched"`
	InsertedOrUpdated int `json:"inserted_or_updated"`
	Unchanged         int `json:"unchanged"`
	Skipped           int `json:"skipped"`
	Pages             int `json:"pages"`
}

// SeedFromWger fetches up to maxPages from wger REST API v2 and idempotently upserts normalized exercises.
func SeedFromWger(ctx context.Context, client *Client, writer CatalogWriter, maxPages int) (SeedStats, []training.WgerExerciseUpsert, error) {
	if maxPages <= 0 {
		maxPages = 10
	}

	var stats SeedStats
	collected := make([]training.WgerExerciseUpsert, 0, 128)
	now := timeutil.NowUTC()

	nextURL := ""
	offset := 0
	const pageSize = 100

	for pageNum := 0; pageNum < maxPages; pageNum++ {
		page, err := client.FetchExerciseInfoPage(ctx, nextURL, pageSize, offset)
		if err != nil {
			return stats, nil, err
		}
		stats.Pages++
		stats.Fetched += len(page.Results)

		for _, raw := range page.Results {
			norm, ok := NormalizeExercise(raw)
			if !ok {
				stats.Skipped++
				continue
			}
			changed, upErr := writer.UpsertWgerExercise(ctx, norm, now)
			if upErr != nil {
				return stats, nil, upErr
			}
			if changed {
				stats.InsertedOrUpdated++
			} else {
				stats.Unchanged++
			}
			collected = append(collected, norm)
		}

		if page.Next == nil || strings.TrimSpace(*page.Next) == "" || len(page.Results) == 0 {
			break
		}
		nextURL = *page.Next
		offset += pageSize
	}

	return stats, collected, nil
}

// ApplyEmbeddedStaticSeeds runs all *_exercises.sql files embedded in /backend/sql/seeds/ in lexical order.
func ApplyEmbeddedStaticSeeds(ctx context.Context, writer CatalogWriter) (int, error) {
	entries, err := fs.ReadDir(sqlassets.SeedsFS, "seeds")
	if err != nil {
		return 0, fmt.Errorf("wger.ApplyEmbeddedStaticSeeds readdir: %w", err)
	}
	var names []string
	for _, entry := range entries {
		if !entry.IsDir() && strings.HasSuffix(entry.Name(), "_exercises.sql") {
			names = append(names, entry.Name())
		}
	}
	sort.Strings(names)

	applied := 0
	for _, name := range names {
		rawBytes, readErr := fs.ReadFile(sqlassets.SeedsFS, "seeds/"+name)
		if readErr != nil {
			return applied, fmt.Errorf("wger.ApplyEmbeddedStaticSeeds read %s: %w", name, readErr)
		}
		if execErr := writer.ExecuteSeedSQL(ctx, string(rawBytes)); execErr != nil {
			return applied, fmt.Errorf("wger.ApplyEmbeddedStaticSeeds exec %s: %w", name, execErr)
		}
		applied++
	}
	return applied, nil
}

// ExportSeedSQL renders an idempotent PostgreSQL seed SQL script from normalized exercises.
func ExportSeedSQL(exercises []training.WgerExerciseUpsert) string {
	var b strings.Builder
	b.WriteString("-- Auto-generated reproducible wger exercise catalog seed for IRON\n")
	b.WriteString("-- Idempotent ON CONFLICT (wger_id) DO UPDATE WHERE (... IS DISTINCT FROM ...)\n\n")

	for _, ex := range exercises {
		fmt.Fprintf(&b, `INSERT INTO exercises (
    id, owner_user_id, wger_id, name, name_es, name_en, category, source,
    equipment, primary_muscle, secondary_muscles, front_anatomy_zones, back_anatomy_zones,
    tracking_type, notes, cached_image_path, visual_refs,
    created_at, updated_at, deleted_at, version
) VALUES (
    '%s'::uuid, NULL, %d, %s, %s, %s, %s, 'wger',
    %s, %s, %s, %s, %s,
    %s, %s, %s, %s,
    date_trunc('milliseconds', now()), date_trunc('milliseconds', now()), NULL, 1
)
ON CONFLICT (wger_id) DO UPDATE SET
    name = EXCLUDED.name,
    name_es = EXCLUDED.name_es,
    name_en = EXCLUDED.name_en,
    category = EXCLUDED.category,
    equipment = EXCLUDED.equipment,
    primary_muscle = EXCLUDED.primary_muscle,
    secondary_muscles = EXCLUDED.secondary_muscles,
    front_anatomy_zones = EXCLUDED.front_anatomy_zones,
    back_anatomy_zones = EXCLUDED.back_anatomy_zones,
    tracking_type = EXCLUDED.tracking_type,
    notes = EXCLUDED.notes,
    cached_image_path = EXCLUDED.cached_image_path,
    visual_refs = EXCLUDED.visual_refs,
    deleted_at = NULL,
    updated_at = date_trunc('milliseconds', now()),
    version = exercises.version + 1
WHERE exercises.owner_user_id IS NULL
  AND (
      exercises.name IS DISTINCT FROM EXCLUDED.name
      OR exercises.name_es IS DISTINCT FROM EXCLUDED.name_es
      OR exercises.name_en IS DISTINCT FROM EXCLUDED.name_en
      OR exercises.category IS DISTINCT FROM EXCLUDED.category
      OR exercises.equipment IS DISTINCT FROM EXCLUDED.equipment
      OR exercises.primary_muscle IS DISTINCT FROM EXCLUDED.primary_muscle
      OR exercises.secondary_muscles IS DISTINCT FROM EXCLUDED.secondary_muscles
      OR exercises.front_anatomy_zones IS DISTINCT FROM EXCLUDED.front_anatomy_zones
      OR exercises.back_anatomy_zones IS DISTINCT FROM EXCLUDED.back_anatomy_zones
      OR exercises.tracking_type IS DISTINCT FROM EXCLUDED.tracking_type
      OR exercises.notes IS DISTINCT FROM EXCLUDED.notes
      OR exercises.cached_image_path IS DISTINCT FROM EXCLUDED.cached_image_path
      OR exercises.visual_refs IS DISTINCT FROM EXCLUDED.visual_refs
      OR exercises.deleted_at IS NOT NULL
  );

`,
			ex.ID.String(),
			ex.WgerID,
			sqlText(ex.Name),
			sqlNullableText(ex.NameES),
			sqlNullableText(ex.NameEN),
			sqlText(ex.Category),
			sqlText(ex.Equipment),
			sqlText(ex.PrimaryMuscle),
			sqlTextArray(ex.SecondaryMuscles),
			sqlTextArray(ex.FrontAnatomyZones),
			sqlTextArray(ex.BackAnatomyZones),
			sqlText(ex.TrackingType),
			sqlNullableText(ex.Notes),
			sqlNullableText(ex.CachedImagePath),
			sqlTextArray(ex.VisualRefs),
		)
	}
	return b.String()
}

func sqlText(s string) string {
	return "'" + strings.ReplaceAll(s, "'", "''") + "'"
}

func sqlNullableText(s *string) string {
	if s == nil {
		return "NULL"
	}
	return sqlText(*s)
}

func sqlTextArray(items []string) string {
	if len(items) == 0 {
		return "'{}'::text[]"
	}
	quoted := make([]string, 0, len(items))
	for _, it := range items {
		quoted = append(quoted, sqlText(it))
	}
	return "ARRAY[" + strings.Join(quoted, ",") + "]::text[]"
}
