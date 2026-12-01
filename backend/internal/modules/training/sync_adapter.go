package training

import (
	"context"
	"encoding/json"
	"errors"
	"strings"
	"time"
	"unicode/utf8"

	"github.com/google/uuid"

	"github.com/Javier0703/iron/backend/internal/modules/sync"
	"github.com/Javier0703/iron/backend/internal/modules/users"
	"github.com/Javier0703/iron/backend/internal/platform/database"
	"github.com/Javier0703/iron/backend/internal/platform/timeutil"
)

var (
	validMuscles      = map[string]struct{}{"chest": {}, "back": {}, "legs": {}, "quads": {}, "hamstrings": {}, "glutes": {}, "shoulders": {}, "arms": {}, "biceps": {}, "triceps": {}, "core": {}}
	validEquipments   = map[string]struct{}{"dumbbells": {}, "barbell": {}, "machine": {}, "cable": {}, "bodyweight": {}, "kettlebell": {}, "other": {}}
	validTrackingType = map[string]struct{}{"weight_reps": {}, "reps_only": {}, "duration": {}}
	validCategories   = map[string]struct{}{"chest": {}, "back": {}, "legs": {}, "shoulders": {}, "arms": {}, "core": {}, "calves": {}, "cardio": {}, "other": {}}
)

// SyncHandlers returns the 6 EntitySyncHandlers owned by the training module.
func SyncHandlers(repo RepositoryPort, entitlements users.EntitlementReader) []sync.EntitySyncHandler {
	return []sync.EntitySyncHandler{
		&exerciseSyncHandler{repo: repo, entitlements: entitlements},
		&trainingPlanSyncHandler{repo: repo},
		&workoutTemplateSyncHandler{repo: repo, entitlements: entitlements},
		&workoutSessionSyncHandler{repo: repo},
		&workoutSetSyncHandler{repo: repo},
		&personalRecordSyncHandler{repo: repo},
	}
}

func clampLimit(limit int) int32 {
	if limit < 1 {
		return 1
	}
	if limit > 500 {
		return 500
	}
	return int32(limit) //nolint:gosec // bounded 1..500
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

// -----------------------------------------------------------------------------
// 1. exercise (user custom exercises; system wger exercises are read-only)
// -----------------------------------------------------------------------------

type exerciseSyncHandler struct {
	repo         RepositoryPort
	entitlements users.EntitlementReader
}

func (h *exerciseSyncHandler) EntityType() string { return sync.EntityExercise }

func (h *exerciseSyncHandler) ApplyOperation(ctx context.Context, userID uuid.UUID, op sync.PushOperation) (sync.PushResultItem, error) {
	existing, found, err := h.repo.GetExerciseByID(ctx, op.EntityID)
	if err != nil {
		return sync.PushResultItem{}, err
	}
	if found {
		if existing.OwnerUserID == nil || *existing.OwnerUserID != userID {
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
		deleted, ok, delErr := h.repo.SoftDeleteCustomExerciseSync(ctx, op.EntityID, userID, incomingTS)
		if delErr != nil {
			return sync.PushResultItem{}, delErr
		}
		if !ok {
			return sync.NewRejectedResult(op, "FORBIDDEN"), nil
		}
		return sync.NewAppliedResult(op, deleted.Version, deleted.UpdatedAtMs, nil), nil
	}

	// Free-tier quota enforcement on newly created custom exercises.
	if !found && h.entitlements != nil {
		quota, qErr := h.entitlements.GetEntitlementQuota(ctx, userID)
		if qErr != nil {
			return sync.PushResultItem{}, qErr
		}
		cnt, cErr := h.repo.CountUserCustomExercises(ctx, userID)
		if cErr != nil {
			return sync.PushResultItem{}, cErr
		}
		if limitErr := quota.ValidateCustomExerciseCreation(cnt); errors.Is(limitErr, users.ErrEntitlementLimitReached) {
			return sync.NewRejectedResult(op, "ENTITLEMENT_LIMIT_REACHED"), nil
		}
	}

	var payload struct {
		Name              string   `json:"name"`
		NameES            *string  `json:"name_es"`
		NameEN            *string  `json:"name_en"`
		Category          *string  `json:"category"`
		Equipment         string   `json:"equipment"`
		PrimaryMuscle     string   `json:"primary_muscle"`
		SecondaryMuscles  []string `json:"secondary_muscles"`
		FrontAnatomyZones []string `json:"front_anatomy_zones"`
		BackAnatomyZones  []string `json:"back_anatomy_zones"`
		TrackingType      string   `json:"tracking_type"`
		Notes             *string  `json:"notes"`
		CreatedAtMs       *int64   `json:"created_at_ms"`
	}
	if len(op.Payload) == 0 || json.Unmarshal(op.Payload, &payload) != nil {
		return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
	}
	name := strings.TrimSpace(payload.Name)
	if utf8.RuneCountInString(name) < 1 || utf8.RuneCountInString(name) > 120 {
		return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
	}
	if payload.NameES != nil {
		trimmed := strings.TrimSpace(*payload.NameES)
		if utf8.RuneCountInString(trimmed) > 120 {
			return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
		}
		payload.NameES = &trimmed
	}
	if payload.NameEN != nil {
		trimmed := strings.TrimSpace(*payload.NameEN)
		if utf8.RuneCountInString(trimmed) > 120 {
			return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
		}
		payload.NameEN = &trimmed
	}
	if payload.Category != nil && *payload.Category != "" {
		if _, ok := validCategories[*payload.Category]; !ok {
			return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
		}
	}
	if payload.Notes != nil {
		trimmed := strings.TrimSpace(*payload.Notes)
		if utf8.RuneCountInString(trimmed) > 1000 {
			return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
		}
		payload.Notes = &trimmed
	}
	if _, ok := validEquipments[payload.Equipment]; !ok {
		return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
	}
	if _, ok := validMuscles[payload.PrimaryMuscle]; !ok {
		return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
	}
	for _, sm := range payload.SecondaryMuscles {
		if _, ok := validMuscles[sm]; !ok {
			return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
		}
	}
	tt := payload.TrackingType
	if tt == "" {
		tt = "weight_reps"
	}
	if _, ok := validTrackingType[tt]; !ok {
		return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
	}

	createdTS := incomingTS
	if payload.CreatedAtMs != nil && *payload.CreatedAtMs > 0 {
		createdTS = timeutil.FromUnixMilli(*payload.CreatedAtMs)
	}

	saved, saveErr := h.repo.UpsertCustomExerciseSync(ctx, userID, Exercise{
		ID:                op.EntityID,
		Name:              name,
		NameES:            payload.NameES,
		NameEN:            payload.NameEN,
		Category:          payload.Category,
		Equipment:         payload.Equipment,
		PrimaryMuscle:     payload.PrimaryMuscle,
		SecondaryMuscles:  payload.SecondaryMuscles,
		FrontAnatomyZones: payload.FrontAnatomyZones,
		BackAnatomyZones:  payload.BackAnatomyZones,
		TrackingType:      tt,
		Notes:             payload.Notes,
	}, createdTS, incomingTS)
	if saveErr != nil {
		return sync.PushResultItem{}, saveErr
	}
	return sync.NewAppliedResult(op, saved.Version, saved.UpdatedAtMs, toMap(saved)), nil
}

func (h *exerciseSyncHandler) PullChanges(ctx context.Context, userID uuid.UUID, cursorTS time.Time, cursorID uuid.UUID, limit int) ([]sync.ChangeRecord, error) {
	rows, err := h.repo.PullUserExerciseChanges(ctx, userID, cursorTS, cursorID, clampLimit(limit))
	if err != nil {
		return nil, err
	}
	out := make([]sync.ChangeRecord, 0, len(rows))
	for _, row := range rows {
		out = append(out, sync.NewChangeRecord(sync.EntityExercise, row.ID, row.Version, row.UpdatedAtMs, row.DeletedAtMs, toMap(row)))
	}
	return out, nil
}

// -----------------------------------------------------------------------------
// 2. training_plan
// -----------------------------------------------------------------------------

type trainingPlanSyncHandler struct{ repo RepositoryPort }

func (h *trainingPlanSyncHandler) EntityType() string { return sync.EntityTrainingPlan }

func (h *trainingPlanSyncHandler) ApplyOperation(ctx context.Context, userID uuid.UUID, op sync.PushOperation) (sync.PushResultItem, error) {
	existing, found, err := h.repo.GetTrainingPlanByID(ctx, op.EntityID)
	if err != nil {
		return sync.PushResultItem{}, err
	}
	if found {
		if existing.OwnerUserID == nil || *existing.OwnerUserID != userID {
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
		deleted, ok, delErr := h.repo.SoftDeleteTrainingPlanSync(ctx, op.EntityID, userID, incomingTS)
		if delErr != nil {
			return sync.PushResultItem{}, delErr
		}
		if !ok {
			return sync.NewRejectedResult(op, "FORBIDDEN"), nil
		}
		return sync.NewAppliedResult(op, deleted.Version, deleted.UpdatedAtMs, nil), nil
	}

	var payload struct {
		Name        string        `json:"name"`
		Goal        string        `json:"goal"`
		Level       string        `json:"level"`
		IsActive    bool          `json:"is_active"`
		Days        []PlanDaySync `json:"days"`
		CreatedAtMs *int64        `json:"created_at_ms"`
	}
	if len(op.Payload) == 0 || json.Unmarshal(op.Payload, &payload) != nil {
		return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
	}
	name := strings.TrimSpace(payload.Name)
	if utf8.RuneCountInString(name) < 1 || utf8.RuneCountInString(name) > 100 {
		return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
	}
	switch payload.Goal {
	case "hypertrophy", "strength", "cut", "general":
	default:
		return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
	}
	switch payload.Level {
	case "beginner", "intermediate", "advanced":
	default:
		return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
	}
	if len(payload.Days) != 7 {
		return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
	}
	seenDays := make(map[int]struct{}, 7)
	for _, d := range payload.Days {
		if d.ID == uuid.Nil || d.DayOfWeek < 1 || d.DayOfWeek > 7 {
			return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
		}
		if _, dup := seenDays[d.DayOfWeek]; dup {
			return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
		}
		seenDays[d.DayOfWeek] = struct{}{}
	}

	createdTS := incomingTS
	if payload.CreatedAtMs != nil && *payload.CreatedAtMs > 0 {
		createdTS = timeutil.FromUnixMilli(*payload.CreatedAtMs)
	}

	saved, saveErr := h.repo.UpsertTrainingPlanSync(ctx, userID, PlanSyncRecord{
		ID:       op.EntityID,
		Name:     name,
		Goal:     payload.Goal,
		Level:    payload.Level,
		IsActive: payload.IsActive,
		Days:     payload.Days,
	}, createdTS, incomingTS)
	if saveErr != nil {
		if database.IsForeignKeyViolation(saveErr) {
			return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
		}
		return sync.PushResultItem{}, saveErr
	}
	return sync.NewAppliedResult(op, saved.Version, saved.UpdatedAtMs, toMap(saved)), nil
}

func (h *trainingPlanSyncHandler) PullChanges(ctx context.Context, userID uuid.UUID, cursorTS time.Time, cursorID uuid.UUID, limit int) ([]sync.ChangeRecord, error) {
	rows, err := h.repo.PullTrainingPlanChanges(ctx, userID, cursorTS, cursorID, clampLimit(limit))
	if err != nil {
		return nil, err
	}
	out := make([]sync.ChangeRecord, 0, len(rows))
	for _, row := range rows {
		out = append(out, sync.NewChangeRecord(sync.EntityTrainingPlan, row.ID, row.Version, row.UpdatedAtMs, row.DeletedAtMs, toMap(row)))
	}
	return out, nil
}

// -----------------------------------------------------------------------------
// 3. workout_template
// -----------------------------------------------------------------------------

type workoutTemplateSyncHandler struct {
	repo         RepositoryPort
	entitlements users.EntitlementReader
}

func (h *workoutTemplateSyncHandler) EntityType() string { return sync.EntityWorkoutTemplate }

func (h *workoutTemplateSyncHandler) ApplyOperation(ctx context.Context, userID uuid.UUID, op sync.PushOperation) (sync.PushResultItem, error) {
	existing, ownerID, found, err := h.repo.GetWorkoutTemplateByID(ctx, op.EntityID)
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
		deleted, ok, delErr := h.repo.SoftDeleteWorkoutTemplateSync(ctx, op.EntityID, userID, incomingTS)
		if delErr != nil {
			return sync.PushResultItem{}, delErr
		}
		if !ok {
			return sync.NewRejectedResult(op, "FORBIDDEN"), nil
		}
		return sync.NewAppliedResult(op, deleted.Version, deleted.UpdatedAtMs, nil), nil
	}

	if !found && h.entitlements != nil {
		quota, qErr := h.entitlements.GetEntitlementQuota(ctx, userID)
		if qErr != nil {
			return sync.PushResultItem{}, qErr
		}
		cnt, cErr := h.repo.CountUserWorkoutTemplates(ctx, userID)
		if cErr != nil {
			return sync.PushResultItem{}, cErr
		}
		if limitErr := quota.ValidateCustomWorkoutCreation(cnt); errors.Is(limitErr, users.ErrEntitlementLimitReached) {
			return sync.NewRejectedResult(op, "ENTITLEMENT_LIMIT_REACHED"), nil
		}
	}

	var payload struct {
		Name                 string                        `json:"name"`
		Focus                string                        `json:"focus"`
		EstimatedDurationMin int32                         `json:"estimated_duration_min"`
		ClonedFromPostID     *uuid.UUID                    `json:"cloned_from_post_id"`
		Exercises            []WorkoutTemplateExerciseSync `json:"exercises"`
		CreatedAtMs          *int64                        `json:"created_at_ms"`
	}
	if len(op.Payload) == 0 || json.Unmarshal(op.Payload, &payload) != nil {
		return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
	}
	name := strings.TrimSpace(payload.Name)
	if utf8.RuneCountInString(name) < 1 || utf8.RuneCountInString(name) > 100 {
		return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
	}
	dur := payload.EstimatedDurationMin
	if dur == 0 {
		dur = 55
	}
	if dur < 5 || dur > 300 {
		return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
	}
	focus := strings.TrimSpace(payload.Focus)
	if focus == "" {
		focus = "general"
	}

	createdTS := incomingTS
	if payload.CreatedAtMs != nil && *payload.CreatedAtMs > 0 {
		createdTS = timeutil.FromUnixMilli(*payload.CreatedAtMs)
	}

	saved, saveErr := h.repo.UpsertWorkoutTemplateSync(ctx, userID, WorkoutTemplateSyncRecord{
		ID:                   op.EntityID,
		Name:                 name,
		Focus:                focus,
		EstimatedDurationMin: dur,
		ClonedFromPostID:     payload.ClonedFromPostID,
		Exercises:            payload.Exercises,
	}, createdTS, incomingTS)
	if saveErr != nil {
		if database.IsForeignKeyViolation(saveErr) {
			return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
		}
		return sync.PushResultItem{}, saveErr
	}
	return sync.NewAppliedResult(op, saved.Version, saved.UpdatedAtMs, toMap(saved)), nil
}

func (h *workoutTemplateSyncHandler) PullChanges(ctx context.Context, userID uuid.UUID, cursorTS time.Time, cursorID uuid.UUID, limit int) ([]sync.ChangeRecord, error) {
	rows, err := h.repo.PullWorkoutTemplateChanges(ctx, userID, cursorTS, cursorID, clampLimit(limit))
	if err != nil {
		return nil, err
	}
	out := make([]sync.ChangeRecord, 0, len(rows))
	for _, row := range rows {
		out = append(out, sync.NewChangeRecord(sync.EntityWorkoutTemplate, row.ID, row.Version, row.UpdatedAtMs, row.DeletedAtMs, toMap(row)))
	}
	return out, nil
}

// -----------------------------------------------------------------------------
// 4. workout_session
// -----------------------------------------------------------------------------

type workoutSessionSyncHandler struct{ repo RepositoryPort }

func (h *workoutSessionSyncHandler) EntityType() string { return sync.EntityWorkoutSession }

func (h *workoutSessionSyncHandler) ApplyOperation(ctx context.Context, userID uuid.UUID, op sync.PushOperation) (sync.PushResultItem, error) {
	existing, ownerID, found, err := h.repo.GetWorkoutSessionByID(ctx, op.EntityID)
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
		deleted, ok, delErr := h.repo.SoftDeleteWorkoutSessionSync(ctx, op.EntityID, userID, incomingTS)
		if delErr != nil {
			return sync.PushResultItem{}, delErr
		}
		if !ok {
			return sync.NewRejectedResult(op, "FORBIDDEN"), nil
		}
		return sync.NewAppliedResult(op, deleted.Version, deleted.UpdatedAtMs, nil), nil
	}

	var payload struct {
		Title             string     `json:"title"`
		Mode              string     `json:"mode"`
		Status            string     `json:"status"`
		PlanID            *uuid.UUID `json:"plan_id"`
		WorkoutTemplateID *uuid.UUID `json:"workout_template_id"`
		StartedAtMs       int64      `json:"started_at_ms"`
		EndedAtMs         *int64     `json:"ended_at_ms"`
		DurationSec       *int32     `json:"duration_sec"`
		TotalVolumeKg     float64    `json:"total_volume_kg"`
		EstimatedKcal     *int32     `json:"estimated_kcal"`
		PrCount           int32      `json:"pr_count"`
		Notes             *string    `json:"notes"`
		CreatedAtMs       *int64     `json:"created_at_ms"`
	}
	if len(op.Payload) == 0 || json.Unmarshal(op.Payload, &payload) != nil {
		return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
	}
	title := strings.TrimSpace(payload.Title)
	if utf8.RuneCountInString(title) < 1 || utf8.RuneCountInString(title) > 120 || payload.StartedAtMs <= 0 {
		return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
	}
	switch payload.Mode {
	case "plan_day", "template", "free":
	default:
		return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
	}
	switch payload.Status {
	case "in_progress", "completed", "discarded":
	default:
		return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
	}

	createdTS := incomingTS
	if payload.CreatedAtMs != nil && *payload.CreatedAtMs > 0 {
		createdTS = timeutil.FromUnixMilli(*payload.CreatedAtMs)
	}

	saved, saveErr := h.repo.UpsertWorkoutSessionSync(ctx, userID, WorkoutSessionSyncRecord{
		ID:                op.EntityID,
		Title:             title,
		Mode:              payload.Mode,
		Status:            payload.Status,
		PlanID:            payload.PlanID,
		WorkoutTemplateID: payload.WorkoutTemplateID,
		StartedAtMs:       payload.StartedAtMs,
		EndedAtMs:         payload.EndedAtMs,
		DurationSec:       payload.DurationSec,
		TotalVolumeKg:     payload.TotalVolumeKg,
		EstimatedKcal:     payload.EstimatedKcal,
		PrCount:           payload.PrCount,
		Notes:             payload.Notes,
	}, createdTS, incomingTS)
	if saveErr != nil {
		if database.IsForeignKeyViolation(saveErr) {
			return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
		}
		return sync.PushResultItem{}, saveErr
	}
	return sync.NewAppliedResult(op, saved.Version, saved.UpdatedAtMs, toMap(saved)), nil
}

func (h *workoutSessionSyncHandler) PullChanges(ctx context.Context, userID uuid.UUID, cursorTS time.Time, cursorID uuid.UUID, limit int) ([]sync.ChangeRecord, error) {
	rows, err := h.repo.PullWorkoutSessionChanges(ctx, userID, cursorTS, cursorID, clampLimit(limit))
	if err != nil {
		return nil, err
	}
	out := make([]sync.ChangeRecord, 0, len(rows))
	for _, row := range rows {
		out = append(out, sync.NewChangeRecord(sync.EntityWorkoutSession, row.ID, row.Version, row.UpdatedAtMs, row.DeletedAtMs, toMap(row)))
	}
	return out, nil
}

// -----------------------------------------------------------------------------
// 5. workout_set
// -----------------------------------------------------------------------------

type workoutSetSyncHandler struct{ repo RepositoryPort }

func (h *workoutSetSyncHandler) EntityType() string { return sync.EntityWorkoutSet }

func (h *workoutSetSyncHandler) ApplyOperation(ctx context.Context, userID uuid.UUID, op sync.PushOperation) (sync.PushResultItem, error) {
	existing, ownerID, found, err := h.repo.GetWorkoutSetByID(ctx, op.EntityID)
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
		deleted, ok, delErr := h.repo.SoftDeleteWorkoutSetSync(ctx, op.EntityID, userID, incomingTS)
		if delErr != nil {
			return sync.PushResultItem{}, delErr
		}
		if !ok {
			return sync.NewRejectedResult(op, "FORBIDDEN"), nil
		}
		return sync.NewAppliedResult(op, deleted.Version, deleted.UpdatedAtMs, nil), nil
	}

	var payload struct {
		SessionID      uuid.UUID `json:"session_id"`
		ExerciseID     uuid.UUID `json:"exercise_id"`
		ExerciseOrder  int       `json:"exercise_order"`
		SetNumber      int       `json:"set_number"`
		WeightKg       *float64  `json:"weight_kg"`
		Reps           *int32    `json:"reps"`
		DurationSec    *int32    `json:"duration_sec"`
		RestPlannedSec *int32    `json:"rest_planned_sec"`
		Rpe            *float64  `json:"rpe"`
		IsWarmup       bool      `json:"is_warmup"`
		IsCompleted    bool      `json:"is_completed"`
		IsPr           bool      `json:"is_pr"`
		CreatedAtMs    *int64    `json:"created_at_ms"`
	}
	if len(op.Payload) == 0 || json.Unmarshal(op.Payload, &payload) != nil {
		return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
	}
	if payload.SessionID == uuid.Nil || payload.ExerciseID == uuid.Nil || payload.SetNumber < 1 || payload.ExerciseOrder < 0 {
		return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
	}

	// Verify parent workout_session belongs to userID (Anti-IDOR).
	_, sessOwner, sessFound, sessErr := h.repo.GetWorkoutSessionByID(ctx, payload.SessionID)
	if sessErr != nil {
		return sync.PushResultItem{}, sessErr
	}
	if !sessFound {
		return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
	}
	if sessOwner != userID {
		return sync.NewRejectedResult(op, "FORBIDDEN"), nil
	}

	createdTS := incomingTS
	if payload.CreatedAtMs != nil && *payload.CreatedAtMs > 0 {
		createdTS = timeutil.FromUnixMilli(*payload.CreatedAtMs)
	}

	saved, saveErr := h.repo.UpsertWorkoutSetSync(ctx, userID, WorkoutSetSyncRecord{
		ID:             op.EntityID,
		SessionID:      payload.SessionID,
		ExerciseID:     payload.ExerciseID,
		ExerciseOrder:  payload.ExerciseOrder,
		SetNumber:      payload.SetNumber,
		WeightKg:       payload.WeightKg,
		Reps:           payload.Reps,
		DurationSec:    payload.DurationSec,
		RestPlannedSec: payload.RestPlannedSec,
		Rpe:            payload.Rpe,
		IsWarmup:       payload.IsWarmup,
		IsCompleted:    payload.IsCompleted,
		IsPr:           payload.IsPr,
	}, createdTS, incomingTS)
	if saveErr != nil {
		if database.IsForeignKeyViolation(saveErr) {
			return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
		}
		return sync.PushResultItem{}, saveErr
	}
	return sync.NewAppliedResult(op, saved.Version, saved.UpdatedAtMs, toMap(saved)), nil
}

func (h *workoutSetSyncHandler) PullChanges(ctx context.Context, userID uuid.UUID, cursorTS time.Time, cursorID uuid.UUID, limit int) ([]sync.ChangeRecord, error) {
	rows, err := h.repo.PullWorkoutSetChanges(ctx, userID, cursorTS, cursorID, clampLimit(limit))
	if err != nil {
		return nil, err
	}
	out := make([]sync.ChangeRecord, 0, len(rows))
	for _, row := range rows {
		out = append(out, sync.NewChangeRecord(sync.EntityWorkoutSet, row.ID, row.Version, row.UpdatedAtMs, row.DeletedAtMs, toMap(row)))
	}
	return out, nil
}

// -----------------------------------------------------------------------------
// 6. personal_record
// -----------------------------------------------------------------------------

type personalRecordSyncHandler struct{ repo RepositoryPort }

func (h *personalRecordSyncHandler) EntityType() string { return sync.EntityPersonalRecord }

func (h *personalRecordSyncHandler) ApplyOperation(ctx context.Context, userID uuid.UUID, op sync.PushOperation) (sync.PushResultItem, error) {
	existing, ownerID, found, err := h.repo.GetPersonalRecordByID(ctx, op.EntityID)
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
		deleted, ok, delErr := h.repo.SoftDeletePersonalRecordSync(ctx, op.EntityID, userID, incomingTS)
		if delErr != nil {
			return sync.PushResultItem{}, delErr
		}
		if !ok {
			return sync.NewRejectedResult(op, "FORBIDDEN"), nil
		}
		return sync.NewAppliedResult(op, deleted.Version, deleted.UpdatedAtMs, nil), nil
	}

	var payload struct {
		ExerciseID   uuid.UUID `json:"exercise_id"`
		SessionID    uuid.UUID `json:"session_id"`
		RecordType   string    `json:"record_type"`
		ValueKg      float64   `json:"value_kg"`
		AchievedAtMs int64     `json:"achieved_at_ms"`
		CreatedAtMs  *int64    `json:"created_at_ms"`
	}
	if len(op.Payload) == 0 || json.Unmarshal(op.Payload, &payload) != nil {
		return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
	}
	if payload.ExerciseID == uuid.Nil || payload.SessionID == uuid.Nil || payload.ValueKg < 0 || payload.AchievedAtMs <= 0 {
		return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
	}
	switch payload.RecordType {
	case "max_weight_kg", "estimated_1rm_kg", "max_volume_kg":
	default:
		return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
	}

	_, sessOwner, sessFound, sessErr := h.repo.GetWorkoutSessionByID(ctx, payload.SessionID)
	if sessErr != nil {
		return sync.PushResultItem{}, sessErr
	}
	if !sessFound {
		return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
	}
	if sessOwner != userID {
		return sync.NewRejectedResult(op, "FORBIDDEN"), nil
	}

	createdTS := incomingTS
	if payload.CreatedAtMs != nil && *payload.CreatedAtMs > 0 {
		createdTS = timeutil.FromUnixMilli(*payload.CreatedAtMs)
	}

	saved, saveErr := h.repo.UpsertPersonalRecordSync(ctx, userID, PersonalRecordSyncRecord{
		ID:           op.EntityID,
		ExerciseID:   payload.ExerciseID,
		SessionID:    payload.SessionID,
		RecordType:   payload.RecordType,
		ValueKg:      payload.ValueKg,
		AchievedAtMs: payload.AchievedAtMs,
	}, createdTS, incomingTS)
	if saveErr != nil {
		if database.IsForeignKeyViolation(saveErr) {
			return sync.NewRejectedResult(op, "VALIDATION_ERROR"), nil
		}
		return sync.PushResultItem{}, saveErr
	}
	return sync.NewAppliedResult(op, saved.Version, saved.UpdatedAtMs, toMap(saved)), nil
}

func (h *personalRecordSyncHandler) PullChanges(ctx context.Context, userID uuid.UUID, cursorTS time.Time, cursorID uuid.UUID, limit int) ([]sync.ChangeRecord, error) {
	rows, err := h.repo.PullPersonalRecordChanges(ctx, userID, cursorTS, cursorID, clampLimit(limit))
	if err != nil {
		return nil, err
	}
	out := make([]sync.ChangeRecord, 0, len(rows))
	for _, row := range rows {
		out = append(out, sync.NewChangeRecord(sync.EntityPersonalRecord, row.ID, row.Version, row.UpdatedAtMs, row.DeletedAtMs, toMap(row)))
	}
	return out, nil
}
