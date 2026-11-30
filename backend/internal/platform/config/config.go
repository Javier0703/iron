package config

import (
	"errors"
	"fmt"
	"os"
	"strconv"
	"strings"
	"time"

	"github.com/joho/godotenv"
)

// Config holds immutable runtime settings for the IRON API server.
type Config struct {
	AppEnv             string
	AppVersion         string
	HTTPAddr           string
	DatabaseURL        string
	LogLevel           string
	CORSAllowedOrigins []string
	RateLimitRPS       float64
	RateLimitBurst     int
	TrustProxyHeaders  bool
	DBMaxConns         int32
	DBMinConns         int32
	DBMaxConnLifetime  time.Duration
	ShutdownTimeout    time.Duration
}

// Load reads optional .env files and environment variables, validating mandatory settings.
func Load(envFiles ...string) (Config, error) {
	for _, file := range envFiles {
		if file == "" {
			continue
		}
		if _, err := os.Stat(file); err == nil {
			if loadErr := godotenv.Load(file); loadErr != nil {
				return Config{}, fmt.Errorf("config.Load dotenv %q: %w", file, loadErr)
			}
		}
	}

	rps, err := parseFloatEnv("RATE_LIMIT_RPS", 20.0)
	if err != nil {
		return Config{}, fmt.Errorf("config.Load RATE_LIMIT_RPS: %w", err)
	}
	if rps <= 0 {
		return Config{}, errors.New("config.Load: RATE_LIMIT_RPS must be positive")
	}

	burst, err := parseIntEnv("RATE_LIMIT_BURST", 40)
	if err != nil {
		return Config{}, fmt.Errorf("config.Load RATE_LIMIT_BURST: %w", err)
	}
	if burst < 1 {
		return Config{}, errors.New("config.Load: RATE_LIMIT_BURST must be >= 1")
	}

	maxConns, err := parseIntEnv("DB_MAX_CONNS", 10)
	if err != nil {
		return Config{}, fmt.Errorf("config.Load DB_MAX_CONNS: %w", err)
	}
	minConns, err := parseIntEnv("DB_MIN_CONNS", 1)
	if err != nil {
		return Config{}, fmt.Errorf("config.Load DB_MIN_CONNS: %w", err)
	}

	trustProxy, err := parseBoolEnv("TRUST_PROXY_HEADERS", false)
	if err != nil {
		return Config{}, fmt.Errorf("config.Load TRUST_PROXY_HEADERS: %w", err)
	}

	dbURL := strings.TrimSpace(os.Getenv("DATABASE_URL"))
	if dbURL == "" {
		return Config{}, errors.New("config.Load: DATABASE_URL is required")
	}

	originsRaw := getEnvOrDefault("CORS_ALLOWED_ORIGINS", "http://localhost:3000,http://localhost:8080")
	var origins []string
	for _, item := range strings.Split(originsRaw, ",") {
		trimmed := strings.TrimSpace(item)
		if trimmed != "" {
			origins = append(origins, trimmed)
		}
	}

	return Config{
		AppEnv:             getEnvOrDefault("APP_ENV", "development"),
		AppVersion:         getEnvOrDefault("APP_VERSION", "0.1.0"),
		HTTPAddr:           getEnvOrDefault("HTTP_ADDR", ":8080"),
		DatabaseURL:        dbURL,
		LogLevel:           getEnvOrDefault("LOG_LEVEL", "info"),
		CORSAllowedOrigins: origins,
		RateLimitRPS:       rps,
		RateLimitBurst:     burst,
		TrustProxyHeaders:  trustProxy,
		DBMaxConns:         int32(maxConns), //nolint:gosec // bounded config value
		DBMinConns:         int32(minConns), //nolint:gosec // bounded config value
		DBMaxConnLifetime:  30 * time.Minute,
		ShutdownTimeout:    10 * time.Second,
	}, nil
}

func getEnvOrDefault(key, fallback string) string {
	val := strings.TrimSpace(os.Getenv(key))
	if val == "" {
		return fallback
	}
	return val
}

func parseIntEnv(key string, fallback int) (int, error) {
	raw := strings.TrimSpace(os.Getenv(key))
	if raw == "" {
		return fallback, nil
	}
	v, err := strconv.Atoi(raw)
	if err != nil {
		return 0, fmt.Errorf("invalid integer %q: %w", raw, err)
	}
	return v, nil
}

func parseBoolEnv(key string, fallback bool) (bool, error) {
	raw := strings.TrimSpace(os.Getenv(key))
	if raw == "" {
		return fallback, nil
	}
	v, err := strconv.ParseBool(raw)
	if err != nil {
		return false, fmt.Errorf("invalid boolean %q: %w", raw, err)
	}
	return v, nil
}

func parseFloatEnv(key string, fallback float64) (float64, error) {
	raw := strings.TrimSpace(os.Getenv(key))
	if raw == "" {
		return fallback, nil
	}
	v, err := strconv.ParseFloat(raw, 64)
	if err != nil {
		return 0, fmt.Errorf("invalid float %q: %w", raw, err)
	}
	return v, nil
}
