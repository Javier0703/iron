package nutrition

import (
	"context"
	"fmt"
	"io/fs"
	"sort"
	"strings"

	sqlassets "github.com/Javier0703/iron/backend/sql"
)

// SeedSQLRunner executes an embedded idempotent nutrition seed SQL script.
type SeedSQLRunner interface {
	ExecuteSeedSQL(ctx context.Context, sqlText string) error
}

// ApplyEmbeddedFoodSeeds runs all *_foods.sql scripts embedded in /backend/sql/seeds/ in lexical order.
func ApplyEmbeddedFoodSeeds(ctx context.Context, runner SeedSQLRunner) (int, error) {
	entries, err := fs.ReadDir(sqlassets.SeedsFS, "seeds")
	if err != nil {
		return 0, fmt.Errorf("nutrition.ApplyEmbeddedFoodSeeds readdir: %w", err)
	}
	var names []string
	for _, entry := range entries {
		if !entry.IsDir() && strings.HasSuffix(entry.Name(), "_foods.sql") {
			names = append(names, entry.Name())
		}
	}
	sort.Strings(names)

	applied := 0
	for _, name := range names {
		rawBytes, readErr := fs.ReadFile(sqlassets.SeedsFS, "seeds/"+name)
		if readErr != nil {
			return applied, fmt.Errorf("nutrition.ApplyEmbeddedFoodSeeds read %s: %w", name, readErr)
		}
		if execErr := runner.ExecuteSeedSQL(ctx, string(rawBytes)); execErr != nil {
			return applied, fmt.Errorf("nutrition.ApplyEmbeddedFoodSeeds exec %s: %w", name, execErr)
		}
		applied++
	}
	return applied, nil
}
