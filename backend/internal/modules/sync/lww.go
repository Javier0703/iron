package sync

import (
	"time"

	"github.com/google/uuid"

	"github.com/Javier0703/iron/backend/internal/platform/timeutil"
)

// IsStale evaluates Last-Write-Wins conflict resolution at exact UTC millisecond resolution.
func IsStale(existingUpdatedAt time.Time, existingVersion int32, clientUpdatedAtMs int64, baseVersion int) bool {
	serverTS := timeutil.TruncateMillisUTC(existingUpdatedAt)
	incomingTS := timeutil.FromUnixMilli(clientUpdatedAtMs)
	if incomingTS.Before(serverTS) {
		return true
	}
	if incomingTS.Equal(serverTS) && baseVersion > 0 && int32(baseVersion) < existingVersion { //nolint:gosec // bounded version comparison
		return true
	}
	return false
}

// NewRejectedResult builds a standardized rejected PushResultItem.
func NewRejectedResult(op PushOperation, code string) PushResultItem {
	return PushResultItem{
		OperationID:       op.OperationID,
		EntityID:          op.EntityID,
		Status:            StatusRejected,
		ServerVersion:     0,
		ServerUpdatedAtMs: 0,
		ErrorCode:         &code,
		ServerSnapshot:    nil,
	}
}

// NewStaleResult builds a standardized stale_conflict PushResultItem containing the authoritative server snapshot.
func NewStaleResult(op PushOperation, version int32, updatedAtMs int64, snapshot map[string]any) PushResultItem {
	return PushResultItem{
		OperationID:       op.OperationID,
		EntityID:          op.EntityID,
		Status:            StatusStaleConflict,
		ServerVersion:     version,
		ServerUpdatedAtMs: updatedAtMs,
		ErrorCode:         nil,
		ServerSnapshot:    snapshot,
	}
}

// NewAppliedResult builds a standardized applied PushResultItem.
func NewAppliedResult(op PushOperation, version int32, updatedAtMs int64, snapshot map[string]any) PushResultItem {
	return PushResultItem{
		OperationID:       op.OperationID,
		EntityID:          op.EntityID,
		Status:            StatusApplied,
		ServerVersion:     version,
		ServerUpdatedAtMs: updatedAtMs,
		ErrorCode:         nil,
		ServerSnapshot:    snapshot,
	}
}

// NewChangeRecord builds a ChangeRecord using exact RFC3339Milli formatting and tombstone visibility.
func NewChangeRecord(entityType string, entityID uuid.UUID, version int32, updatedAtMs int64, deletedAtMs *int64, data map[string]any) ChangeRecord {
	isDeleted := deletedAtMs != nil
	if isDeleted {
		data = nil
	}
	return ChangeRecord{
		EntityType:  entityType,
		EntityID:    entityID,
		Version:     version,
		UpdatedAt:   timeutil.FormatCursorISO(timeutil.FromUnixMilli(updatedAtMs)),
		UpdatedAtMs: updatedAtMs,
		DeletedAtMs: deletedAtMs,
		IsDeleted:   isDeleted,
		Data:        data,
	}
}
