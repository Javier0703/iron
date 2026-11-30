package users_test

import (
	"errors"
	"testing"

	"github.com/google/uuid"

	"github.com/Javier0703/iron/backend/internal/modules/users"
)

func TestEntitlementQuotaEnforcesFreeTierLimits(t *testing.T) {
	freeQuota := users.EntitlementQuota{
		UserID:   uuid.New(),
		PlanTier: users.PlanTierFree,
	}

	if err := freeQuota.ValidateCustomExerciseCreation(5); err != nil {
		t.Fatalf("expected 5 custom exercises to be allowed on free tier, got %v", err)
	}
	if err := freeQuota.ValidateCustomExerciseCreation(6); !errors.Is(err, users.ErrEntitlementLimitReached) {
		t.Fatalf("expected 6 custom exercises to hit limit, got %v", err)
	}

	if err := freeQuota.ValidateCustomWorkoutCreation(3); err != nil {
		t.Fatalf("expected 3 custom workouts to be allowed on free tier, got %v", err)
	}
	if err := freeQuota.ValidateCustomWorkoutCreation(4); !errors.Is(err, users.ErrEntitlementLimitReached) {
		t.Fatalf("expected 4 custom workouts to hit limit, got %v", err)
	}
}

func TestEntitlementQuotaAllowsUnlimitedOnVIP(t *testing.T) {
	vipQuota := users.EntitlementQuota{
		UserID:   uuid.New(),
		PlanTier: users.PlanTierVIP,
	}

	if err := vipQuota.ValidateCustomExerciseCreation(250); err != nil {
		t.Fatalf("expected VIP to bypass exercise limit, got %v", err)
	}
	if err := vipQuota.ValidateCustomWorkoutCreation(250); err != nil {
		t.Fatalf("expected VIP to bypass workout limit, got %v", err)
	}
}
