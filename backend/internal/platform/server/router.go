package server

import (
	"context"
	"log/slog"
	"net/http"
	"time"

	"github.com/go-chi/chi/v5"

	"github.com/Javier0703/iron/backend/internal/platform/config"
	"github.com/Javier0703/iron/backend/internal/platform/database"
	"github.com/Javier0703/iron/backend/internal/platform/httpx"
	"github.com/Javier0703/iron/backend/internal/platform/middleware"
	"github.com/Javier0703/iron/backend/internal/platform/timeutil"
)

// HealthStatus matches #/components/schemas/HealthStatus in /contracts/openapi.yaml.
type HealthStatus struct {
	Status      string `json:"status"`
	DBStatus    string `json:"db_status"`
	Service     string `json:"service"`
	Version     string `json:"version"`
	TimestampMs int64  `json:"timestamp_ms"`
}

// RouterDeps bundles platform dependencies injected into the HTTP router.
type RouterDeps struct {
	Config         config.Config
	Logger         *slog.Logger
	DB             database.Pinger
	AuthVerifier   middleware.AccessTokenVerifier
	MountAuth      func(r chi.Router, authMW func(http.Handler) http.Handler)
	MountUsers     func(r chi.Router)
	MountSync      func(r chi.Router)
	MountNutrition func(r chi.Router)
	MountTraining  func(r chi.Router)
}

// NewRouter constructs the Chi v5 HTTP router with production middlewares and /api/v1/health.
func NewRouter(deps RouterDeps) http.Handler {
	r := chi.NewRouter()

	limiter := middleware.NewRateLimiter(
		deps.Config.RateLimitRPS,
		deps.Config.RateLimitBurst,
		deps.Config.TrustProxyHeaders,
		deps.Logger,
	)

	r.Use(middleware.RequestID)
	r.Use(middleware.Recovery(deps.Logger))
	r.Use(middleware.CORS(deps.Config.CORSAllowedOrigins))
	r.Use(middleware.AccessLog(deps.Logger))
	r.Use(limiter.Handler)

	r.NotFound(func(w http.ResponseWriter, req *http.Request) {
		httpx.WriteError(
			w,
			deps.Logger,
			http.StatusNotFound,
			"NOT_FOUND",
			"The requested endpoint does not exist.",
			middleware.GetRequestID(req.Context()),
			nil,
		)
	})

	r.MethodNotAllowed(func(w http.ResponseWriter, req *http.Request) {
		httpx.WriteError(
			w,
			deps.Logger,
			http.StatusMethodNotAllowed,
			"METHOD_NOT_ALLOWED",
			"HTTP method not allowed on this endpoint.",
			middleware.GetRequestID(req.Context()),
			nil,
		)
	})

	authMW := middleware.Authenticate(deps.AuthVerifier, deps.Logger)

	r.Route("/api/v1", func(v1 chi.Router) {
		v1.Get("/health", handleHealth(deps))

		if deps.MountAuth != nil {
			v1.Route("/auth", func(ar chi.Router) {
				deps.MountAuth(ar, authMW)
			})
		}

		v1.Group(func(protected chi.Router) {
			protected.Use(authMW)
			if deps.MountUsers != nil {
				protected.Route("/users", deps.MountUsers)
			}
			if deps.MountSync != nil {
				protected.Route("/sync", deps.MountSync)
			}
			if deps.MountNutrition != nil {
				protected.Route("/nutrition", deps.MountNutrition)
			}
			if deps.MountTraining != nil {
				protected.Route("/training", deps.MountTraining)
			}
		})
	})

	return r
}

func handleHealth(deps RouterDeps) http.HandlerFunc {
	return func(w http.ResponseWriter, r *http.Request) {
		nowMs := timeutil.NowUTC().UnixMilli()
		if deps.DB == nil {
			httpx.WriteError(
				w,
				deps.Logger,
				http.StatusServiceUnavailable,
				"DATABASE_UNAVAILABLE",
				"Database connection pool is not initialized.",
				middleware.GetRequestID(r.Context()),
				map[string]any{"db_status": "down"},
			)
			return
		}

		pingCtx, cancel := context.WithTimeout(r.Context(), 2*time.Second)
		defer cancel()

		if err := deps.DB.Ping(pingCtx); err != nil {
			if deps.Logger != nil {
				deps.Logger.Error("healthcheck database ping failed",
					slog.String("request_id", middleware.GetRequestID(r.Context())),
					slog.String("error", err.Error()),
				)
			}
			httpx.WriteError(
				w,
				deps.Logger,
				http.StatusServiceUnavailable,
				"DATABASE_UNAVAILABLE",
				"PostgreSQL health ping failed.",
				middleware.GetRequestID(r.Context()),
				map[string]any{"db_status": "down"},
			)
			return
		}

		httpx.WriteJSON(w, deps.Logger, http.StatusOK, HealthStatus{
			Status:      "ok",
			DBStatus:    "up",
			Service:     "iron-api",
			Version:     deps.Config.AppVersion,
			TimestampMs: nowMs,
		})
	}
}
