package nutrition

import (
	"bytes"
	"encoding/json"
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

// HTTPHandler exposes nutrition REST endpoints under /api/v1/nutrition.
type HTTPHandler struct {
	svc *Service
	log *slog.Logger
}

// NewHTTPHandler constructs a nutrition HTTPHandler.
func NewHTTPHandler(svc *Service, log *slog.Logger) *HTTPHandler {
	return &HTTPHandler{svc: svc, log: log}
}

// RegisterRoutes mounts all nutrition food, recipe, diary, and hydration routes on the authenticated /nutrition subrouter.
func (h *HTTPHandler) RegisterRoutes(r chi.Router) {
	r.Get("/foods/catalog", h.listFoodCatalog)
	r.Get("/foods/search", h.searchFoods)
	r.Get("/foods/barcode/{barcode}", h.getFoodByBarcode)
	r.Get("/foods", h.listMyFoods)
	r.Post("/foods", h.createFood)
	r.Get("/foods/{foodId}", h.getFoodByID)
	r.Patch("/foods/{foodId}", h.updateFood)
	r.Delete("/foods/{foodId}", h.deleteFood)

	r.Get("/recipes", h.listRecipes)
	r.Post("/recipes", h.createRecipe)
	r.Get("/recipes/{recipeId}", h.getRecipeByID)
	r.Put("/recipes/{recipeId}", h.updateRecipe)
	r.Delete("/recipes/{recipeId}", h.deleteRecipe)

	r.Get("/diary", h.getDailyDiary)
	r.Post("/diary/entries", h.createDiaryEntry)
	r.Patch("/diary/entries/{entryId}", h.updateDiaryEntry)
	r.Delete("/diary/entries/{entryId}", h.deleteDiaryEntry)

	r.Get("/water/logs", h.listWaterLogs)
	r.Post("/water/logs", h.createWaterLog)
	r.Patch("/water/logs/{logId}", h.updateWaterLog)
	r.Delete("/water/logs/{logId}", h.deleteWaterLog)
}

// -----------------------------------------------------------------------------
// Foods Handlers
// -----------------------------------------------------------------------------

func (h *HTTPHandler) listFoodCatalog(w http.ResponseWriter, r *http.Request) {
	if _, ok := h.requireUserID(w, r); !ok {
		return
	}
	filter, err := parseFoodCatalogFilterFromQuery(r, 100)
	if err != nil {
		h.writeBadRequest(w, r, "VALIDATION_ERROR", err.Error())
		return
	}

	resp, err := h.svc.GetFoodCatalog(r.Context(), filter)
	if err != nil {
		if errors.Is(err, ErrValidation) {
			h.writeBadRequest(w, r, "VALIDATION_ERROR", err.Error())
			return
		}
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

func (h *HTTPHandler) searchFoods(w http.ResponseWriter, r *http.Request) {
	userID, ok := h.requireUserID(w, r)
	if !ok {
		return
	}
	q := strings.TrimSpace(r.URL.Query().Get("q"))
	if q == "" {
		h.writeBadRequest(w, r, "VALIDATION_ERROR", "Query parameter 'q' is required.")
		return
	}
	scope := strings.TrimSpace(r.URL.Query().Get("scope"))
	limit, err := parseLimitParam(r.URL.Query().Get("limit"), 30, 100)
	if err != nil {
		h.writeBadRequest(w, r, "VALIDATION_ERROR", err.Error())
		return
	}

	items, err := h.svc.SearchFoods(r.Context(), userID, q, scope, limit)
	if err != nil {
		if errors.Is(err, ErrValidation) {
			h.writeBadRequest(w, r, "VALIDATION_ERROR", err.Error())
			return
		}
		h.writeDomainError(w, r, err)
		return
	}
	httpx.WriteJSON(w, h.log, http.StatusOK, map[string]any{"items": items})
}

func (h *HTTPHandler) getFoodByBarcode(w http.ResponseWriter, r *http.Request) {
	userID, ok := h.requireUserID(w, r)
	if !ok {
		return
	}
	barcode := strings.TrimSpace(chi.URLParam(r, "barcode"))
	if !barcodeRegex.MatchString(barcode) {
		h.writeBadRequest(w, r, "VALIDATION_ERROR", "Invalid barcode format.")
		return
	}

	item, err := h.svc.GetFoodByBarcode(r.Context(), userID, barcode)
	if err != nil {
		h.writeDomainError(w, r, err)
		return
	}
	httpx.WriteJSON(w, h.log, http.StatusOK, item)
}

func (h *HTTPHandler) listMyFoods(w http.ResponseWriter, r *http.Request) {
	userID, ok := h.requireUserID(w, r)
	if !ok {
		return
	}
	q := strings.TrimSpace(r.URL.Query().Get("q"))
	limit, err := parseLimitParam(r.URL.Query().Get("limit"), 30, 100)
	if err != nil {
		h.writeBadRequest(w, r, "VALIDATION_ERROR", err.Error())
		return
	}
	items, err := h.svc.ListMyFoods(r.Context(), userID, q, limit)
	if err != nil {
		if errors.Is(err, ErrValidation) {
			h.writeBadRequest(w, r, "VALIDATION_ERROR", err.Error())
			return
		}
		h.writeDomainError(w, r, err)
		return
	}
	httpx.WriteJSON(w, h.log, http.StatusOK, map[string]any{"items": items})
}

func (h *HTTPHandler) getFoodByID(w http.ResponseWriter, r *http.Request) {
	userID, ok := h.requireUserID(w, r)
	if !ok {
		return
	}
	foodID, err := httpx.ParseUUID(chi.URLParam(r, "foodId"))
	if err != nil {
		h.writeBadRequest(w, r, "VALIDATION_ERROR", "Invalid foodId UUID.")
		return
	}
	item, err := h.svc.GetFoodByID(r.Context(), userID, foodID)
	if err != nil {
		h.writeDomainError(w, r, err)
		return
	}
	httpx.WriteJSON(w, h.log, http.StatusOK, item)
}

type createFoodPayload struct {
	ID                    *uuid.UUID      `json:"id"`
	Name                  string          `json:"name"`
	Brand                 *string         `json:"brand"`
	Barcode               *string         `json:"barcode"`
	BaseAmountG           float64         `json:"base_amount_g"`
	DefaultServingG       *float64        `json:"default_serving_g"`
	ServingLabel          string          `json:"serving_label"`
	Kcal                  *float64        `json:"kcal"`
	ProteinG              float64         `json:"protein_g"`
	CarbsG                float64         `json:"carbs_g"`
	FatsG                 float64         `json:"fats_g"`
	ContributeToCommunity bool            `json:"contribute_to_community"`
	Micronutrients        *Micronutrients `json:"micronutrients"`
}

func (h *HTTPHandler) createFood(w http.ResponseWriter, r *http.Request) {
	userID, ok := h.requireUserID(w, r)
	if !ok {
		return
	}
	var body createFoodPayload
	if err := httpx.DecodeJSON(w, r, httpx.DefaultMaxBodyBytes, &body); err != nil {
		h.writeDecodeError(w, r, err)
		return
	}

	item, err := h.svc.CreateFood(r.Context(), userID, CreateFoodInput(body))
	if err != nil {
		h.writeDomainError(w, r, err)
		return
	}
	httpx.WriteJSON(w, h.log, http.StatusCreated, item)
}

type patchFoodPayload struct {
	Name            *string         `json:"name"`
	Brand           json.RawMessage `json:"brand"`
	Barcode         json.RawMessage `json:"barcode"`
	BaseAmountG     *float64        `json:"base_amount_g"`
	DefaultServingG *float64        `json:"default_serving_g"`
	ServingLabel    *string         `json:"serving_label"`
	Kcal            *float64        `json:"kcal"`
	ProteinG        *float64        `json:"protein_g"`
	CarbsG          *float64        `json:"carbs_g"`
	FatsG           *float64        `json:"fats_g"`
	Micronutrients  json.RawMessage `json:"micronutrients"`
}

func (h *HTTPHandler) updateFood(w http.ResponseWriter, r *http.Request) {
	userID, ok := h.requireUserID(w, r)
	if !ok {
		return
	}
	foodID, err := httpx.ParseUUID(chi.URLParam(r, "foodId"))
	if err != nil {
		h.writeBadRequest(w, r, "VALIDATION_ERROR", "Invalid foodId UUID.")
		return
	}

	var body patchFoodPayload
	if err := httpx.DecodeJSON(w, r, httpx.DefaultMaxBodyBytes, &body); err != nil {
		h.writeDecodeError(w, r, err)
		return
	}

	in := UpdateFoodInput{
		Name:            body.Name,
		BaseAmountG:     body.BaseAmountG,
		DefaultServingG: body.DefaultServingG,
		ServingLabel:    body.ServingLabel,
		Kcal:            body.Kcal,
		ProteinG:        body.ProteinG,
		CarbsG:          body.CarbsG,
		FatsG:           body.FatsG,
	}
	if err := decodeNullableString(body.Brand, &in.Brand, &in.ClearBrand); err != nil {
		h.writeBadRequest(w, r, "INVALID_JSON", "Invalid brand field.")
		return
	}
	if err := decodeNullableString(body.Barcode, &in.Barcode, &in.ClearBarcode); err != nil {
		h.writeBadRequest(w, r, "INVALID_JSON", "Invalid barcode field.")
		return
	}
	if err := decodeMicronutrientsPatch(body.Micronutrients, &in.Micronutrients, &in.ClearMicronutrients); err != nil {
		h.writeBadRequest(w, r, "INVALID_JSON", "Invalid micronutrients field.")
		return
	}

	item, err := h.svc.UpdateFood(r.Context(), userID, foodID, in)
	if err != nil {
		h.writeDomainError(w, r, err)
		return
	}
	httpx.WriteJSON(w, h.log, http.StatusOK, item)
}

func (h *HTTPHandler) deleteFood(w http.ResponseWriter, r *http.Request) {
	userID, ok := h.requireUserID(w, r)
	if !ok {
		return
	}
	foodID, err := httpx.ParseUUID(chi.URLParam(r, "foodId"))
	if err != nil {
		h.writeBadRequest(w, r, "VALIDATION_ERROR", "Invalid foodId UUID.")
		return
	}
	if err := h.svc.DeleteFood(r.Context(), userID, foodID); err != nil {
		h.writeDomainError(w, r, err)
		return
	}
	httpx.WriteNoContent(w)
}

// -----------------------------------------------------------------------------
// Recipes Handlers
// -----------------------------------------------------------------------------

func (h *HTTPHandler) listRecipes(w http.ResponseWriter, r *http.Request) {
	userID, ok := h.requireUserID(w, r)
	if !ok {
		return
	}
	q := strings.TrimSpace(r.URL.Query().Get("q"))
	items, err := h.svc.ListRecipes(r.Context(), userID, q)
	if err != nil {
		if errors.Is(err, ErrValidation) {
			h.writeBadRequest(w, r, "VALIDATION_ERROR", err.Error())
			return
		}
		h.writeDomainError(w, r, err)
		return
	}
	httpx.WriteJSON(w, h.log, http.StatusOK, map[string]any{"items": items})
}

func (h *HTTPHandler) getRecipeByID(w http.ResponseWriter, r *http.Request) {
	userID, ok := h.requireUserID(w, r)
	if !ok {
		return
	}
	recipeID, err := httpx.ParseUUID(chi.URLParam(r, "recipeId"))
	if err != nil {
		h.writeBadRequest(w, r, "VALIDATION_ERROR", "Invalid recipeId UUID.")
		return
	}
	recipe, err := h.svc.GetRecipe(r.Context(), userID, recipeID)
	if err != nil {
		h.writeDomainError(w, r, err)
		return
	}
	httpx.WriteJSON(w, h.log, http.StatusOK, recipe)
}

type upsertRecipePayload struct {
	ID            *uuid.UUID `json:"id"`
	Name          string     `json:"name"`
	ServingsYield float64    `json:"servings_yield"`
	Ingredients   []struct {
		ID       *uuid.UUID `json:"id"`
		FoodID   uuid.UUID  `json:"food_id"`
		AmountG  float64    `json:"amount_g"`
		Position int        `json:"position"`
	} `json:"ingredients"`
}

func (h *HTTPHandler) createRecipe(w http.ResponseWriter, r *http.Request) {
	userID, ok := h.requireUserID(w, r)
	if !ok {
		return
	}
	var body upsertRecipePayload
	if err := httpx.DecodeJSON(w, r, httpx.DefaultMaxBodyBytes, &body); err != nil {
		h.writeDecodeError(w, r, err)
		return
	}

	recipe, err := h.svc.CreateRecipe(r.Context(), userID, mapRecipeInput(body))
	if err != nil {
		h.writeDomainError(w, r, err)
		return
	}
	httpx.WriteJSON(w, h.log, http.StatusCreated, recipe)
}

func (h *HTTPHandler) updateRecipe(w http.ResponseWriter, r *http.Request) {
	userID, ok := h.requireUserID(w, r)
	if !ok {
		return
	}
	recipeID, err := httpx.ParseUUID(chi.URLParam(r, "recipeId"))
	if err != nil {
		h.writeBadRequest(w, r, "VALIDATION_ERROR", "Invalid recipeId UUID.")
		return
	}
	var body upsertRecipePayload
	if err := httpx.DecodeJSON(w, r, httpx.DefaultMaxBodyBytes, &body); err != nil {
		h.writeDecodeError(w, r, err)
		return
	}

	recipe, err := h.svc.UpdateRecipe(r.Context(), userID, recipeID, mapRecipeInput(body))
	if err != nil {
		h.writeDomainError(w, r, err)
		return
	}
	httpx.WriteJSON(w, h.log, http.StatusOK, recipe)
}

func (h *HTTPHandler) deleteRecipe(w http.ResponseWriter, r *http.Request) {
	userID, ok := h.requireUserID(w, r)
	if !ok {
		return
	}
	recipeID, err := httpx.ParseUUID(chi.URLParam(r, "recipeId"))
	if err != nil {
		h.writeBadRequest(w, r, "VALIDATION_ERROR", "Invalid recipeId UUID.")
		return
	}
	if err := h.svc.DeleteRecipe(r.Context(), userID, recipeID); err != nil {
		h.writeDomainError(w, r, err)
		return
	}
	httpx.WriteNoContent(w)
}

func mapRecipeInput(body upsertRecipePayload) UpsertRecipeInput {
	ings := make([]UpsertRecipeIngredientInput, 0, len(body.Ingredients))
	for _, ing := range body.Ingredients {
		ings = append(ings, UpsertRecipeIngredientInput{
			ID:       ing.ID,
			FoodID:   ing.FoodID,
			AmountG:  ing.AmountG,
			Position: ing.Position,
		})
	}
	return UpsertRecipeInput{
		ID:            body.ID,
		Name:          body.Name,
		ServingsYield: body.ServingsYield,
		Ingredients:   ings,
	}
}

// -----------------------------------------------------------------------------
// Diary & Water Handlers
// -----------------------------------------------------------------------------

func (h *HTTPHandler) getDailyDiary(w http.ResponseWriter, r *http.Request) {
	userID, ok := h.requireUserID(w, r)
	if !ok {
		return
	}
	dateStr := strings.TrimSpace(r.URL.Query().Get("date"))
	if dateStr == "" {
		h.writeBadRequest(w, r, "VALIDATION_ERROR", "Query parameter 'date' is required (YYYY-MM-DD).")
		return
	}
	resp, err := h.svc.GetDailyDiary(r.Context(), userID, dateStr)
	if err != nil {
		if errors.Is(err, ErrValidation) {
			h.writeBadRequest(w, r, "VALIDATION_ERROR", err.Error())
			return
		}
		h.writeDomainError(w, r, err)
		return
	}
	httpx.WriteJSON(w, h.log, http.StatusOK, resp)
}

type createDiaryEntryPayload struct {
	ID            *uuid.UUID `json:"id"`
	DiaryDate     string     `json:"diary_date"`
	MealSlotID    uuid.UUID  `json:"meal_slot_id"`
	FoodID        *uuid.UUID `json:"food_id"`
	RecipeID      *uuid.UUID `json:"recipe_id"`
	QuantityG     float64    `json:"quantity_g"`
	ServingsCount *float64   `json:"servings_count"`
}

func (h *HTTPHandler) createDiaryEntry(w http.ResponseWriter, r *http.Request) {
	userID, ok := h.requireUserID(w, r)
	if !ok {
		return
	}
	var body createDiaryEntryPayload
	if err := httpx.DecodeJSON(w, r, httpx.DefaultMaxBodyBytes, &body); err != nil {
		h.writeDecodeError(w, r, err)
		return
	}
	entry, err := h.svc.CreateDiaryEntry(r.Context(), userID, CreateDiaryEntryInput(body))
	if err != nil {
		h.writeDomainError(w, r, err)
		return
	}
	httpx.WriteJSON(w, h.log, http.StatusCreated, entry)
}

type patchDiaryEntryPayload struct {
	DiaryDate     *string         `json:"diary_date"`
	MealSlotID    *uuid.UUID      `json:"meal_slot_id"`
	FoodID        json.RawMessage `json:"food_id"`
	RecipeID      json.RawMessage `json:"recipe_id"`
	QuantityG     *float64        `json:"quantity_g"`
	ServingsCount json.RawMessage `json:"servings_count"`
}

func (h *HTTPHandler) updateDiaryEntry(w http.ResponseWriter, r *http.Request) {
	userID, ok := h.requireUserID(w, r)
	if !ok {
		return
	}
	entryID, err := httpx.ParseUUID(chi.URLParam(r, "entryId"))
	if err != nil {
		h.writeBadRequest(w, r, "VALIDATION_ERROR", "Invalid entryId UUID.")
		return
	}
	var body patchDiaryEntryPayload
	if err := httpx.DecodeJSON(w, r, httpx.DefaultMaxBodyBytes, &body); err != nil {
		h.writeDecodeError(w, r, err)
		return
	}

	in := UpdateDiaryEntryInput{
		DiaryDate:  body.DiaryDate,
		MealSlotID: body.MealSlotID,
		QuantityG:  body.QuantityG,
	}
	if err := decodeNullableUUID(body.FoodID, &in.FoodID, &in.ClearFoodID); err != nil {
		h.writeBadRequest(w, r, "INVALID_JSON", "Invalid food_id field.")
		return
	}
	if err := decodeNullableUUID(body.RecipeID, &in.RecipeID, &in.ClearRecipeID); err != nil {
		h.writeBadRequest(w, r, "INVALID_JSON", "Invalid recipe_id field.")
		return
	}
	if err := decodeNullableFloat(body.ServingsCount, &in.ServingsCount, &in.ClearServingsCount); err != nil {
		h.writeBadRequest(w, r, "INVALID_JSON", "Invalid servings_count field.")
		return
	}

	entry, err := h.svc.UpdateDiaryEntry(r.Context(), userID, entryID, in)
	if err != nil {
		h.writeDomainError(w, r, err)
		return
	}
	httpx.WriteJSON(w, h.log, http.StatusOK, entry)
}

func (h *HTTPHandler) deleteDiaryEntry(w http.ResponseWriter, r *http.Request) {
	userID, ok := h.requireUserID(w, r)
	if !ok {
		return
	}
	entryID, err := httpx.ParseUUID(chi.URLParam(r, "entryId"))
	if err != nil {
		h.writeBadRequest(w, r, "VALIDATION_ERROR", "Invalid entryId UUID.")
		return
	}
	if err := h.svc.DeleteDiaryEntry(r.Context(), userID, entryID); err != nil {
		h.writeDomainError(w, r, err)
		return
	}
	httpx.WriteNoContent(w)
}

func (h *HTTPHandler) listWaterLogs(w http.ResponseWriter, r *http.Request) {
	userID, ok := h.requireUserID(w, r)
	if !ok {
		return
	}
	dateStr := strings.TrimSpace(r.URL.Query().Get("date"))
	if dateStr == "" {
		h.writeBadRequest(w, r, "VALIDATION_ERROR", "Query parameter 'date' is required (YYYY-MM-DD).")
		return
	}
	resp, err := h.svc.ListWaterLogs(r.Context(), userID, dateStr)
	if err != nil {
		if errors.Is(err, ErrValidation) {
			h.writeBadRequest(w, r, "VALIDATION_ERROR", err.Error())
			return
		}
		h.writeDomainError(w, r, err)
		return
	}
	httpx.WriteJSON(w, h.log, http.StatusOK, resp)
}

type createWaterLogPayload struct {
	ID         *uuid.UUID `json:"id"`
	DiaryDate  string     `json:"diary_date"`
	AmountMl   int32      `json:"amount_ml"`
	StepUsedMl int32      `json:"step_used_ml"`
}

func (h *HTTPHandler) createWaterLog(w http.ResponseWriter, r *http.Request) {
	userID, ok := h.requireUserID(w, r)
	if !ok {
		return
	}
	var body createWaterLogPayload
	if err := httpx.DecodeJSON(w, r, httpx.DefaultMaxBodyBytes, &body); err != nil {
		h.writeDecodeError(w, r, err)
		return
	}
	logItem, err := h.svc.CreateWaterLog(r.Context(), userID, CreateWaterLogInput(body))
	if err != nil {
		h.writeDomainError(w, r, err)
		return
	}
	httpx.WriteJSON(w, h.log, http.StatusCreated, logItem)
}

type patchWaterLogPayload struct {
	DiaryDate  *string `json:"diary_date"`
	AmountMl   *int32  `json:"amount_ml"`
	StepUsedMl *int32  `json:"step_used_ml"`
}

func (h *HTTPHandler) updateWaterLog(w http.ResponseWriter, r *http.Request) {
	userID, ok := h.requireUserID(w, r)
	if !ok {
		return
	}
	logID, err := httpx.ParseUUID(chi.URLParam(r, "logId"))
	if err != nil {
		h.writeBadRequest(w, r, "VALIDATION_ERROR", "Invalid logId UUID.")
		return
	}
	var body patchWaterLogPayload
	if err := httpx.DecodeJSON(w, r, httpx.DefaultMaxBodyBytes, &body); err != nil {
		h.writeDecodeError(w, r, err)
		return
	}
	logItem, err := h.svc.UpdateWaterLog(r.Context(), userID, logID, UpdateWaterLogInput(body))
	if err != nil {
		h.writeDomainError(w, r, err)
		return
	}
	httpx.WriteJSON(w, h.log, http.StatusOK, logItem)
}

func (h *HTTPHandler) deleteWaterLog(w http.ResponseWriter, r *http.Request) {
	userID, ok := h.requireUserID(w, r)
	if !ok {
		return
	}
	logID, err := httpx.ParseUUID(chi.URLParam(r, "logId"))
	if err != nil {
		h.writeBadRequest(w, r, "VALIDATION_ERROR", "Invalid logId UUID.")
		return
	}
	if err := h.svc.DeleteWaterLog(r.Context(), userID, logID); err != nil {
		h.writeDomainError(w, r, err)
		return
	}
	httpx.WriteNoContent(w)
}

// -----------------------------------------------------------------------------
// HTTP Parsing & Error Mapping Helpers
// -----------------------------------------------------------------------------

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
	case errors.Is(err, ErrFoodNotFound):
		httpx.WriteError(w, h.log, http.StatusNotFound, "FOOD_NOT_FOUND", "Requested food or barcode was not found.", reqID, nil)
	case errors.Is(err, ErrNotFound):
		httpx.WriteError(w, h.log, http.StatusNotFound, "NOT_FOUND", "Requested nutrition resource was not found.", reqID, nil)
	case errors.Is(err, ErrForbidden):
		httpx.WriteError(w, h.log, http.StatusForbidden, "FORBIDDEN", "You do not have permission to access or modify this resource.", reqID, nil)
	case errors.Is(err, ErrBarcodeConflict):
		httpx.WriteError(w, h.log, http.StatusConflict, "BARCODE_ALREADY_EXISTS", "A catalog food with that barcode already exists.", reqID, map[string]any{"field": "barcode"})
	case errors.Is(err, ErrUpstreamUnavailable):
		httpx.WriteError(w, h.log, http.StatusServiceUnavailable, "UPSTREAM_UNAVAILABLE", "External OpenFoodFacts catalog is temporarily unavailable.", reqID, nil)
	default:
		if h.log != nil {
			h.log.Error("nutrition handler internal error", slog.String("request_id", reqID), slog.String("error", err.Error()))
		}
		httpx.WriteError(w, h.log, http.StatusInternalServerError, "INTERNAL_ERROR", "An internal server error occurred.", reqID, nil)
	}
}

func parseLimitParam(raw string, defaultVal, maxVal int) (int, error) {
	trimmed := strings.TrimSpace(raw)
	if trimmed == "" {
		return defaultVal, nil
	}
	v, err := strconv.Atoi(trimmed)
	if err != nil || v < 1 || v > maxVal {
		return 0, errors.New("limit must be within allowed bounds")
	}
	return v, nil
}

func parseFoodCatalogFilterFromQuery(r *http.Request, defaultLimit int) (FoodCatalogFilter, error) {
	q := r.URL.Query()
	rawSince := strings.TrimSpace(q.Get("since"))
	rawCursorTS := strings.TrimSpace(q.Get("cursor_ts"))
	if rawSince != "" && rawCursorTS != "" && rawSince != rawCursorTS {
		return FoodCatalogFilter{}, errors.New("parameters 'since' and 'cursor_ts' cannot disagree")
	}
	effectiveTS := rawCursorTS
	if effectiveTS == "" {
		effectiveTS = rawSince
	}

	rawCursorID := strings.TrimSpace(q.Get("cursor_id"))
	if rawCursorID != "" && effectiveTS == "" {
		return FoodCatalogFilter{}, errors.New("'cursor_id' requires 'cursor_ts' or 'since'")
	}

	cursorTS := time.Unix(0, 0).UTC()
	cursorID := uuid.Nil
	if effectiveTS != "" {
		if !rfc3339MilliRx.MatchString(effectiveTS) {
			return FoodCatalogFilter{}, errors.New("cursor timestamp must match RFC3339Milli")
		}
		parsed, err := time.Parse(timeutil.RFC3339Milli, effectiveTS)
		if err != nil {
			return FoodCatalogFilter{}, errors.New("invalid cursor timestamp")
		}
		cursorTS = timeutil.TruncateMillisUTC(parsed)
		if rawCursorID != "" {
			parsedID, idErr := httpx.ParseUUID(rawCursorID)
			if idErr != nil {
				return FoodCatalogFilter{}, errors.New("invalid cursor_id UUID")
			}
			cursorID = parsedID
		} else {
			cursorID = uuid.Max
		}
	}

	limit, err := parseLimitParam(q.Get("limit"), defaultLimit, 500)
	if err != nil {
		return FoodCatalogFilter{}, errors.New("limit must be between 1 and 500")
	}

	return FoodCatalogFilter{
		Query:    strings.TrimSpace(q.Get("q")),
		Source:   strings.TrimSpace(q.Get("source")),
		CursorTS: cursorTS,
		CursorID: cursorID,
		Limit:    limit,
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

func decodeNullableUUID(raw json.RawMessage, val **uuid.UUID, clear *bool) error {
	trimmed := strings.TrimSpace(string(raw))
	if trimmed == "" {
		return nil
	}
	if trimmed == "null" {
		*clear = true
		return nil
	}
	var id uuid.UUID
	if err := json.Unmarshal(raw, &id); err != nil {
		return err
	}
	*val = &id
	return nil
}

func decodeMicronutrientsPatch(raw json.RawMessage, patch **MicronutrientsPatch, clearAll *bool) error {
	trimmed := strings.TrimSpace(string(raw))
	if trimmed == "" {
		return nil
	}
	if trimmed == "null" {
		*clearAll = true
		return nil
	}

	var obj struct {
		SugarsG             json.RawMessage `json:"sugars_g"`
		FiberG              json.RawMessage `json:"fiber_g"`
		SaturatedFatG       json.RawMessage `json:"saturated_fat_g"`
		MonounsaturatedFatG json.RawMessage `json:"monounsaturated_fat_g"`
		PolyunsaturatedFatG json.RawMessage `json:"polyunsaturated_fat_g"`
		TransFatG           json.RawMessage `json:"trans_fat_g"`
		SaltG               json.RawMessage `json:"salt_g"`
		SodiumMg            json.RawMessage `json:"sodium_mg"`
		CholesterolMg       json.RawMessage `json:"cholesterol_mg"`
	}
	dec := json.NewDecoder(bytes.NewReader(raw))
	dec.DisallowUnknownFields()
	if err := dec.Decode(&obj); err != nil {
		return err
	}

	out := &MicronutrientsPatch{}
	pairs := []struct {
		raw   json.RawMessage
		val   **float64
		clear *bool
	}{
		{obj.SugarsG, &out.SugarsG, &out.ClearSugars},
		{obj.FiberG, &out.FiberG, &out.ClearFiber},
		{obj.SaturatedFatG, &out.SaturatedFatG, &out.ClearSaturatedFat},
		{obj.MonounsaturatedFatG, &out.MonounsaturatedFatG, &out.ClearMonounsaturated},
		{obj.PolyunsaturatedFatG, &out.PolyunsaturatedFatG, &out.ClearPolyunsaturated},
		{obj.TransFatG, &out.TransFatG, &out.ClearTransFat},
		{obj.SaltG, &out.SaltG, &out.ClearSalt},
		{obj.SodiumMg, &out.SodiumMg, &out.ClearSodium},
		{obj.CholesterolMg, &out.CholesterolMg, &out.ClearCholesterol},
	}
	for _, p := range pairs {
		if err := decodeNullableFloat(p.raw, p.val, p.clear); err != nil {
			return err
		}
	}
	*patch = out
	return nil
}
