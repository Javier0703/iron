package main

import (
	"context"
	"errors"
	"log/slog"
	"net/http"
	"os"
	"os/signal"
	"syscall"
	"time"

	"github.com/go-chi/chi/v5"

	"github.com/Javier0703/iron/backend/internal/modules/auth"
	"github.com/Javier0703/iron/backend/internal/modules/nutrition"
	"github.com/Javier0703/iron/backend/internal/modules/nutrition/openfoodfacts"
	"github.com/Javier0703/iron/backend/internal/modules/summary"
	"github.com/Javier0703/iron/backend/internal/modules/sync"
	"github.com/Javier0703/iron/backend/internal/modules/training"
	"github.com/Javier0703/iron/backend/internal/modules/users"
	"github.com/Javier0703/iron/backend/internal/platform/config"
	"github.com/Javier0703/iron/backend/internal/platform/database"
	"github.com/Javier0703/iron/backend/internal/platform/logger"
	"github.com/Javier0703/iron/backend/internal/platform/server"
)

func main() {
	if err := run(); err != nil {
		slog.New(slog.NewJSONHandler(os.Stderr, nil)).Error("iron-api fatal startup error", slog.String("error", err.Error()))
		os.Exit(1)
	}
}

func run() error {
	ctx, stop := signal.NotifyContext(context.Background(), os.Interrupt, syscall.SIGTERM)
	defer stop()

	cfg, err := config.Load(".env", "../.env")
	if err != nil {
		return err
	}

	log := logger.New(cfg.LogLevel, os.Stdout)

	pool, err := database.NewPool(ctx, cfg.DatabaseURL, database.PoolOptions{
		MaxConns:        cfg.DBMaxConns,
		MinConns:        cfg.DBMinConns,
		MaxConnLifetime: cfg.DBMaxConnLifetime,
	})
	if err != nil {
		return err
	}
	defer pool.Close()

	// Repositories (encapsulated inside each module via public PostgresRepository constructors)
	uRepo := users.NewPostgresRepository(pool)
	aRepo := auth.NewPostgresRepository(pool)
	nRepo := nutrition.NewPostgresRepository(pool)
	tRepo := training.NewPostgresRepository(pool)
	sRepo := summary.NewPostgresRepository(pool)
	syncRepo := sync.NewPostgresRepository(pool)

	// Services & Ports
	usersSvc := users.NewService(uRepo)
	jwtMgr, err := auth.NewJWTManager(cfg.JWTSecret, cfg.JWTIssuer, cfg.JWTAccessTTL)
	if err != nil {
		return err
	}
	oauthVerifier := auth.NewJWKSOAuthVerifier(cfg.GoogleClientIDs, cfg.AppleClientIDs, nil)
	mailer := auth.NewLogEmailSender(log, cfg.AppEnv)
	authSvc, err := auth.NewAuthenticator(
		aRepo,
		usersSvc,
		auth.NewArgon2idHasher(),
		jwtMgr,
		oauthVerifier,
		mailer,
		auth.ServiceConfig{
			RefreshTTL:       cfg.RefreshTokenTTL,
			PasswordResetTTL: cfg.PasswordResetTTL,
		},
	)
	if err != nil {
		return err
	}

	offClient := openfoodfacts.NewClient(cfg.OpenFoodFactsBaseURL, cfg.OpenFoodFactsUserAgent, cfg.OpenFoodFactsTimeout, nil)
	nutritionSvc := nutrition.NewService(nRepo, usersSvc, offClient)
	trainingSvc := training.NewService(tRepo)

	// Polymorphic Offline-First Sync Orchestrator (all 16 SyncEntityTypes)
	var handlers []sync.EntitySyncHandler
	handlers = append(handlers, usersSvc.SyncHandlers()...)
	handlers = append(handlers, nutrition.SyncHandlers(nRepo, usersSvc)...)
	handlers = append(handlers, training.SyncHandlers(tRepo, usersSvc)...)
	handlers = append(handlers, summary.NewDailyActivitySyncHandler(sRepo))
	syncSvc := sync.NewService(syncRepo, handlers...)

	// HTTP Handlers
	authHandler := auth.NewHTTPHandler(authSvc, log)
	usersHandler := users.NewHTTPHandler(usersSvc, log)
	syncHandler := sync.NewHTTPHandler(syncSvc, log)
	nutritionHandler := nutrition.NewHTTPHandler(nutritionSvc, log)
	trainingHandler := training.NewHTTPHandler(trainingSvc, log)

	router := server.NewRouter(server.RouterDeps{
		Config:       cfg,
		Logger:       log,
		DB:           pool,
		AuthVerifier: jwtMgr,
		MountAuth: func(r chi.Router, authMW func(http.Handler) http.Handler) {
			authHandler.RegisterRoutes(r, authMW)
		},
		MountUsers:     usersHandler.RegisterRoutes,
		MountSync:      syncHandler.RegisterRoutes,
		MountNutrition: nutritionHandler.RegisterRoutes,
		MountTraining:  trainingHandler.RegisterRoutes,
	})

	srv := &http.Server{
		Addr:              cfg.HTTPAddr,
		Handler:           router,
		ReadHeaderTimeout: 5 * time.Second,
		ReadTimeout:       15 * time.Second,
		WriteTimeout:      15 * time.Second,
		IdleTimeout:       60 * time.Second,
	}

	errCh := make(chan error, 1)
	go func() {
		log.Info("iron-api listening",
			slog.String("addr", cfg.HTTPAddr),
			slog.String("env", cfg.AppEnv),
			slog.String("version", cfg.AppVersion),
		)
		if listenErr := srv.ListenAndServe(); listenErr != nil && !errors.Is(listenErr, http.ErrServerClosed) {
			errCh <- listenErr
		}
		close(errCh)
	}()

	select {
	case <-ctx.Done():
		log.Info("shutdown signal received")
	case serveErr := <-errCh:
		if serveErr != nil {
			return serveErr
		}
	}

	shutdownCtx, cancel := context.WithTimeout(context.Background(), cfg.ShutdownTimeout)
	defer cancel()

	if shutdownErr := srv.Shutdown(shutdownCtx); shutdownErr != nil {
		return shutdownErr
	}

	log.Info("iron-api stopped cleanly")
	return nil
}
