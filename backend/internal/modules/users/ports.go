package users

import (
	"context"
	"errors"

	"github.com/google/uuid"
)

const (
	// PlanTierFree identifies the default free entitlement tier.
	PlanTierFree = "free"
	// PlanTierVIP identifies the IRON VIP unlimited entitlement tier.
	PlanTierVIP = "vip"

	// FreeMaxCustomExercises is the mandatory server-enforced limit on custom exercises for free users.
	FreeMaxCustomExercises = 6
	// FreeMaxCustomWorkouts is the mandatory server-enforced limit on custom workout templates for free users.
	FreeMaxCustomWorkouts = 4
)

// ErrEntitlementLimitReached is returned when a free-tier user exceeds their server quota.
var ErrEntitlementLimitReached = errors.New("entitlement limit reached for current plan tier")

// EntitlementQuota models server-enforced creation limits for a user.
type EntitlementQuota struct {
	UserID             uuid.UUID
	PlanTier           string
	MaxCustomExercises *int32
	MaxCustomWorkouts  *int32
}

// ValidateCustomExerciseCreation enforces the server-side custom exercise limit.
func (q EntitlementQuota) ValidateCustomExerciseCreation(currentCount int64) error {
	if q.PlanTier == PlanTierVIP {
		return nil
	}
	limit := int64(FreeMaxCustomExercises)
	if q.MaxCustomExercises != nil {
		limit = int64(*q.MaxCustomExercises)
	}
	if currentCount >= limit {
		return ErrEntitlementLimitReached
	}
	return nil
}

// ValidateCustomWorkoutCreation enforces the server-side custom workout template limit.
func (q EntitlementQuota) ValidateCustomWorkoutCreation(currentCount int64) error {
	if q.PlanTier == PlanTierVIP {
		return nil
	}
	limit := int64(FreeMaxCustomWorkouts)
	if q.MaxCustomWorkouts != nil {
		limit = int64(*q.MaxCustomWorkouts)
	}
	if currentCount >= limit {
		return ErrEntitlementLimitReached
	}
	return nil
}

// EntitlementReader exposes read-only entitlement checks to other modules (e.g. training, social).
type EntitlementReader interface {
	GetEntitlementQuota(ctx context.Context, userID uuid.UUID) (EntitlementQuota, error)
	IsHandleAvailable(ctx context.Context, handle string) (bool, error)
}
