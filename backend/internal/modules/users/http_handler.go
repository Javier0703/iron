package users

import (
	"encoding/json"
	"errors"
	"log/slog"
	"net/http"
	"strings"
	"time"

	"github.com/go-chi/chi/v5"
	"github.com/google/uuid"

	"github.com/Javier0703/iron/backend/internal/platform/httpx"
	"github.com/Javier0703/iron/backend/internal/platform/middleware"
)

// HTTPHandler exposes HTTP endpoints for the users module under /api/v1/users.
type HTTPHandler struct {
	svc *Service
	log *slog.Logger
}

// NewHTTPHandler constructs a users HTTPHandler.
func NewHTTPHandler(svc *Service, log *slog.Logger) *HTTPHandler {
	return &HTTPHandler{svc: svc, log: log}
}

// RegisterRoutes mounts all user profile, handle, meal slot, goal, weight, and preference routes.
func (h *HTTPHandler) RegisterRoutes(r chi.Router) {
	r.Get("/me", h.getMe)
	r.Patch("/me", h.patchMe)
	r.Patch("/me/handle", h.patchHandle)
	r.Get("/handles/availability", h.checkHandleAvailability)
	r.Get("/me/meal-slots", h.listMealSlots)
	r.Put("/me/meal-slots", h.replaceMealSlots)
	r.Get("/me/goals", h.getGoals)
	r.Put("/me/goals", h.putGoals)
	r.Get("/me/weights", h.listWeights)
	r.Post("/me/weights", h.createWeight)
	r.Patch("/me/weights/{entryId}", h.updateWeight)
	r.Delete("/me/weights/{entryId}", h.deleteWeight)
	r.Get("/me/preferences", h.getPreferences)
	r.Put("/me/preferences", h.putPreferences)
}

func (h *HTTPHandler) getMe(w http.ResponseWriter, r *http.Request) {
	userID, ok := h.requireUserID(w, r)
	if !ok {
		return
	}
	profile, err := h.svc.GetProfile(r.Context(), userID)
	if err != nil {
		h.writeDomainError(w, r, err)
		return
	}
	httpx.WriteJSON(w, h.log, http.StatusOK, profile)
}

type patchProfilePayload struct {
	DisplayName   *string         `json:"display_name"`
	Handle        *string         `json:"handle"`
	Bio           *string         `json:"bio"`
	Specialty     *string         `json:"specialty"`
	AvatarPreset  json.RawMessage `json:"avatar_preset"`
	BirthDate     json.RawMessage `json:"birth_date"`
	BiologicalSex json.RawMessage `json:"biological_sex"`
	HeightCm      json.RawMessage `json:"height_cm"`
	StartWeightKg json.RawMessage `json:"start_weight_kg"`
	GoalWeightKg  json.RawMessage `json:"goal_weight_kg"`
}

func (h *HTTPHandler) patchMe(w http.ResponseWriter, r *http.Request) {
	userID, ok := h.requireUserID(w, r)
	if !ok {
		return
	}
	var payload patchProfilePayload
	if err := httpx.DecodeJSON(w, r, httpx.DefaultMaxBodyBytes, &payload); err != nil {
		h.writeDecodeError(w, r, err)
		return
	}

	in := UpdateUserProfileInput{
		DisplayName: payload.DisplayName,
		Handle:      payload.Handle,
		Bio:         payload.Bio,
		Specialty:   payload.Specialty,
	}

	if err := decodeNullableString(payload.AvatarPreset, &in.AvatarPreset, &in.ClearPreset); err != nil {
		h.writeBadRequest(w, r, "INVALID_JSON", "Invalid avatar_preset field.")
		return
	}
	if err := decodeNullableString(payload.BirthDate, &in.BirthDate, &in.ClearBirth); err != nil {
		h.writeBadRequest(w, r, "INVALID_JSON", "Invalid birth_date field.")
		return
	}
	if err := decodeNullableString(payload.BiologicalSex, &in.BiologicalSex, &in.ClearSex); err != nil {
		h.writeBadRequest(w, r, "INVALID_JSON", "Invalid biological_sex field.")
		return
	}
	if err := decodeNullableFloat(payload.HeightCm, &in.HeightCm, &in.ClearHeight); err != nil {
		h.writeBadRequest(w, r, "INVALID_JSON", "Invalid height_cm field.")
		return
	}
	if err := decodeNullableFloat(payload.StartWeightKg, &in.StartWeightKg, &in.ClearStartWt); err != nil {
		h.writeBadRequest(w, r, "INVALID_JSON", "Invalid start_weight_kg field.")
		return
	}
	if err := decodeNullableFloat(payload.GoalWeightKg, &in.GoalWeightKg, &in.ClearGoalWt); err != nil {
		h.writeBadRequest(w, r, "INVALID_JSON", "Invalid goal_weight_kg field.")
		return
	}

	profile, err := h.svc.UpdateProfile(r.Context(), userID, in)
	if err != nil {
		h.writeDomainError(w, r, err)
		return
	}
	httpx.WriteJSON(w, h.log, http.StatusOK, profile)
}

func (h *HTTPHandler) patchHandle(w http.ResponseWriter, r *http.Request) {
	userID, ok := h.requireUserID(w, r)
	if !ok {
		return
	}
	var body struct {
		Handle string `json:"handle"`
	}
	if err := httpx.DecodeJSON(w, r, httpx.DefaultMaxBodyBytes, &body); err != nil {
		h.writeDecodeError(w, r, err)
		return
	}
	profile, err := h.svc.UpdateHandle(r.Context(), userID, body.Handle)
	if err != nil {
		h.writeDomainError(w, r, err)
		return
	}
	httpx.WriteJSON(w, h.log, http.StatusOK, profile)
}

func (h *HTTPHandler) checkHandleAvailability(w http.ResponseWriter, r *http.Request) {
	userID, ok := h.requireUserID(w, r)
	if !ok {
		return
	}
	handle := strings.TrimSpace(r.URL.Query().Get("handle"))
	if handle == "" {
		h.writeBadRequest(w, r, "VALIDATION_ERROR", "Query parameter 'handle' is required.")
		return
	}
	res, err := h.svc.CheckHandleAvailability(r.Context(), userID, handle)
	if err != nil {
		if errors.Is(err, ErrValidation) {
			h.writeBadRequest(w, r, "VALIDATION_ERROR", err.Error())
			return
		}
		h.writeDomainError(w, r, err)
		return
	}
	httpx.WriteJSON(w, h.log, http.StatusOK, res)
}

func (h *HTTPHandler) listMealSlots(w http.ResponseWriter, r *http.Request) {
	userID, ok := h.requireUserID(w, r)
	if !ok {
		return
	}
	items, err := h.svc.ListMealSlots(r.Context(), userID)
	if err != nil {
		h.writeDomainError(w, r, err)
		return
	}
	httpx.WriteJSON(w, h.log, http.StatusOK, map[string]any{"items": items})
}

func (h *HTTPHandler) replaceMealSlots(w http.ResponseWriter, r *http.Request) {
	userID, ok := h.requireUserID(w, r)
	if !ok {
		return
	}
	var body struct {
		Items []UpsertMealSlotInput `json:"items"`
	}
	if err := httpx.DecodeJSON(w, r, httpx.DefaultMaxBodyBytes, &body); err != nil {
		h.writeDecodeError(w, r, err)
		return
	}
	items, err := h.svc.ReplaceMealSlots(r.Context(), userID, body.Items)
	if err != nil {
		h.writeDomainError(w, r, err)
		return
	}
	httpx.WriteJSON(w, h.log, http.StatusOK, map[string]any{"items": items})
}

func (h *HTTPHandler) getGoals(w http.ResponseWriter, r *http.Request) {
	userID, ok := h.requireUserID(w, r)
	if !ok {
		return
	}
	goals, err := h.svc.GetNutritionGoals(r.Context(), userID)
	if err != nil {
		h.writeDomainError(w, r, err)
		return
	}
	httpx.WriteJSON(w, h.log, http.StatusOK, goals)
}

func (h *HTTPHandler) putGoals(w http.ResponseWriter, r *http.Request) {
	userID, ok := h.requireUserID(w, r)
	if !ok {
		return
	}
	var body UpsertNutritionGoalsInput
	if err := httpx.DecodeJSON(w, r, httpx.DefaultMaxBodyBytes, &body); err != nil {
		h.writeDecodeError(w, r, err)
		return
	}
	goals, err := h.svc.UpsertNutritionGoals(r.Context(), userID, body)
	if err != nil {
		h.writeDomainError(w, r, err)
		return
	}
	httpx.WriteJSON(w, h.log, http.StatusOK, goals)
}

func (h *HTTPHandler) listWeights(w http.ResponseWriter, r *http.Request) {
	userID, ok := h.requireUserID(w, r)
	if !ok {
		return
	}
	var fromDate, toDate *time.Time
	if raw := strings.TrimSpace(r.URL.Query().Get("from")); raw != "" {
		parsed, err := time.Parse("2006-01-02", raw)
		if err != nil {
			h.writeBadRequest(w, r, "VALIDATION_ERROR", "Query parameter 'from' must be YYYY-MM-DD.")
			return
		}
		fromDate = &parsed
	}
	if raw := strings.TrimSpace(r.URL.Query().Get("to")); raw != "" {
		parsed, err := time.Parse("2006-01-02", raw)
		if err != nil {
			h.writeBadRequest(w, r, "VALIDATION_ERROR", "Query parameter 'to' must be YYYY-MM-DD.")
			return
		}
		toDate = &parsed
	}
	history, err := h.svc.ListWeightEntries(r.Context(), userID, fromDate, toDate)
	if err != nil {
		h.writeDomainError(w, r, err)
		return
	}
	httpx.WriteJSON(w, h.log, http.StatusOK, history)
}

func (h *HTTPHandler) createWeight(w http.ResponseWriter, r *http.Request) {
	userID, ok := h.requireUserID(w, r)
	if !ok {
		return
	}
	var body UpsertWeightEntryInput
	if err := httpx.DecodeJSON(w, r, httpx.DefaultMaxBodyBytes, &body); err != nil {
		h.writeDecodeError(w, r, err)
		return
	}
	entry, err := h.svc.CreateWeightEntry(r.Context(), userID, body)
	if err != nil {
		h.writeDomainError(w, r, err)
		return
	}
	httpx.WriteJSON(w, h.log, http.StatusCreated, entry)
}

func (h *HTTPHandler) updateWeight(w http.ResponseWriter, r *http.Request) {
	userID, ok := h.requireUserID(w, r)
	if !ok {
		return
	}
	entryID, err := httpx.ParseUUID(chi.URLParam(r, "entryId"))
	if err != nil {
		h.writeBadRequest(w, r, "VALIDATION_ERROR", "Invalid weight entry UUID.")
		return
	}
	var body UpsertWeightEntryInput
	if err := httpx.DecodeJSON(w, r, httpx.DefaultMaxBodyBytes, &body); err != nil {
		h.writeDecodeError(w, r, err)
		return
	}
	entry, err := h.svc.UpdateWeightEntry(r.Context(), userID, entryID, body)
	if err != nil {
		h.writeDomainError(w, r, err)
		return
	}
	httpx.WriteJSON(w, h.log, http.StatusOK, entry)
}

func (h *HTTPHandler) deleteWeight(w http.ResponseWriter, r *http.Request) {
	userID, ok := h.requireUserID(w, r)
	if !ok {
		return
	}
	entryID, err := httpx.ParseUUID(chi.URLParam(r, "entryId"))
	if err != nil {
		h.writeBadRequest(w, r, "VALIDATION_ERROR", "Invalid weight entry UUID.")
		return
	}
	if err := h.svc.DeleteWeightEntry(r.Context(), userID, entryID); err != nil {
		h.writeDomainError(w, r, err)
		return
	}
	httpx.WriteNoContent(w)
}

func (h *HTTPHandler) getPreferences(w http.ResponseWriter, r *http.Request) {
	userID, ok := h.requireUserID(w, r)
	if !ok {
		return
	}
	prefs, err := h.svc.GetPreferences(r.Context(), userID)
	if err != nil {
		h.writeDomainError(w, r, err)
		return
	}
	httpx.WriteJSON(w, h.log, http.StatusOK, prefs)
}

func (h *HTTPHandler) putPreferences(w http.ResponseWriter, r *http.Request) {
	userID, ok := h.requireUserID(w, r)
	if !ok {
		return
	}
	var body UpsertUserPreferencesInput
	if err := httpx.DecodeJSON(w, r, httpx.DefaultMaxBodyBytes, &body); err != nil {
		h.writeDecodeError(w, r, err)
		return
	}
	prefs, err := h.svc.UpsertPreferences(r.Context(), userID, body)
	if err != nil {
		h.writeDomainError(w, r, err)
		return
	}
	httpx.WriteJSON(w, h.log, http.StatusOK, prefs)
}

func (h *HTTPHandler) requireUserID(w http.ResponseWriter, r *http.Request) (uuid.UUID, bool) {
	userID, ok := middleware.GetAuthUserID(r.Context())
	if !ok {
		httpx.WriteError(w, h.log, http.StatusUnauthorized, "UNAUTHORIZED", "Authentication required.", middleware.GetRequestID(r.Context()), nil)
		return uuid.Nil, false
	}
	return userID, true
}

func (h *HTTPHandler) writeDecodeError(w http.ResponseWriter, r *http.Request, err error) {
	reqID := middleware.GetRequestID(r.Context())
	if errors.Is(err, httpx.ErrBodyTooLarge) {
		httpx.WriteError(w, h.log, http.StatusBadRequest, "BODY_TOO_LARGE", "Request body exceeds allowed size.", reqID, nil)
		return
	}
	httpx.WriteError(w, h.log, http.StatusBadRequest, "INVALID_JSON", "Malformed JSON request body.", reqID, nil)
}

func (h *HTTPHandler) writeBadRequest(w http.ResponseWriter, r *http.Request, code, msg string) {
	httpx.WriteError(w, h.log, http.StatusBadRequest, code, msg, middleware.GetRequestID(r.Context()), nil)
}

func (h *HTTPHandler) writeDomainError(w http.ResponseWriter, r *http.Request, err error) {
	reqID := middleware.GetRequestID(r.Context())
	var valErr *ValidationError
	switch {
	case errors.As(err, &valErr):
		httpx.WriteError(w, h.log, http.StatusUnprocessableEntity, "VALIDATION_ERROR", valErr.Message, reqID, valErr.Details)
	case errors.Is(err, ErrValidation):
		httpx.WriteError(w, h.log, http.StatusUnprocessableEntity, "VALIDATION_ERROR", err.Error(), reqID, nil)
	case errors.Is(err, ErrHandleTaken):
		httpx.WriteError(w, h.log, http.StatusConflict, "HANDLE_TAKEN", "That @handle is already taken.", reqID, map[string]any{"field": "handle"})
	case errors.Is(err, ErrEmailTaken):
		httpx.WriteError(w, h.log, http.StatusConflict, "EMAIL_TAKEN", "Email is already registered.", reqID, map[string]any{"field": "email"})
	case errors.Is(err, ErrForbidden):
		httpx.WriteError(w, h.log, http.StatusForbidden, "FORBIDDEN", "You do not have permission to modify this resource.", reqID, nil)
	case errors.Is(err, ErrNotFound):
		httpx.WriteError(w, h.log, http.StatusNotFound, "NOT_FOUND", "Requested resource was not found.", reqID, nil)
	default:
		if h.log != nil {
			h.log.Error("users handler internal error", slog.String("request_id", reqID), slog.String("error", err.Error()))
		}
		httpx.WriteError(w, h.log, http.StatusInternalServerError, "INTERNAL_ERROR", "An internal server error occurred.", reqID, nil)
	}
}

func decodeNullableString(raw json.RawMessage, val **string, clear *bool) error {
	trimmed := strings.TrimSpace(string(raw))
	if trimmed == "" {
		return nil
	}
	if trimmed == "null" {
		*clear = true
		return nil
	}
	var s string
	if err := json.Unmarshal(raw, &s); err != nil {
		return err
	}
	*val = &s
	return nil
}

func decodeNullableFloat(raw json.RawMessage, val **float64, clear *bool) error {
	trimmed := strings.TrimSpace(string(raw))
	if trimmed == "" {
		return nil
	}
	if trimmed == "null" {
		*clear = true
		return nil
	}
	var f float64
	if err := json.Unmarshal(raw, &f); err != nil {
		return err
	}
	*val = &f
	return nil
}
