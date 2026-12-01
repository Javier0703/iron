package repo

import (
	"context"

	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/Javier0703/iron/backend/internal/modules/nutrition/internal/db"
	"github.com/Javier0703/iron/backend/internal/platform/database"
)

// Store encapsulates private sqlc query access for the nutrition module.
type Store struct {
	queries *db.Queries
}

// NewStore constructs a nutrition Store backed by pgx/v5 and sqlc.
func NewStore(pool *pgxpool.Pool) *Store {
	return &Store{queries: db.New(pool)}
}

// Queries returns transaction-scoped sqlc Queries when a pgx.Tx is active in ctx.
func (s *Store) Queries(ctx context.Context) *db.Queries {
	if tx, ok := database.TxFromContext(ctx); ok {
		return s.queries.WithTx(tx)
	}
	return s.queries
}
