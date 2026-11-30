package training

import (
	"context"

	"github.com/google/uuid"
)

// QuotaCounter exposes user-owned custom resource counts for server-side entitlement checks.
type QuotaCounter interface {
	CountUserCustomExercises(ctx context.Context, userID uuid.UUID) (int64, error)
	CountUserWorkoutTemplates(ctx context.Context, userID uuid.UUID) (int64, error)
}
