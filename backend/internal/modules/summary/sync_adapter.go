package summary

import (
	"context"
	"encoding/json"
	"time"

	"github.com/google/uuid"

	"github.com/Javier0703/iron/backend/internal/modules/sync"
	"github.com/Javier0703/iron/backend/internal/platform/database"
	"github.com/Javier0703/iron/backend/internal/platform/timeutil"
)

// ActivitySyncRecord represents a synced daily_activity_metrics entity payload.
type ActivitySyncRecord struct {
	ID             uuid.UUID `json:"id"`
	ActivityDate   string    `json:"activity_date"`
	StepsCount     int32     `json:"steps_count"`
	DistanceM      int32     `json:"distance_m"`
	StepsKcal      int32     `json:"steps_kcal"`
	ActiveMinutes  int32     `json:"active_minutes"`
	ExternalSource string    `json:"external_source"`
	Version        int32     `json:"version"`
	CreatedAtMs    int64     `json:"created_at_ms"`
	UpdatedAtMs    int64     `json:"updated_at_ms"`
	DeletedAtMs    *int64    `json:"deleted_at_ms"`
}

// SyncRepoPort abstracts summary repository operations needed by the sync adapter.
type SyncRepoPort interface {
	GetActivitySyncByID(ctx context.Context, id uuid.UUID) (ActivitySyncRecord, uuid.UUID, bool, error)
	UpsertActivitySync(ctx context.Context, userID uuid.UUID, rec ActivitySyncRecord, createdAt, updatedAt time.Time) (ActivitySyncRecord, error)
	SoftDeleteActivitySync(ctx context.Context, id, userID uuid.UUID, ts time.Time) (ActivitySyncRecord, bool, error)
	PullActivityChanges(ctx context.Context, userID uuid.UUID, cursorTS time.Time, cursorID uuid.UUID, limit int32) ([]ActivitySyncRecord, error)
}

// DailyActivitySyncHandler implements sync.EntitySyncHandler for daily_activity_metric.
type DailyActivitySyncHandler struct {
	repo SyncRepoPort
}

// NewDailyActivitySyncHandler constructs a sync handler for daily_activity_metric.
func NewDailyActivitySyncHandler(repo SyncRepoPort) *DailyActivitySyncHandler {
	return &DailyActivitySyncHandler{repo: repo}
}

// EntityType returns sync.EntityDailyActivityMetric.
func (h *DailyActivitySyncHandler) EntityType() string {
	return sync.EntityDailyActivityMetric
}

// ApplyOperation applies an UPSERT or DELETE for daily_activity_metric with strict user ownership and LWW checks.
func (h *DailyActivitySyncHandler) ApplyOperation(ctx context.Context, userID uuid.UUID, op sync.PushOperation) (sync.PushResultItem, error) {
	existing, ownerID, found, err := h.repo.GetActivitySyncByID(ctx, op.EntityID)
	if err != nil {
		return sync.PushResultItem{}, err
	}
	if found {
		if ownerID != userID {
			return sync.NewRejectedResult(op, "FORBIDDEN"), nil
		}
		if sync.IsStale(timeutil.FromUnixMilli(existing.UpdatedAtMs), existing.Version, op.ClientUpdatedAtMs, op.BaseVersion) {
			return sync.NewStaleResult(op, existing.Version, existing.UpdatedAtMs, toMap(existing)), nil
		}
	}

	incomingTS := timeutil.FromUnixMilli(op.ClientUpdatedAtMs)
	if op.OpType == sync.OpDelete {
		if !found {
			return sync.NewAppliedResult(op, 1, op.ClientUpdatedAtMs, nil), nil
		}
		deleted, ok, delErr := h.repo.SoftDeleteActivitySync(ctx, op.EntityID, userID, incomingTS)
		if delErr != nil {
			return sync.PushResultItem{}, delErr
		}
		if !ok {
			return sync.NewRejectedResult(op, "FORBIDDEN"), nil
		}
		return sync.NewAppliedResult(op, deleted.Version, deleted.UpdatedAtMs, nil), nil
	}

	var payload struct {
		ActivityDate   string `json:"activity_date"`
		StepsCount     int32  `json:"steps_count"`
		DistanceM      int32  `json:"distance_m"`
		StepsKcal      int32  `json:"steps_kcal"`
		ActiveMinutes  int32  `json:"active_minutes"`
		ExternalSource string `json:"external_source"`
		CreatedAtMs    *int64 `json:"created_at_ms"`
	}
	if len(op.Payload) == 0 || json.Unmarshal(op.Payload, &payload) != nil {
		return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
	}
	if _, dateErr := time.Parse("2006-01-02", payload.ActivityDate); dateErr != nil {
		return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
	}
	if payload.StepsCount < 0 || payload.DistanceM < 0 || payload.StepsKcal < 0 || payload.ActiveMinutes < 0 {
		return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
	}
	ext := payload.ExternalSource
	if ext == "" {
		ext = "manual"
	}
	if ext != "manual" && ext != "apple_health" && ext != "health_connect" {
		return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
	}

	createdTS := incomingTS
	if payload.CreatedAtMs != nil && *payload.CreatedAtMs > 0 {
		createdTS = timeutil.FromUnixMilli(*payload.CreatedAtMs)
	}

	saved, saveErr := h.repo.UpsertActivitySync(ctx, userID, ActivitySyncRecord{
		ID:             op.EntityID,
		ActivityDate:   payload.ActivityDate,
		StepsCount:     payload.StepsCount,
		DistanceM:      payload.DistanceM,
		StepsKcal:      payload.StepsKcal,
		ActiveMinutes:  payload.ActiveMinutes,
		ExternalSource: ext,
	}, createdTS, incomingTS)
	if saveErr != nil {
		if _, ok := database.IsUniqueViolation(saveErr); ok {
			return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
		}
		return sync.PushResultItem{}, saveErr
	}
	return sync.NewAppliedResult(op, saved.Version, saved.UpdatedAtMs, toMap(saved)), nil
}

// PullChanges returns incremental daily_activity_metric deltas after the cursor.
func (h *DailyActivitySyncHandler) PullChanges(ctx context.Context, userID uuid.UUID, cursorTS time.Time, cursorID uuid.UUID, limit int) ([]sync.ChangeRecord, error) {
	if limit < 1 {
		limit = 1
	}
	if limit > 500 {
		limit = 500
	}
	rows, err := h.repo.PullActivityChanges(ctx, userID, cursorTS, cursorID, int32(limit)) //nolint:gosec // bounded 1..500
	if err != nil {
		return nil, err
	}
	out := make([]sync.ChangeRecord, 0, len(rows))
	for _, row := range rows {
		out = append(out, sync.NewChangeRecord(sync.EntityDailyActivityMetric, row.ID, row.Version, row.UpdatedAtMs, row.DeletedAtMs, toMap(row)))
	}
	return out, nil
}

func toMap(v any) map[string]any {
	b, err := json.Marshal(v)
	if err != nil {
		return nil
	}
	var m map[string]any
	if err := json.Unmarshal(b, &m); err != nil {
		return nil
	}
	return m
}
