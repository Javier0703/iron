package repo

import (
	"context"
	"errors"
	"fmt"

	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/Javier0703/iron/backend/internal/modules/training/internal/db"
	"github.com/Javier0703/iron/backend/internal/platform/database"
)

// Store encapsulates private sqlc query access for the training module.
type Store struct {
	pool    *pgxpool.Pool
	queries *db.Queries
}

// NewStore constructs a training Store backed by pgx/v5 and sqlc.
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

// ExecuteSeedSQL executes a static idempotent seed SQL script inside a PostgreSQL transaction.
func (s *Store) ExecuteSeedSQL(ctx context.Context, sqlText string) error {
	return database.RunInTx(ctx, s.pool, func(txCtx context.Context) error {
		tx, ok := database.TxFromContext(txCtx)
		if !ok {
			return errors.New("training.ExecuteSeedSQL: missing transaction")
		}
		if _, err := tx.Exec(txCtx, sqlText); err != nil {
			return fmt.Errorf("training.ExecuteSeedSQL exec: %w", err)
		}
		return nil
	})
}
