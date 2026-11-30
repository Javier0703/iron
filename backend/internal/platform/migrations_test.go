package platform_test

import (
	"io/fs"
	"regexp"
	"strings"
	"testing"

	sqlassets "github.com/Javier0703/iron/backend/sql"
)

func TestGooseMigrationsStructureAndSyncInvariants(t *testing.T) {
	entries, err := fs.ReadDir(sqlassets.MigrationsFS, "migrations")
	if err != nil {
		t.Fatalf("read embedded migrations dir: %v", err)
	}
	if len(entries) < 4 {
		t.Fatalf("expected at least 4 initial migration files, got %d", len(entries))
	}

	var combinedUp strings.Builder
	createTableRe := regexp.MustCompile(`(?is)CREATE\s+TABLE\s+([a-z0-9_]+)\s*\((.*?)\);`)

	for _, entry := range entries {
		if entry.IsDir() || !strings.HasSuffix(entry.Name(), ".sql") {
			continue
		}
		rawBytes, readErr := fs.ReadFile(sqlassets.MigrationsFS, "migrations/"+entry.Name())
		if readErr != nil {
			t.Fatalf("read %s: %v", entry.Name(), readErr)
		}
		content := string(rawBytes)
		if !strings.Contains(content, "-- +goose Up") || !strings.Contains(content, "-- +goose Down") {
			t.Fatalf("%s must contain both '-- +goose Up' and '-- +goose Down'", entry.Name())
		}

		parts := strings.Split(content, "-- +goose Down")
		upSQL := parts[0]
		downSQL := parts[1]
		combinedUp.WriteString(upSQL)
		combinedUp.WriteString("\n")

		matches := createTableRe.FindAllStringSubmatch(upSQL, -1)
		for _, m := range matches {
			tableName := m[1]
			if !strings.Contains(downSQL, "DROP TABLE IF EXISTS "+tableName) {
				t.Errorf("%s: missing reversible 'DROP TABLE IF EXISTS %s' in Down section", entry.Name(), tableName)
			}
		}
	}

	allUp := combinedUp.String()

	synchronizableTables := []string{
		"users",
		"user_entitlements",
		"user_preferences",
		"user_meal_slots",
		"nutrition_goals",
		"weight_entries",
		"foods",
		"recipes",
		"recipe_ingredients",
		"diary_entries",
		"water_logs",
		"exercises",
		"workout_templates",
		"workout_template_exercises",
		"training_plans",
		"training_plan_days",
		"workout_sessions",
		"workout_sets",
		"personal_records",
		"workout_posts",
		"post_comments",
		"daily_activity_metrics",
	}

	tableMap := make(map[string]string)
	for _, m := range createTableRe.FindAllStringSubmatch(allUp, -1) {
		tableMap[m[1]] = m[2]
	}

	for _, tbl := range synchronizableTables {
		body, exists := tableMap[tbl]
		if !exists {
			t.Fatalf("missing required synchronizable table %q", tbl)
		}
		requiredSnippets := []string{
			"id UUID PRIMARY KEY",
			"created_at TIMESTAMPTZ(3)",
			"updated_at TIMESTAMPTZ(3)",
			"deleted_at TIMESTAMPTZ(3)",
			"version INT NOT NULL DEFAULT 1",
		}
		for _, snippet := range requiredSnippets {
			if !strings.Contains(body, snippet) {
				t.Errorf("table %q missing required column invariant %q", tbl, snippet)
			}
		}
	}

	requiredIndexes := []string{
		"uq_users_handle_lower ON users (LOWER(handle))",
		"idx_foods_barcode ON foods (barcode)",
		"idx_diary_entries_user_date ON diary_entries (user_id, diary_date)",
		"idx_workout_sessions_user_started ON workout_sessions (user_id, started_at DESC)",
		"idx_weight_entries_user_updated ON weight_entries (user_id, updated_at, id)",
	}
	for _, idx := range requiredIndexes {
		if !strings.Contains(allUp, idx) {
			t.Errorf("migrations missing required index %q", idx)
		}
	}
}
