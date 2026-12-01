package sync

import (
	"context"
	"errors"
	"fmt"
	"sort"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/Javier0703/iron/backend/internal/platform/database"
	"github.com/Javier0703/iron/backend/internal/platform/timeutil"
)

// RepositoryPort abstracts idempotency persistence for the sync engine.
type RepositoryPort interface {
	Pool() *pgxpool.Pool
	GetOperationReceiptByID(ctx context.Context, operationID uuid.UUID) (OperationReceipt, bool, error)
	RecordOperation(ctx context.Context, receipt OperationReceipt) error
}

var errSavepointRejected = errors.New("sync operation rejected inside savepoint")

// Service orchestrates transactional idempotent /sync/push and incremental /sync/pull across modular entity handlers.
type Service struct {
	repo     RepositoryPort
	handlers map[string]EntitySyncHandler
	order    []string
	now      func() time.Time
}

// NewService constructs a sync Service with registered EntitySyncHandlers.
func NewService(repo RepositoryPort, handlers ...EntitySyncHandler) *Service {
	hMap := make(map[string]EntitySyncHandler, len(handlers))
	order := make([]string, 0, len(handlers))
	for _, h := range handlers {
		if h == nil {
			continue
		}
		et := h.EntityType()
		if _, exists := hMap[et]; !exists {
			order = append(order, et)
		}
		hMap[et] = h
	}
	return &Service{
		repo:     repo,
		handlers: hMap,
		order:    order,
		now:      timeutil.NowUTC,
	}
}

// Push validates and applies a batch of 1..100 offline client operations transactionally and idempotently.
func (s *Service) Push(ctx context.Context, userID uuid.UUID, operations []PushOperation) (PushResponse, error) {
	if len(operations) < 1 || len(operations) > 100 {
		return PushResponse{}, fmt.Errorf("%w: operations must contain between 1 and 100 items", ErrValidation)
	}
	for i, op := range operations {
		if op.OperationID == uuid.Nil {
			return PushResponse{}, fmt.Errorf("%w: operations[%d].operation_id is required", ErrValidation, i)
		}
		if op.EntityID == uuid.Nil {
			return PushResponse{}, fmt.Errorf("%w: operations[%d].entity_id is required", ErrValidation, i)
		}
		if op.OpType != OpUpsert && op.OpType != OpDelete {
			return PushResponse{}, fmt.Errorf("%w: operations[%d].op_type must be UPSERT or DELETE", ErrValidation, i)
		}
		if op.BaseVersion < 0 {
			return PushResponse{}, fmt.Errorf("%w: operations[%d].base_version must be >= 0", ErrValidation, i)
		}
		if op.ClientUpdatedAtMs <= 0 {
			return PushResponse{}, fmt.Errorf("%w: operations[%d].client_updated_at_ms must be positive", ErrValidation, i)
		}
		if _, ok := s.handlers[op.EntityType]; !ok {
			return PushResponse{}, fmt.Errorf("%w: unsupported entity_type %q", ErrValidation, op.EntityType)
		}
	}

	results := make([]PushResultItem, 0, len(operations))
	err := database.RunInTx(ctx, s.repo.Pool(), func(txCtx context.Context) error {
		for _, op := range operations {
			existing, found, lookupErr := s.repo.GetOperationReceiptByID(txCtx, op.OperationID)
			if lookupErr != nil {
				return lookupErr
			}
			if found {
				if existing.UserID != userID {
					// Cross-user operation_id collision: reject cleanly without leaking existing receipt.
					results = append(results, NewRejectedResult(op, "CONFLICT_OPERATION_ID"))
					continue
				}
				results = append(results, PushResultItem{
					OperationID:       op.OperationID,
					EntityID:          existing.EntityID,
					Status:            StatusDuplicateIgnored,
					ServerVersion:     existing.ServerVersion,
					ServerUpdatedAtMs: timeutil.ToUnixMilli(existing.ProcessedAt),
					ErrorCode:         nil,
					ServerSnapshot:    nil,
				})
				continue
			}

			handler := s.handlers[op.EntityType]
			var itemResult PushResultItem
			spErr := database.RunInTx(txCtx, s.repo.Pool(), func(spCtx context.Context) error {
				res, applyErr := handler.ApplyOperation(spCtx, userID, op)
				if applyErr != nil {
					return applyErr
				}
				itemResult = res
				if res.Status == StatusRejected {
					return errSavepointRejected
				}
				return nil
			})
			if spErr != nil && !errors.Is(spErr, errSavepointRejected) {
				return spErr
			}

			receiptTS := timeutil.TruncateMillisUTC(s.now())
			if itemResult.ServerUpdatedAtMs > 0 {
				receiptTS = timeutil.FromUnixMilli(itemResult.ServerUpdatedAtMs)
			}
			receiptStatus := itemResult.Status
			if receiptStatus != StatusApplied && receiptStatus != StatusStaleConflict && receiptStatus != StatusRejected {
				receiptStatus = StatusRejected
			}
			serverVer := itemResult.ServerVersion
			if serverVer < 1 {
				serverVer = 1
			}

			if recErr := s.repo.RecordOperation(txCtx, OperationReceipt{
				OperationID:   op.OperationID,
				UserID:        userID,
				EntityType:    op.EntityType,
				EntityID:      op.EntityID,
				OpType:        op.OpType,
				Status:        receiptStatus,
				ServerVersion: serverVer,
				ProcessedAt:   receiptTS,
			}); recErr != nil {
				return recErr
			}

			results = append(results, itemResult)
		}
		return nil
	})
	if err != nil {
		return PushResponse{}, err
	}

	return PushResponse{
		Results:      results,
		ServerTimeMs: timeutil.ToUnixMilli(s.now()),
	}, nil
}

// Pull returns incremental entity deltas and soft-delete tombstones strictly ordered by (updated_at, entity_id).
func (s *Service) Pull(ctx context.Context, userID uuid.UUID, cursorTS time.Time, cursorID uuid.UUID, limit int) (PullResponse, error) {
	if limit < 1 || limit > 500 {
		return PullResponse{}, fmt.Errorf("%w: limit must be between 1 and 500", ErrValidation)
	}

	normTS := timeutil.TruncateMillisUTC(cursorTS)
	perHandlerLimit := limit + 1
	combined := make([]ChangeRecord, 0, limit+1)

	for _, entityType := range s.order {
		h := s.handlers[entityType]
		items, err := h.PullChanges(ctx, userID, normTS, cursorID, perHandlerLimit)
		if err != nil {
			return PullResponse{}, err
		}
		combined = append(combined, items...)
	}

	sort.Slice(combined, func(i, j int) bool {
		if combined[i].UpdatedAtMs != combined[j].UpdatedAtMs {
			return combined[i].UpdatedAtMs < combined[j].UpdatedAtMs
		}
		if combined[i].EntityID != combined[j].EntityID {
			return combined[i].EntityID.String() < combined[j].EntityID.String()
		}
		return combined[i].EntityType < combined[j].EntityType
	})

	hasMore := false
	if len(combined) > limit {
		hasMore = true
		combined = combined[:limit]
	}

	var nextCursorTS *string
	var nextCursorID *uuid.UUID
	if len(combined) > 0 {
		last := combined[len(combined)-1]
		ts := last.UpdatedAt
		id := last.EntityID
		nextCursorTS = &ts
		nextCursorID = &id
	} else if !normTS.Equal(time.Unix(0, 0).UTC()) {
		ts := timeutil.FormatCursorISO(normTS)
		nextCursorTS = &ts
		if cursorID != uuid.Nil && cursorID != uuid.Max {
			id := cursorID
			nextCursorID = &id
		}
	}

	return PullResponse{
		Changes:      combined,
		NextCursorTS: nextCursorTS,
		NextCursorID: nextCursorID,
		HasMore:      hasMore,
		ServerTimeMs: timeutil.ToUnixMilli(s.now()),
	}, nil
}
