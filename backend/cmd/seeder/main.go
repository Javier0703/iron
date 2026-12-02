package main

import (
	"context"
	"flag"
	"fmt"
	"log/slog"
	"os"
	"time"

	"github.com/Javier0703/iron/backend/internal/modules/nutrition"
	"github.com/Javier0703/iron/backend/internal/modules/training"
	"github.com/Javier0703/iron/backend/internal/modules/training/wger"
	"github.com/Javier0703/iron/backend/internal/platform/config"
	"github.com/Javier0703/iron/backend/internal/platform/database"
	"github.com/Javier0703/iron/backend/internal/platform/logger"
)

func main() {
	if err := run(); err != nil {
		slog.New(slog.NewJSONHandler(os.Stderr, nil)).Error("iron-seeder failed", slog.String("error", err.Error()))
		os.Exit(1)
	}
}

func run() error {
	source := flag.String("source", "auto", "Seed source: auto, static, foods, or wger")
	maxPages := flag.Int("max-pages", 10, "Maximum wger API pages to ingest")
	exportSQLPath := flag.String("export-sql", "", "Optional path to export normalized wger seed SQL")
	flag.Parse()

	cfg, err := config.Load(".env", "../.env")
	if err != nil {
		return fmt.Errorf("seeder load config: %w", err)
	}
	log := logger.New(cfg.LogLevel, os.Stdout)

	ctx, cancel := context.WithTimeout(context.Background(), 2*time.Minute)
	defer cancel()

	pool, err := database.NewPool(ctx, cfg.DatabaseURL, database.PoolOptions{
		MaxConns: 4,
		MinConns: 1,
	})
	if err != nil {
		return fmt.Errorf("seeder connect db: %w", err)
	}
	defer pool.Close()

	tRepo := training.NewPostgresRepository(pool)
	nRepo := nutrition.NewPostgresRepository(pool)

	switch *source {
	case "static":
		exCount, seedErr := wger.ApplyEmbeddedStaticSeeds(ctx, tRepo)
		if seedErr != nil {
			return seedErr
		}
		foodCount, foodErr := nutrition.ApplyEmbeddedFoodSeeds(ctx, nRepo)
		if foodErr != nil {
			return foodErr
		}
		log.Info("static seeds applied", slog.Int("exercise_seed_files", exCount), slog.Int("food_seed_files", foodCount))
		return nil

	case "foods":
		foodCount, foodErr := nutrition.ApplyEmbeddedFoodSeeds(ctx, nRepo)
		if foodErr != nil {
			return foodErr
		}
		log.Info("nutrition food seeds applied", slog.Int("food_seed_files", foodCount))
		return nil

	case "wger":
		client := wger.NewClient(cfg.WgerAPIBaseURL, nil)
		stats, collected, seedErr := wger.SeedFromWger(ctx, client, tRepo, *maxPages)
		if seedErr != nil {
			return seedErr
		}
		if *exportSQLPath != "" {
			if writeErr := os.WriteFile(*exportSQLPath, []byte(wger.ExportSeedSQL(collected)), 0o600); writeErr != nil {
				return fmt.Errorf("seeder export sql: %w", writeErr)
			}
		}
		log.Info("wger live seed completed",
			slog.Int("pages", stats.Pages),
			slog.Int("fetched", stats.Fetched),
			slog.Int("inserted_or_updated", stats.InsertedOrUpdated),
			slog.Int("unchanged", stats.Unchanged),
			slog.Int("skipped", stats.Skipped),
		)
		return nil

	case "auto":
		exCount, staticErr := wger.ApplyEmbeddedStaticSeeds(ctx, tRepo)
		if staticErr != nil {
			return staticErr
		}
		foodCount, foodErr := nutrition.ApplyEmbeddedFoodSeeds(ctx, nRepo)
		if foodErr != nil {
			return foodErr
		}
		log.Info("baseline static seeds applied", slog.Int("exercise_seed_files", exCount), slog.Int("food_seed_files", foodCount))

		client := wger.NewClient(cfg.WgerAPIBaseURL, nil)
		stats, collected, liveErr := wger.SeedFromWger(ctx, client, tRepo, *maxPages)
		if liveErr != nil {
			log.Warn("wger live API unavailable, continuing with static seed", slog.String("error", liveErr.Error()))
			return nil
		}
		if *exportSQLPath != "" {
			if writeErr := os.WriteFile(*exportSQLPath, []byte(wger.ExportSeedSQL(collected)), 0o600); writeErr != nil {
				return fmt.Errorf("seeder export sql: %w", writeErr)
			}
		}
		log.Info("wger live enrichment completed",
			slog.Int("pages", stats.Pages),
			slog.Int("fetched", stats.Fetched),
			slog.Int("inserted_or_updated", stats.InsertedOrUpdated),
			slog.Int("unchanged", stats.Unchanged),
		)
		return nil

	default:
		return fmt.Errorf("unsupported --source=%q (expected auto, static, foods, or wger)", *source)
	}
}
