package social

import (
	"context"

	"github.com/google/uuid"
)

// RelationshipReader exposes follow-graph lookups without coupling to training internals.
type RelationshipReader interface {
	IsFollowing(ctx context.Context, viewerID, targetUserID uuid.UUID) (bool, error)
}
