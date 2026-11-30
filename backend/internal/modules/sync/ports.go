package sync

import (
	"context"

	"github.com/google/uuid"
)

// OperationReceipt represents an idempotency record for /api/v1/sync/push.
type OperationReceipt struct {
	OperationID   uuid.UUID
	UserID        uuid.UUID
	EntityType    string
	EntityID      uuid.UUID
	OpType        string
	Status        string
	ServerVersion int32
}

// IdempotencyStore manages deduplication of offline client operations.
type IdempotencyStore interface {
	RecordOperation(ctx context.Context, receipt OperationReceipt) error
}
