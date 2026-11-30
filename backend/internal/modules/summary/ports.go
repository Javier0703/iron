package summary

import (
	"context"
	"time"

	"github.com/google/uuid"
)

// DailyActivitySnapshot holds SI non-workout activity metrics for a given day.
type DailyActivitySnapshot struct {
	StepsCount    int32
	DistanceM     int32
	StepsKcal     int32
	ActiveMinutes int32
}

// ActivityReader exposes daily step/activity snapshots for summary energy balance.
type ActivityReader interface {
	GetDailyActivity(ctx context.Context, userID uuid.UUID, date time.Time) (DailyActivitySnapshot, error)
}
