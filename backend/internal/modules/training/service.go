package training

import (
	"context"
	"crypto/sha256"
	"encoding/hex"
	"fmt"
	"strings"
	"time"
	"unicode/utf8"

	"github.com/google/uuid"

	"github.com/Javier0703/iron/backend/internal/platform/timeutil"
)

// Service exposes training catalog and exercise queries.
type Service struct {
	repo RepositoryPort
}

// NewService constructs a training Service.
func NewService(repo RepositoryPort) *Service {
	return &Service{repo: repo}
}

// ListExercises searches wger system exercises and the authenticated user's custom exercises with keyset pagination.
func (s *Service) ListExercises(ctx context.Context, userID uuid.UUID, filter CatalogFilter) (ExerciseListResponse, error) {
	if err := validateCatalogFilter(&filter, 50); err != nil {
		return ExerciseListResponse{}, err
	}
	if filter.Source != "" && filter.Source != "all" && filter.Source != "wger" && filter.Source != "user" {
		return ExerciseListResponse{}, fmt.Errorf("%w: invalid source filter", ErrValidation)
	}

	totalCount, err := s.repo.CountExercisesForUser(ctx, userID, filter)
	if err != nil {
		return ExerciseListResponse{}, err
	}

	items, err := s.repo.ListExercisesForUser(ctx, userID, filter, int32(filter.Limit+1)) //nolint:gosec // bounded 1..500
	if err != nil {
		return ExerciseListResponse{}, err
	}

	hasMore := false
	if len(items) > filter.Limit {
		hasMore = true
		items = items[:filter.Limit]
	}

	var nextTS *string
	var nextID *uuid.UUID
	if hasMore && len(items) > 0 {
		last := items[len(items)-1]
		ts := timeutil.FormatCursorISO(timeutil.FromUnixMilli(last.UpdatedAtMs))
		id := last.ID
		nextTS = &ts
		nextID = &id
	}

	return ExerciseListResponse{
		Items:        items,
		NextCursorTS: nextTS,
		NextCursorID: nextID,
		HasMore:      hasMore,
		TotalCount:   totalCount,
	}, nil
}

// GetExerciseCatalog returns a paginated, ETag-cacheable snapshot of the wger system exercise catalog.
func (s *Service) GetExerciseCatalog(ctx context.Context, filter CatalogFilter) (ExerciseCatalogResponse, error) {
	if err := validateCatalogFilter(&filter, 100); err != nil {
		return ExerciseCatalogResponse{}, err
	}

	summary, err := s.repo.GetCatalogSummary(ctx, filter)
	if err != nil {
		return ExerciseCatalogResponse{}, err
	}

	etag := computeCatalogETag(summary, filter)

	items, err := s.repo.ListCatalogExercises(ctx, filter, int32(filter.Limit+1)) //nolint:gosec // bounded 1..500
	if err != nil {
		return ExerciseCatalogResponse{}, err
	}

	hasMore := false
	if len(items) > filter.Limit {
		hasMore = true
		items = items[:filter.Limit]
	}

	var nextTS *string
	var nextID *uuid.UUID
	if len(items) > 0 {
		last := items[len(items)-1]
		ts := timeutil.FormatCursorISO(timeutil.FromUnixMilli(last.UpdatedAtMs))
		id := last.ID
		nextTS = &ts
		nextID = &id
	}

	return ExerciseCatalogResponse{
		Items:        items,
		NextCursorTS: nextTS,
		NextCursorID: nextID,
		HasMore:      hasMore,
		TotalCount:   summary.TotalCount,
		ETag:         etag,
	}, nil
}

// GetExerciseByID returns an exercise if it is a public wger exercise or owned by userID.
func (s *Service) GetExerciseByID(ctx context.Context, userID, exerciseID uuid.UUID) (Exercise, error) {
	return s.repo.GetExerciseByIDForUser(ctx, exerciseID, userID)
}

func validateCatalogFilter(filter *CatalogFilter, defaultLimit int) error {
	filter.Query = strings.TrimSpace(filter.Query)
	if utf8.RuneCountInString(filter.Query) > 120 {
		return fmt.Errorf("%w: query must be at most 120 characters", ErrValidation)
	}
	if filter.PrimaryMuscle != "" {
		if _, ok := validMuscles[filter.PrimaryMuscle]; !ok {
			return fmt.Errorf("%w: invalid primary_muscle", ErrValidation)
		}
	}
	if filter.Equipment != "" {
		if _, ok := validEquipments[filter.Equipment]; !ok {
			return fmt.Errorf("%w: invalid equipment", ErrValidation)
		}
	}
	if filter.Limit == 0 {
		filter.Limit = defaultLimit
	}
	if filter.Limit < 1 || filter.Limit > 500 {
		return fmt.Errorf("%w: limit must be between 1 and 500", ErrValidation)
	}
	if filter.CursorTS.IsZero() {
		filter.CursorTS = time.Unix(0, 0).UTC()
	} else {
		filter.CursorTS = timeutil.TruncateMillisUTC(filter.CursorTS)
	}
	return nil
}

func computeCatalogETag(summary CatalogSummary, filter CatalogFilter) string {
	raw := fmt.Sprintf("cnt=%d|max=%d|q=%s|m=%s|e=%s|cts=%d|cid=%s|lim=%d",
		summary.TotalCount,
		timeutil.ToUnixMilli(summary.MaxUpdatedAt),
		filter.Query,
		filter.PrimaryMuscle,
		filter.Equipment,
		timeutil.ToUnixMilli(filter.CursorTS),
		filter.CursorID.String(),
		filter.Limit,
	)
	sum := sha256.Sum256([]byte(raw))
	return `"` + hex.EncodeToString(sum[:16]) + `"`
}
