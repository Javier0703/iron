package sync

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

// HTTPHandler exposes /api/v1/sync/push and /api/v1/sync/pull.
type HTTPHandler struct {
	svc *Service
	log *slog.Logger
}

// NewHTTPHandler constructs a sync HTTPHandler.
func NewHTTPHandler(svc *Service, log *slog.Logger) *HTTPHandler {
	return &HTTPHandler{svc: svc, log: log}
}

// RegisterRoutes mounts sync endpoints on the authenticated /sync subrouter.
func (h *HTTPHandler) RegisterRoutes(r chi.Router) {
	r.Post("/push", h.push)
	r.Get("/pull", h.pull)
}

func (h *HTTPHandler) push(w http.ResponseWriter, r *http.Request) {
	userID, ok := middleware.GetAuthUserID(r.Context())
	if !ok {
		httpx.WriteError(w, h.log, http.StatusUnauthorized, "UNAUTHORIZED", "Authentication required.", middleware.GetRequestID(r.Context()), nil)
		return
	}

	var body struct {
		Operations []PushOperation `json:"operations"`
	}
	if err := httpx.DecodeJSON(w, r, 4<<20, &body); err != nil {
		reqID := middleware.GetRequestID(r.Context())
		if errors.Is(err, httpx.ErrBodyTooLarge) {
			httpx.WriteError(w, h.log, http.StatusBadRequest, "BODY_TOO_LARGE", "Request body exceeds allowed size.", reqID, nil)
			return
		}
		httpx.WriteError(w, h.log, http.StatusBadRequest, "INVALID_JSON", "Malformed JSON request body.", reqID, nil)
		return
	}

	resp, err := h.svc.Push(r.Context(), userID, body.Operations)
	if err != nil {
		reqID := middleware.GetRequestID(r.Context())
		if errors.Is(err, ErrValidation) {
			httpx.WriteError(w, h.log, http.StatusUnprocessableEntity, "VALIDATION_ERROR", err.Error(), reqID, nil)
			return
		}
		if h.log != nil {
			h.log.Error("sync.push internal error", slog.String("request_id", reqID), slog.String("error", err.Error()))
		}
		httpx.WriteError(w, h.log, http.StatusInternalServerError, "INTERNAL_ERROR", "Sync push failed.", reqID, nil)
		return
	}

	httpx.WriteJSON(w, h.log, http.StatusOK, resp)
}

func (h *HTTPHandler) pull(w http.ResponseWriter, r *http.Request) {
	userID, ok := middleware.GetAuthUserID(r.Context())
	if !ok {
		httpx.WriteError(w, h.log, http.StatusUnauthorized, "UNAUTHORIZED", "Authentication required.", middleware.GetRequestID(r.Context()), nil)
		return
	}

	reqID := middleware.GetRequestID(r.Context())
	q := r.URL.Query()
	rawSince := strings.TrimSpace(q.Get("since"))
	rawCursorTS := strings.TrimSpace(q.Get("cursor_ts"))
	if rawSince != "" && rawCursorTS != "" && rawSince != rawCursorTS {
		httpx.WriteError(w, h.log, http.StatusBadRequest, "VALIDATION_ERROR", "Parameters 'since' and 'cursor_ts' cannot disagree.", reqID, nil)
		return
	}
	effectiveTS := rawCursorTS
	if effectiveTS == "" {
		effectiveTS = rawSince
	}

	rawCursorID := strings.TrimSpace(q.Get("cursor_id"))
	if rawCursorID != "" && effectiveTS == "" {
		httpx.WriteError(w, h.log, http.StatusBadRequest, "VALIDATION_ERROR", "'cursor_id' requires 'cursor_ts' or 'since'.", reqID, nil)
		return
	}

	cursorTS := time.Unix(0, 0).UTC()
	cursorID := uuid.Nil
	if effectiveTS != "" {
		if !rfc3339MilliRx.MatchString(effectiveTS) {
			httpx.WriteError(w, h.log, http.StatusBadRequest, "VALIDATION_ERROR", "Cursor timestamp must match RFC3339Milli (YYYY-MM-DDTHH:MM:SS.SSSZ).", reqID, nil)
			return
		}
		parsed, err := time.Parse(timeutil.RFC3339Milli, effectiveTS)
		if err != nil {
			httpx.WriteError(w, h.log, http.StatusBadRequest, "VALIDATION_ERROR", "Invalid cursor timestamp.", reqID, nil)
			return
		}
		cursorTS = timeutil.TruncateMillisUTC(parsed)
		if rawCursorID != "" {
			parsedID, idErr := httpx.ParseUUID(rawCursorID)
			if idErr != nil {
				httpx.WriteError(w, h.log, http.StatusBadRequest, "VALIDATION_ERROR", "Invalid cursor_id UUID.", reqID, nil)
				return
			}
			cursorID = parsedID
		} else {
			// Without tie-breaker ID, advance strictly past any rows sharing cursorTS.
			cursorID = uuid.Max
		}
	}

	limit := 200
	if rawLimit := strings.TrimSpace(q.Get("limit")); rawLimit != "" {
		v, err := strconv.Atoi(rawLimit)
		if err != nil || v < 1 || v > 500 {
			httpx.WriteError(w, h.log, http.StatusBadRequest, "VALIDATION_ERROR", "Query parameter 'limit' must be between 1 and 500.", reqID, nil)
			return
		}
		limit = v
	}

	resp, err := h.svc.Pull(r.Context(), userID, cursorTS, cursorID, limit)
	if err != nil {
		if errors.Is(err, ErrValidation) {
			httpx.WriteError(w, h.log, http.StatusBadRequest, "VALIDATION_ERROR", err.Error(), reqID, nil)
			return
		}
		if h.log != nil {
			h.log.Error("sync.pull internal error", slog.String("request_id", reqID), slog.String("error", err.Error()))
		}
		httpx.WriteError(w, h.log, http.StatusInternalServerError, "INTERNAL_ERROR", "Sync pull failed.", reqID, nil)
		return
	}

	httpx.WriteJSON(w, h.log, http.StatusOK, resp)
}
