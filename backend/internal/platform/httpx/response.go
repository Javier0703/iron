package httpx

import (
	"encoding/json"
	"log/slog"
	"net/http"
)

// ErrorResponse matches #/components/schemas/ErrorResponse in /contracts/openapi.yaml.
type ErrorResponse struct {
	Code      string         `json:"code"`
	Message   string         `json:"message"`
	RequestID string         `json:"request_id"`
	Details   map[string]any `json:"details,omitempty"`
}

// WriteJSON serializes payload as application/json with explicit HTTP status.
func WriteJSON(w http.ResponseWriter, log *slog.Logger, status int, payload any) {
	w.Header().Set("Content-Type", "application/json; charset=utf-8")
	w.WriteHeader(status)
	if err := json.NewEncoder(w).Encode(payload); err != nil && log != nil {
		log.Error("httpx.WriteJSON encode failed", slog.String("error", err.Error()))
	}
}

// WriteError writes a contract-compliant ErrorResponse without leaking internal details.
func WriteError(w http.ResponseWriter, log *slog.Logger, status int, code, message, requestID string, details map[string]any) {
	WriteJSON(w, log, status, ErrorResponse{
		Code:      code,
		Message:   message,
		RequestID: requestID,
		Details:   details,
	})
}
