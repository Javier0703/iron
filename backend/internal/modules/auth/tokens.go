package auth

import (
	"crypto/rand"
	"crypto/sha256"
	"encoding/base64"
	"encoding/hex"
	"errors"
	"fmt"
	"time"

	"github.com/golang-jwt/jwt/v5"
	"github.com/google/uuid"

	"github.com/Javier0703/iron/backend/internal/platform/middleware"
	"github.com/Javier0703/iron/backend/internal/platform/timeutil"
)

// JWTManager issues and validates HS256 JWT access tokens.
type JWTManager struct {
	secret    []byte
	issuer    string
	accessTTL time.Duration
}

// NewJWTManager constructs a JWTManager with the given signing key, issuer, and access token TTL.
func NewJWTManager(secret, issuer string, accessTTL time.Duration) (*JWTManager, error) {
	if len(secret) < 32 {
		return nil, errors.New("auth.NewJWTManager: secret must be at least 32 bytes")
	}
	if issuer == "" {
		issuer = "iron-api"
	}
	if accessTTL <= 0 {
		accessTTL = 15 * time.Minute
	}
	return &JWTManager{
		secret:    []byte(secret),
		issuer:    issuer,
		accessTTL: accessTTL,
	}, nil
}

// IssueAccessToken signs a short-lived JWT access token for userID.
func (m *JWTManager) IssueAccessToken(userID uuid.UUID, now time.Time) (string, time.Time, error) {
	issuedAt := timeutil.TruncateMillisUTC(now)
	expiresAt := timeutil.TruncateMillisUTC(issuedAt.Add(m.accessTTL))

	jti, err := uuid.NewV7()
	if err != nil {
		return "", time.Time{}, fmt.Errorf("auth.IssueAccessToken jti: %w", err)
	}

	claims := jwt.RegisteredClaims{
		Issuer:    m.issuer,
		Subject:   userID.String(),
		IssuedAt:  jwt.NewNumericDate(issuedAt),
		NotBefore: jwt.NewNumericDate(issuedAt),
		ExpiresAt: jwt.NewNumericDate(expiresAt),
		ID:        jti.String(),
	}

	tok := jwt.NewWithClaims(jwt.SigningMethodHS256, claims)
	signed, err := tok.SignedString(m.secret)
	if err != nil {
		return "", time.Time{}, fmt.Errorf("auth.IssueAccessToken sign: %w", err)
	}
	return signed, expiresAt, nil
}

// VerifyAccessToken validates signature, algorithm, issuer, expiration, and UUID claims.
func (m *JWTManager) VerifyAccessToken(tokenStr string) (middleware.AccessClaims, error) {
	var claims jwt.RegisteredClaims
	parsed, err := jwt.ParseWithClaims(
		tokenStr,
		&claims,
		func(t *jwt.Token) (any, error) {
			if _, ok := t.Method.(*jwt.SigningMethodHMAC); !ok || t.Method.Alg() != jwt.SigningMethodHS256.Alg() {
				return nil, fmt.Errorf("unexpected signing method %v", t.Header["alg"])
			}
			return m.secret, nil
		},
		jwt.WithIssuer(m.issuer),
		jwt.WithValidMethods([]string{jwt.SigningMethodHS256.Alg()}),
		jwt.WithExpirationRequired(),
	)
	if err != nil || !parsed.Valid {
		return middleware.AccessClaims{}, ErrTokenInvalid
	}

	userID, err := uuid.Parse(claims.Subject)
	if err != nil || userID == uuid.Nil {
		return middleware.AccessClaims{}, ErrTokenInvalid
	}
	tokenID, err := uuid.Parse(claims.ID)
	if err != nil {
		tokenID = uuid.Nil
	}

	var exp time.Time
	if claims.ExpiresAt != nil {
		exp = timeutil.TruncateMillisUTC(claims.ExpiresAt.Time)
	}

	return middleware.AccessClaims{
		UserID:    userID,
		TokenID:   tokenID,
		ExpiresAt: exp,
	}, nil
}

// GenerateOpaqueToken generates a cryptographically random URL-safe token and its SHA-256 hex digest.
func GenerateOpaqueToken(numBytes int) (raw string, sha256Hex string, err error) {
	if numBytes < 24 {
		numBytes = 32
	}
	buf := make([]byte, numBytes)
	if _, err := rand.Read(buf); err != nil {
		return "", "", fmt.Errorf("auth.GenerateOpaqueToken: %w", err)
	}
	raw = base64.RawURLEncoding.EncodeToString(buf)
	return raw, HashToken(raw), nil
}

// HashToken returns the lowercase SHA-256 hex digest of an opaque token.
func HashToken(raw string) string {
	sum := sha256.Sum256([]byte(raw))
	return hex.EncodeToString(sum[:])
}
