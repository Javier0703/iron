package middleware

import (
	"fmt"
	"log/slog"
	"net/http"
	"runtime/debug"

	"github.com/Javier0703/iron/backend/internal/platform/httpx"
)

// Recovery intercepts panics in HTTP handlers, logs diagnostics internally, and returns a safe 500 JSON response.
func Recovery(log *slog.Logger) func(http.Handler) http.Handler {
	return func(next http.Handler) http.Handler {
		return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
			defer func() {
				if rec := recover(); rec != nil {
					reqID := GetRequestID(r.Context())
					if log != nil {
						log.Error("http handler panic recovered",
							slog.String("request_id", reqID),
							slog.String("method", r.Method),
							slog.String("path", r.URL.Path),
							slog.String("panic", fmt.Sprint(rec)),
							slog.String("stack", string(debug.Stack())),
						)
					}
					httpx.WriteError(
						w,
						log,
						http.StatusInternalServerError,
						"INTERNAL_ERROR",
						"An unexpected internal error occurred.",
						reqID,
						nil,
					)
				}
			}()
			next.ServeHTTP(w, r)
		})
	}
}
