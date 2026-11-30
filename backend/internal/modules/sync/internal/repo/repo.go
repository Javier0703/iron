package repo

import (
	"context"
	"fmt"

	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/Javier0703/iron/backend/internal/modules/sync"
	"github.com/Javier0703/iron/backend/internal/modules/sync/internal/db"
)

// Repository encapsulates PostgreSQL access for the sync module.
type Repository struct {
	queries *db.Queries
}

// New constructs a sync Repository backed by pgx/v5 and sqlc.
func New(pool *pgxpool.Pool) *Repository {
	return &Repository{queries: db.New(pool)}
}

// RecordOperation inserts an idempotent operation receipt.
func (r *Repository) RecordOperation(ctx context.Context, receipt sync.OperationReceipt) error {
	err := r.queries.InsertSyncOperationReceipt(ctx, db.InsertSyncOperationReceiptParams{
		OperationID:   receipt.OperationID,
		UserID:        receipt.UserID,
		EntityType:    receipt.EntityType,
		EntityID:      receipt.EntityID,
		OpType:        receipt.OpType,
		Status:        receipt.Status,
		ServerVersion: receipt.ServerVersion,
	})
	if err != nil {
		return fmt.Errorf("sync.RecordOperation: %w", err)
	}
	return nil
}
