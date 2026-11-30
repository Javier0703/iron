package main

import (
	"context"
	"fmt"
	"log/slog"
	"os"
	"time"

	"github.com/Javier0703/iron/backend/internal/platform/config"
	"github.com/Javier0703/iron/backend/internal/platform/database"
)

func main() {
	if err := run(); err != nil {
		slog.New(slog.NewJSONHandler(os.Stderr, nil)).Error("iron-migrate failed", slog.String("error", err.Error()))
		os.Exit(1)
	}
}

func run() error {
	action := "up"
	if len(os.Args) > 1 {
		action = os.Args[1]
	}

	cfg, err := config.Load(".env", "../.env")
	if err != nil {
		return fmt.Errorf("migrate load config: %w", err)
	}

	ctx, cancel := context.WithTimeout(context.Background(), 30*time.Second)
	defer cancel()

	pool, err := database.NewPool(ctx, cfg.DatabaseURL, database.PoolOptions{
		MaxConns: 2,
		MinConns: 0,
	})
	if err != nil {
		return fmt.Errorf("migrate connect db: %w", err)
	}
	defer pool.Close()

	if err := database.RunMigrations(ctx, pool, action); err != nil {
		return fmt.Errorf("migrate execute %q: %w", action, err)
	}

	return nil
}
