package config_test

import (
	"testing"

	"github.com/Javier0703/iron/backend/internal/platform/config"
)

func TestLoadRequiresDatabaseURL(t *testing.T) {
	t.Setenv("DATABASE_URL", "")
	_, err := config.Load()
	if err == nil {
		t.Fatal("expected error when DATABASE_URL is missing, got nil")
	}
}

func TestLoadParsesDefaultsAndOrigins(t *testing.T) {
	t.Setenv("DATABASE_URL", "postgres://iron:iron@localhost:5432/iron?sslmode=disable")
	t.Setenv("CORS_ALLOWED_ORIGINS", "http://localhost:3000, https://iron.app")
	t.Setenv("RATE_LIMIT_RPS", "15.5")
	t.Setenv("RATE_LIMIT_BURST", "30")

	cfg, err := config.Load()
	if err != nil {
		t.Fatalf("unexpected error loading config: %v", err)
	}
	if cfg.HTTPAddr != ":8080" {
		t.Fatalf("expected default HTTPAddr :8080, got %q", cfg.HTTPAddr)
	}
	if len(cfg.CORSAllowedOrigins) != 2 || cfg.CORSAllowedOrigins[1] != "https://iron.app" {
		t.Fatalf("unexpected CORS origins: %#v", cfg.CORSAllowedOrigins)
	}
	if cfg.RateLimitRPS != 15.5 || cfg.RateLimitBurst != 30 {
		t.Fatalf("unexpected rate limit settings: rps=%v burst=%d", cfg.RateLimitRPS, cfg.RateLimitBurst)
	}
}

func TestLoadRequiresStrongJWTSecretInProduction(t *testing.T) {
	t.Setenv("DATABASE_URL", "postgres://iron:iron@localhost:5433/iron?sslmode=disable")
	t.Setenv("APP_ENV", "production")
	t.Setenv("JWT_SECRET", "too-short")

	if _, err := config.Load(); err == nil {
		t.Fatal("expected error when JWT_SECRET is too short in production")
	}

	t.Setenv("JWT_SECRET", "0123456789abcdef0123456789abcdef")
	t.Setenv("JWT_ACCESS_TTL", "10m")
	t.Setenv("GOOGLE_CLIENT_IDS", "gid-1, gid-2")
	t.Setenv("APPLE_CLIENT_IDS", "aid-1")

	cfg, err := config.Load()
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	if cfg.JWTAccessTTL.Minutes() != 10 {
		t.Fatalf("expected 10m JWT_ACCESS_TTL, got %v", cfg.JWTAccessTTL)
	}
	if len(cfg.GoogleClientIDs) != 2 || len(cfg.AppleClientIDs) != 1 {
		t.Fatalf("unexpected OAuth client IDs: google=%v apple=%v", cfg.GoogleClientIDs, cfg.AppleClientIDs)
	}
}
