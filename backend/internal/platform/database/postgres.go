package database

import (
	"context"
	"errors"
	"fmt"
	"time"

	"github.com/jackc/pgx/v5/pgxpool"
	"github.com/jackc/pgx/v5/stdlib"
	"github.com/pressly/goose/v3"

	sqlassets "github.com/Javier0703/iron/backend/sql"
)

// Pinger abstracts database connectivity checks for health endpoints and tests.
type Pinger interface {
	Ping(ctx context.Context) error
}

// PoolOptions configures pgxpool connection bounds.
type PoolOptions struct {
	MaxConns        int32
	MinConns        int32
	MaxConnLifetime time.Duration
}

// NewPool initializes and verifies a PostgreSQL 16 connection pool using pgx/v5.
func NewPool(ctx context.Context, dsn string, opts PoolOptions) (*pgxpool.Pool, error) {
	poolCfg, err := pgxpool.ParseConfig(dsn)
	if err != nil {
		return nil, fmt.Errorf("database.NewPool parse dsn: %w", err)
	}

	if opts.MaxConns > 0 {
		poolCfg.MaxConns = opts.MaxConns
	}
	if opts.MinConns >= 0 {
		poolCfg.MinConns = opts.MinConns
	}
	if opts.MaxConnLifetime > 0 {
		poolCfg.MaxConnLifetime = opts.MaxConnLifetime
	}
	poolCfg.MaxConnIdleTime = 5 * time.Minute
	poolCfg.HealthCheckPeriod = 30 * time.Second
	if poolCfg.ConnConfig.RuntimeParams == nil {
		poolCfg.ConnConfig.RuntimeParams = make(map[string]string)
	}
	poolCfg.ConnConfig.RuntimeParams["TimeZone"] = "UTC"

	pool, err := pgxpool.NewWithConfig(ctx, poolCfg)
	if err != nil {
		return nil, fmt.Errorf("database.NewPool create pool: %w", err)
	}

	pingCtx, cancel := context.WithTimeout(ctx, 5*time.Second)
	defer cancel()

	if err := pool.Ping(pingCtx); err != nil {
		pool.Close()
		return nil, fmt.Errorf("database.NewPool initial ping: %w", err)
	}

	return pool, nil
}

// RunMigrations executes goose commands ("up", "down", "reset", "status", "version") against pool.
func RunMigrations(ctx context.Context, pool *pgxpool.Pool, action string) (runErr error) {
	goose.SetBaseFS(sqlassets.MigrationsFS)
	if err := goose.SetDialect("postgres"); err != nil {
		return fmt.Errorf("database.RunMigrations set dialect: %w", err)
	}

	stdDB := stdlib.OpenDBFromPool(pool)
	defer func() {
		if closeErr := stdDB.Close(); closeErr != nil {
			runErr = errors.Join(runErr, fmt.Errorf("database.RunMigrations close stdlib db: %w", closeErr))
		}
	}()

	const dir = "migrations"
	switch action {
	case "up":
		if err := goose.UpContext(ctx, stdDB, dir); err != nil {
			return fmt.Errorf("database.RunMigrations up: %w", err)
		}
	case "down":
		if err := goose.DownContext(ctx, stdDB, dir); err != nil {
			return fmt.Errorf("database.RunMigrations down: %w", err)
		}
	case "down-all":
		if err := goose.DownToContext(ctx, stdDB, dir, 0); err != nil {
			return fmt.Errorf("database.RunMigrations down-all: %w", err)
		}
	case "reset":
		if err := goose.ResetContext(ctx, stdDB, dir); err != nil {
			return fmt.Errorf("database.RunMigrations reset: %w", err)
		}
	case "status":
		if err := goose.StatusContext(ctx, stdDB, dir); err != nil {
			return fmt.Errorf("database.RunMigrations status: %w", err)
		}
	case "version":
		if err := goose.VersionContext(ctx, stdDB, dir); err != nil {
			return fmt.Errorf("database.RunMigrations version: %w", err)
		}
	default:
		return fmt.Errorf("database.RunMigrations: unsupported action %q", action)
	}

	return nil
}
