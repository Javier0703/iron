package sync

import (
	"context"
	"errors"
	"fmt"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/Javier0703/iron/backend/internal/modules/sync/internal/db"
	"github.com/Javier0703/iron/backend/internal/modules/sync/internal/repo"
	"github.com/Javier0703/iron/backend/internal/platform/database"
	"github.com/Javier0703/iron/backend/internal/platform/timeutil"
)

// PostgresRepository implements RepositoryPort using PostgreSQL and sqlc.
type PostgresRepository struct {
	store *repo.Store
}

// NewPostgresRepository constructs a sync PostgresRepository backed by pgx/v5 and sqlc.
func NewPostgresRepository(pool *pgxpool.Pool) *PostgresRepository {
	return &PostgresRepository{store: repo.NewStore(pool)}
}

// Pool returns the underlying pgxpool.Pool for transaction management.
func (r *PostgresRepository) Pool() *pgxpool.Pool {
	return r.store.Pool()
}

// GetOperationReceiptByID retrieves a previously recorded sync operation receipt by operation_id.
func (r *PostgresRepository) GetOperationReceiptByID(ctx context.Context, operationID uuid.UUID) (OperationReceipt, bool, error) {
	row, err := r.store.Queries(ctx).GetSyncOperationReceiptByID(ctx, operationID)
	if err != nil {
		if errors.Is(err, pgx.ErrNoRows) {
			return OperationReceipt{}, false, nil
		}
		return OperationReceipt{}, false, fmt.Errorf("sync.GetOperationReceiptByID: %w", err)
	}
	return OperationReceipt{
		OperationID:   row.OperationID,
		UserID:        row.UserID,
		EntityType:    row.EntityType,
		EntityID:      row.EntityID,
		OpType:        row.OpType,
		Status:        row.Status,
		ServerVersion: row.ServerVersion,
		ProcessedAt:   timeutil.TruncateMillisUTC(row.ProcessedAt.Time),
	}, true, nil
}

// RecordOperation inserts an idempotent operation receipt.
func (r *PostgresRepository) RecordOperation(ctx context.Context, receipt OperationReceipt) error {
	ts := receipt.ProcessedAt
	if ts.IsZero() {
		ts = timeutil.NowUTC()
	}
	err := r.store.Queries(ctx).InsertSyncOperationReceipt(ctx, db.InsertSyncOperationReceiptParams{
		OperationID:   receipt.OperationID,
		UserID:        receipt.UserID,
		EntityType:    receipt.EntityType,
		EntityID:      receipt.EntityID,
		OpType:        receipt.OpType,
		Status:        receipt.Status,
		ServerVersion: receipt.ServerVersion,
		ProcessedAt:   database.TimestamptzFromTime(ts),
	})
	if err != nil {
		return fmt.Errorf("sync.RecordOperation: %w", err)
	}
	return nil
}
