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
	JWTSecret          string
	JWTIssuer          string
	JWTAccessTTL       time.Duration
	RefreshTokenTTL    time.Duration
	PasswordResetTTL   time.Duration
	GoogleClientIDs        []string
	AppleClientIDs         []string
	WgerAPIBaseURL         string
	OpenFoodFactsBaseURL   string
	OpenFoodFactsTimeout   time.Duration
	OpenFoodFactsUserAgent string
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
	origins := parseCSV(originsRaw)

	appEnv := getEnvOrDefault("APP_ENV", "development")
	jwtSecret := strings.TrimSpace(os.Getenv("JWT_SECRET"))
	if jwtSecret == "" {
		if strings.EqualFold(appEnv, "production") {
			return Config{}, errors.New("config.Load: JWT_SECRET is required in production")
		}
		jwtSecret = "iron-dev-local-jwt-signing-key-32bytes-minimum" //nolint:gosec // dev-only fallback; production fails above if unset
	} else if strings.EqualFold(appEnv, "production") && len(jwtSecret) < 32 {
		return Config{}, errors.New("config.Load: JWT_SECRET must be at least 32 characters in production")
	}

	jwtAccessTTL, err := parseDurationEnv("JWT_ACCESS_TTL", 15*time.Minute)
	if err != nil {
		return Config{}, fmt.Errorf("config.Load JWT_ACCESS_TTL: %w", err)
	}
	if jwtAccessTTL <= 0 {
		return Config{}, errors.New("config.Load: JWT_ACCESS_TTL must be positive")
	}

	refreshTTL, err := parseDurationEnv("REFRESH_TOKEN_TTL", 30*24*time.Hour)
	if err != nil {
		return Config{}, fmt.Errorf("config.Load REFRESH_TOKEN_TTL: %w", err)
	}
	if refreshTTL <= 0 {
		return Config{}, errors.New("config.Load: REFRESH_TOKEN_TTL must be positive")
	}

	resetTTL, err := parseDurationEnv("PASSWORD_RESET_TTL", 30*time.Minute)
	if err != nil {
		return Config{}, fmt.Errorf("config.Load PASSWORD_RESET_TTL: %w", err)
	}
	if resetTTL <= 0 {
		return Config{}, errors.New("config.Load: PASSWORD_RESET_TTL must be positive")
	}

	googleIDs := parseCSV(os.Getenv("GOOGLE_CLIENT_IDS"))
	if len(googleIDs) == 0 {
		googleIDs = parseCSV(os.Getenv("GOOGLE_CLIENT_ID"))
	}
	appleIDs := parseCSV(os.Getenv("APPLE_CLIENT_IDS"))
	if len(appleIDs) == 0 {
		appleIDs = parseCSV(os.Getenv("APPLE_CLIENT_ID"))
	}

	offTimeout, err := parseDurationEnv("OPENFOODFACTS_TIMEOUT", 3500*time.Millisecond)
	if err != nil {
		return Config{}, fmt.Errorf("config.Load OPENFOODFACTS_TIMEOUT: %w", err)
	}
	if offTimeout <= 0 || offTimeout > 3500*time.Millisecond {
		return Config{}, errors.New("config.Load: OPENFOODFACTS_TIMEOUT must be between 1ms and 3.5s")
	}

	return Config{
		AppEnv:                 appEnv,
		AppVersion:             getEnvOrDefault("APP_VERSION", "0.1.0"),
		HTTPAddr:               getEnvOrDefault("HTTP_ADDR", ":8080"),
		DatabaseURL:            dbURL,
		LogLevel:               getEnvOrDefault("LOG_LEVEL", "info"),
		CORSAllowedOrigins:     origins,
		RateLimitRPS:           rps,
		RateLimitBurst:         burst,
		TrustProxyHeaders:      trustProxy,
		DBMaxConns:             int32(maxConns), //nolint:gosec // bounded config value
		DBMinConns:             int32(minConns), //nolint:gosec // bounded config value
		DBMaxConnLifetime:      30 * time.Minute,
		ShutdownTimeout:        10 * time.Second,
		JWTSecret:              jwtSecret,
		JWTIssuer:              getEnvOrDefault("JWT_ISSUER", "iron-api"),
		JWTAccessTTL:           jwtAccessTTL,
		RefreshTokenTTL:        refreshTTL,
		PasswordResetTTL:       resetTTL,
		GoogleClientIDs:        googleIDs,
		AppleClientIDs:         appleIDs,
		WgerAPIBaseURL:         strings.TrimRight(getEnvOrDefault("WGER_API_BASE_URL", "https://wger.de/api/v2"), "/"),
		OpenFoodFactsBaseURL:   strings.TrimRight(getEnvOrDefault("OPENFOODFACTS_BASE_URL", "https://world.openfoodfacts.org"), "/"),
		OpenFoodFactsTimeout:   offTimeout,
		OpenFoodFactsUserAgent: getEnvOrDefault("OPENFOODFACTS_USER_AGENT", "IRONApp/1.0 (+https://iron.app; contact@iron.app)"),
	}, nil
}

func parseCSV(raw string) []string {
	var out []string
	for _, item := range strings.Split(raw, ",") {
		trimmed := strings.TrimSpace(item)
		if trimmed != "" {
			out = append(out, trimmed)
		}
	}
	return out
}

func parseDurationEnv(key string, fallback time.Duration) (time.Duration, error) {
	raw := strings.TrimSpace(os.Getenv(key))
	if raw == "" {
		return fallback, nil
	}
	d, err := time.ParseDuration(raw)
	if err != nil {
		return 0, fmt.Errorf("invalid duration %q: %w", raw, err)
	}
	return d, nil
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
