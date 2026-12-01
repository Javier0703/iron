package database

import (
	"context"
	"os"
	"strings"
	"testing"
	"time"

	"github.com/jackc/pgx/v5/pgxpool"
)

const (
	// AdvisoryLockSchemaID coordinates shared/exclusive PostgreSQL schema lifecycle access across parallel test packages.
	AdvisoryLockSchemaID int64 = 72839104
	// AdvisoryLockMigrateID serializes idempotent up-migrations across concurrent test suites.
	AdvisoryLockMigrateID int64 = 72839105
)

// OpenTestPool connects to PostgreSQL using TEST_DATABASE_URL or DATABASE_URL, acquires a shared schema lock,
// and ensures goose migrations are applied before returning the pool.
func OpenTestPool(t *testing.T) *pgxpool.Pool {
	t.Helper()

	dsn := strings.TrimSpace(os.Getenv("TEST_DATABASE_URL"))
	if dsn == "" {
		dsn = strings.TrimSpace(os.Getenv("DATABASE_URL"))
	}
	if dsn == "" {
		t.Skip("skipping live PostgreSQL integration test: TEST_DATABASE_URL / DATABASE_URL not set")
	}

	ctx, cancel := context.WithTimeout(context.Background(), 30*time.Second)
	defer cancel()

	pool, err := NewPool(ctx, dsn, PoolOptions{MaxConns: 6, MinConns: 1})
	if err != nil {
		t.Fatalf("connect PostgreSQL: %v", err)
	}
	t.Cleanup(pool.Close)

	lockConn, err := pool.Acquire(ctx)
	if err != nil {
		t.Fatalf("acquire schema advisory lock conn: %v", err)
	}
	if _, err := lockConn.Exec(ctx, `SELECT pg_advisory_lock_shared($1)`, AdvisoryLockSchemaID); err != nil {
		lockConn.Release()
		t.Fatalf("acquire shared schema advisory lock: %v", err)
	}
	t.Cleanup(func() {
		unlockCtx, unlockCancel := context.WithTimeout(context.Background(), 5*time.Second)
		defer unlockCancel()
		if _, unlockErr := lockConn.Exec(unlockCtx, `SELECT pg_advisory_unlock_shared($1)`, AdvisoryLockSchemaID); unlockErr != nil {
			t.Errorf("release shared schema advisory lock: %v", unlockErr)
		}
		lockConn.Release()
	})

	migConn, err := pool.Acquire(ctx)
	if err != nil {
		t.Fatalf("acquire migration lock conn: %v", err)
	}
	if _, err := migConn.Exec(ctx, `SELECT pg_advisory_lock($1)`, AdvisoryLockMigrateID); err != nil {
		migConn.Release()
		t.Fatalf("acquire migration advisory lock: %v", err)
	}
	migErr := RunMigrations(ctx, pool, "up")
	_, unlockErr := migConn.Exec(ctx, `SELECT pg_advisory_unlock($1)`, AdvisoryLockMigrateID)
	migConn.Release()
	if migErr != nil {
		t.Fatalf("run goose migrations up: %v", migErr)
	}
	if unlockErr != nil {
		t.Fatalf("release migration advisory lock: %v", unlockErr)
	}

	return pool
}
