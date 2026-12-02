package repo

import (
	"context"
	"errors"
	"fmt"

	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/Javier0703/iron/backend/internal/modules/nutrition/internal/db"
	"github.com/Javier0703/iron/backend/internal/platform/database"
)

// Store encapsulates private sqlc query access for the nutrition module.
type Store struct {
	pool    *pgxpool.Pool
	queries *db.Queries
}

// NewStore constructs a nutrition Store backed by pgx/v5 and sqlc.
func NewStore(pool *pgxpool.Pool) *Store {
	return &Store{
		pool:    pool,
		queries: db.New(pool),
	}
}

// Queries returns transaction-scoped sqlc Queries when a pgx.Tx is active in ctx.
func (s *Store) Queries(ctx context.Context) *db.Queries {
	if tx, ok := database.TxFromContext(ctx); ok {
		return s.queries.WithTx(tx)
	}
	return s.queries
}

// RunInTx executes fn inside a PostgreSQL transaction or nested savepoint when one is already active in ctx.
func (s *Store) RunInTx(ctx context.Context, fn func(ctx context.Context) error) error {
	return database.RunInTx(ctx, s.pool, fn)
}

// ExecuteSeedSQL executes a static idempotent seed SQL script inside a PostgreSQL transaction.
func (s *Store) ExecuteSeedSQL(ctx context.Context, sqlText string) error {
	return database.RunInTx(ctx, s.pool, func(txCtx context.Context) error {
		tx, ok := database.TxFromContext(txCtx)
		if !ok {
			return errors.New("nutrition.ExecuteSeedSQL: missing transaction")
		}
		if _, err := tx.Exec(txCtx, sqlText); err != nil {
			return fmt.Errorf("nutrition.ExecuteSeedSQL exec: %w", err)
		}
		return nil
	})
}
