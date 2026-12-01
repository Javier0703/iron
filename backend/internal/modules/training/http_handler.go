package training

import (
	"errors"
	"log/slog"
	"net/http"
	"regexp"
	"strconv"
	"strings"
	"time"

	"github.com/go-chi/chi/v5"
	"github.com/google/uuid"

	"github.com/Javier0703/iron/backend/internal/platform/httpx"
	"github.com/Javier0703/iron/backend/internal/platform/middleware"
	"github.com/Javier0703/iron/backend/internal/platform/timeutil"
)

var rfc3339MilliRx = regexp.MustCompile(`^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}\.\d{3}Z$`)

// HTTPHandler exposes training catalog and exercise endpoints under /api/v1/training.
type HTTPHandler struct {
	svc *Service
	log *slog.Logger
}

// NewHTTPHandler constructs a training HTTPHandler.
func NewHTTPHandler(svc *Service, log *slog.Logger) *HTTPHandler {
	return &HTTPHandler{svc: svc, log: log}
}

// RegisterRoutes mounts training exercise and catalog routes on the authenticated /training subrouter.
func (h *HTTPHandler) RegisterRoutes(r chi.Router) {
	r.Get("/exercises", h.listExercises)
	r.Get("/exercises/catalog", h.listExerciseCatalog)
	r.Get("/exercises/{exerciseId}", h.getExerciseByID)
}

func (h *HTTPHandler) listExercises(w http.ResponseWriter, r *http.Request) {
	userID, ok := middleware.GetAuthUserID(r.Context())
	if !ok {
		httpx.WriteError(w, h.log, http.StatusUnauthorized, "UNAUTHORIZED", "Authentication required.", middleware.GetRequestID(r.Context()), nil)
		return
	}

	filter, err := parseCatalogFilterFromQuery(r, 50)
	if err != nil {
		httpx.WriteError(w, h.log, http.StatusBadRequest, "VALIDATION_ERROR", err.Error(), middleware.GetRequestID(r.Context()), nil)
		return
	}
	filter.Source = strings.TrimSpace(r.URL.Query().Get("source"))

	resp, err := h.svc.ListExercises(r.Context(), userID, filter)
	if err != nil {
		h.writeDomainError(w, r, err)
		return
	}
	httpx.WriteJSON(w, h.log, http.StatusOK, resp)
}

func (h *HTTPHandler) listExerciseCatalog(w http.ResponseWriter, r *http.Request) {
	if _, ok := middleware.GetAuthUserID(r.Context()); !ok {
		httpx.WriteError(w, h.log, http.StatusUnauthorized, "UNAUTHORIZED", "Authentication required.", middleware.GetRequestID(r.Context()), nil)
		return
	}

	filter, err := parseCatalogFilterFromQuery(r, 100)
	if err != nil {
		httpx.WriteError(w, h.log, http.StatusBadRequest, "VALIDATION_ERROR", err.Error(), middleware.GetRequestID(r.Context()), nil)
		return
	}

	resp, err := h.svc.GetExerciseCatalog(r.Context(), filter)
	if err != nil {
		h.writeDomainError(w, r, err)
		return
	}

	w.Header().Set("ETag", resp.ETag)
	w.Header().Set("Cache-Control", "private, max-age=3600")
	w.Header().Add("Vary", "Authorization")

	if ifNoneMatch := strings.TrimSpace(r.Header.Get("If-None-Match")); ifNoneMatch != "" && etagMatches(ifNoneMatch, resp.ETag) {
		w.WriteHeader(http.StatusNotModified)
		return
	}

	httpx.WriteJSON(w, h.log, http.StatusOK, resp)
}

func (h *HTTPHandler) getExerciseByID(w http.ResponseWriter, r *http.Request) {
	userID, ok := middleware.GetAuthUserID(r.Context())
	if !ok {
		httpx.WriteError(w, h.log, http.StatusUnauthorized, "UNAUTHORIZED", "Authentication required.", middleware.GetRequestID(r.Context()), nil)
		return
	}
	exerciseID, err := httpx.ParseUUID(chi.URLParam(r, "exerciseId"))
	if err != nil {
		httpx.WriteError(w, h.log, http.StatusBadRequest, "VALIDATION_ERROR", "Invalid exerciseId UUID.", middleware.GetRequestID(r.Context()), nil)
		return
	}

	ex, err := h.svc.GetExerciseByID(r.Context(), userID, exerciseID)
	if err != nil {
		h.writeDomainError(w, r, err)
		return
	}
	httpx.WriteJSON(w, h.log, http.StatusOK, ex)
}

func parseCatalogFilterFromQuery(r *http.Request, defaultLimit int) (CatalogFilter, error) {
	q := r.URL.Query()
	rawSince := strings.TrimSpace(q.Get("since"))
	rawCursorTS := strings.TrimSpace(q.Get("cursor_ts"))
	if rawSince != "" && rawCursorTS != "" && rawSince != rawCursorTS {
		return CatalogFilter{}, errors.New("parameters 'since' and 'cursor_ts' cannot disagree")
	}
	effectiveTS := rawCursorTS
	if effectiveTS == "" {
		effectiveTS = rawSince
	}

	rawCursorID := strings.TrimSpace(q.Get("cursor_id"))
	if rawCursorID != "" && effectiveTS == "" {
		return CatalogFilter{}, errors.New("'cursor_id' requires 'cursor_ts' or 'since'")
	}

	cursorTS := time.Unix(0, 0).UTC()
	cursorID := uuid.Nil
	if effectiveTS != "" {
		if !rfc3339MilliRx.MatchString(effectiveTS) {
			return CatalogFilter{}, errors.New("cursor timestamp must match RFC3339Milli")
		}
		parsed, err := time.Parse(timeutil.RFC3339Milli, effectiveTS)
		if err != nil {
			return CatalogFilter{}, errors.New("invalid cursor timestamp")
		}
		cursorTS = timeutil.TruncateMillisUTC(parsed)
		if rawCursorID != "" {
			parsedID, idErr := httpx.ParseUUID(rawCursorID)
			if idErr != nil {
				return CatalogFilter{}, errors.New("invalid cursor_id UUID")
			}
			cursorID = parsedID
		} else {
			cursorID = uuid.Max
		}
	}

	limit := defaultLimit
	if rawLimit := strings.TrimSpace(q.Get("limit")); rawLimit != "" {
		v, err := strconv.Atoi(rawLimit)
		if err != nil || v < 1 || v > 500 {
			return CatalogFilter{}, errors.New("limit must be between 1 and 500")
		}
		limit = v
	}

	return CatalogFilter{
		Query:         strings.TrimSpace(q.Get("q")),
		PrimaryMuscle: strings.TrimSpace(q.Get("primary_muscle")),
		Equipment:     strings.TrimSpace(q.Get("equipment")),
		CursorTS:      cursorTS,
		CursorID:      cursorID,
		Limit:         limit,
	}, nil
}

func etagMatches(headerVal, currentETag string) bool {
	for _, part := range strings.Split(headerVal, ",") {
		trimmed := strings.TrimSpace(part)
		if trimmed == "*" || trimmed == currentETag || strings.TrimPrefix(trimmed, "W/") == currentETag {
			return true
		}
	}
	return false
}

func (h *HTTPHandler) writeDomainError(w http.ResponseWriter, r *http.Request, err error) {
	reqID := middleware.GetRequestID(r.Context())
	switch {
	case errors.Is(err, ErrValidation):
		httpx.WriteError(w, h.log, http.StatusBadRequest, "VALIDATION_ERROR", err.Error(), reqID, nil)
	case errors.Is(err, ErrNotFound):
		httpx.WriteError(w, h.log, http.StatusNotFound, "NOT_FOUND", "Requested exercise was not found.", reqID, nil)
	default:
		if h.log != nil {
			h.log.Error("training handler internal error", slog.String("request_id", reqID), slog.String("error", err.Error()))
		}
		httpx.WriteError(w, h.log, http.StatusInternalServerError, "INTERNAL_ERROR", "An internal server error occurred.", reqID, nil)
	}
}
