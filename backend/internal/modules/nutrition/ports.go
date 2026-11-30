package nutrition

import (
	"context"
	"time"

	"github.com/google/uuid"
)

// DailyHydrationReader exposes daily SI hydration totals (ml) to summary projections.
type DailyHydrationReader interface {
	GetDailyWaterTotalMl(ctx context.Context, userID uuid.UUID, date time.Time) (int64, error)
}
