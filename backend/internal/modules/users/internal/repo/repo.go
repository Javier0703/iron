package repo

import (
	"context"

	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/Javier0703/iron/backend/internal/modules/users/internal/db"
	"github.com/Javier0703/iron/backend/internal/platform/database"
)

// Store encapsulates private sqlc query access for the users module.
type Store struct {
	pool    *pgxpool.Pool
	queries *db.Queries
}

// NewStore constructs a users Store backed by pgx/v5 and sqlc.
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

// Pool returns the underlying pgxpool.Pool for transaction orchestration.
func (s *Store) Pool() *pgxpool.Pool {
	return s.pool
}
