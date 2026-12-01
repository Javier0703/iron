package auth

import (
	"context"
	"crypto/rsa"
	"encoding/base64"
	"encoding/json"
	"errors"
	"fmt"
	"math/big"
	"net/http"
	"strconv"
	"strings"
	"sync"
	"time"

	"github.com/golang-jwt/jwt/v5"
)

const (
	googleJWKSURL = "https://www.googleapis.com/oauth2/v3/certs"
	appleJWKSURL  = "https://appleid.apple.com/auth/keys"
)

// JWKSOAuthVerifier validates Google and Apple RS256 OIDC ID tokens against provider JWKS endpoints.
type JWKSOAuthVerifier struct {
	client         *http.Client
	googleClientID []string
	appleClientID  []string
	googleJWKSURL  string
	appleJWKSURL   string

	mu    sync.RWMutex
	cache map[string]cachedJWKS
}

type cachedJWKS struct {
	keys      map[string]*rsa.PublicKey
	fetchedAt time.Time
}

// NewJWKSOAuthVerifier constructs a production OAuth ID token verifier backed by Google & Apple JWKS.
func NewJWKSOAuthVerifier(googleClientIDs, appleClientIDs []string, client *http.Client) *JWKSOAuthVerifier {
	if client == nil {
		client = &http.Client{Timeout: 3500 * time.Millisecond}
	}
	return &JWKSOAuthVerifier{
		client:         client,
		googleClientID: append([]string(nil), googleClientIDs...),
		appleClientID:  append([]string(nil), appleClientIDs...),
		googleJWKSURL:  googleJWKSURL,
		appleJWKSURL:   appleJWKSURL,
		cache:          make(map[string]cachedJWKS),
	}
}

// NewJWKSOAuthVerifierWithEndpoints constructs a JWKSOAuthVerifier with custom JWKS URLs for testing.
func NewJWKSOAuthVerifierWithEndpoints(googleClientIDs, appleClientIDs []string, googleURL, appleURL string, client *http.Client) *JWKSOAuthVerifier {
	v := NewJWKSOAuthVerifier(googleClientIDs, appleClientIDs, client)
	if googleURL != "" {
		v.googleJWKSURL = googleURL
	}
	if appleURL != "" {
		v.appleJWKSURL = appleURL
	}
	return v
}

type oidcTokenClaims struct {
	jwt.RegisteredClaims
	Email         string `json:"email"`
	EmailVerified any    `json:"email_verified"`
	Name          string `json:"name"`
}

// VerifyIDToken verifies a Google or Apple ID token signature, issuer, audience, and expiry.
func (v *JWKSOAuthVerifier) VerifyIDToken(ctx context.Context, provider, idToken string) (OAuthClaims, error) {
	var jwksURL string
	var allowedIssuers []string
	var allowedAudiences []string

	switch provider {
	case ProviderGoogle:
		jwksURL = v.googleJWKSURL
		allowedIssuers = []string{"https://accounts.google.com", "accounts.google.com"}
		allowedAudiences = v.googleClientID
	case ProviderApple:
		jwksURL = v.appleJWKSURL
		allowedIssuers = []string{"https://appleid.apple.com"}
		allowedAudiences = v.appleClientID
	default:
		return OAuthClaims{}, fmt.Errorf("%w: unsupported provider %q", ErrOAuthFailed, provider)
	}

	if len(allowedAudiences) == 0 {
		return OAuthClaims{}, fmt.Errorf("%w: %s client IDs not configured", ErrOAuthFailed, provider)
	}

	var claims oidcTokenClaims
	parsed, err := jwt.ParseWithClaims(
		idToken,
		&claims,
		func(t *jwt.Token) (any, error) {
			if _, ok := t.Method.(*jwt.SigningMethodRSA); !ok {
				return nil, fmt.Errorf("unexpected signing method %v", t.Header["alg"])
			}
			kid, ok := t.Header["kid"].(string)
			if !ok || strings.TrimSpace(kid) == "" {
				return nil, errors.New("missing kid header")
			}
			return v.lookupPublicKey(ctx, provider, jwksURL, kid)
		},
		jwt.WithValidMethods([]string{jwt.SigningMethodRS256.Alg()}),
		jwt.WithExpirationRequired(),
	)
	if err != nil || !parsed.Valid {
		return OAuthClaims{}, fmt.Errorf("%w: token signature or claims invalid", ErrOAuthFailed)
	}

	if !containsString(allowedIssuers, claims.Issuer) {
		return OAuthClaims{}, fmt.Errorf("%w: invalid issuer %q", ErrOAuthFailed, claims.Issuer)
	}
	if !audienceMatches(claims.Audience, allowedAudiences) {
		return OAuthClaims{}, fmt.Errorf("%w: audience mismatch", ErrOAuthFailed)
	}
	if strings.TrimSpace(claims.Subject) == "" {
		return OAuthClaims{}, fmt.Errorf("%w: missing subject", ErrOAuthFailed)
	}

	return OAuthClaims{
		Provider:      provider,
		Subject:       claims.Subject,
		Email:         strings.ToLower(strings.TrimSpace(claims.Email)),
		EmailVerified: parseBoolClaim(claims.EmailVerified),
		DisplayName:   strings.TrimSpace(claims.Name),
	}, nil
}

func (v *JWKSOAuthVerifier) lookupPublicKey(ctx context.Context, provider, jwksURL, kid string) (*rsa.PublicKey, error) {
	v.mu.RLock()
	cached, exists := v.cache[provider]
	if exists && time.Since(cached.fetchedAt) < 15*time.Minute {
		if key, ok := cached.keys[kid]; ok {
			v.mu.RUnlock()
			return key, nil
		}
	}
	v.mu.RUnlock()

	keys, err := v.fetchJWKS(ctx, jwksURL)
	if err != nil {
		return nil, err
	}

	v.mu.Lock()
	v.cache[provider] = cachedJWKS{keys: keys, fetchedAt: time.Now().UTC()}
	v.mu.Unlock()

	key, ok := keys[kid]
	if !ok {
		return nil, fmt.Errorf("kid %q not found in JWKS", kid)
	}
	return key, nil
}

func (v *JWKSOAuthVerifier) fetchJWKS(ctx context.Context, jwksURL string) (out map[string]*rsa.PublicKey, retErr error) {
	reqCtx, cancel := context.WithTimeout(ctx, 3500*time.Millisecond)
	defer cancel()

	req, err := http.NewRequestWithContext(reqCtx, http.MethodGet, jwksURL, nil)
	if err != nil {
		return nil, fmt.Errorf("auth.fetchJWKS build request: %w", err)
	}
	req.Header.Set("User-Agent", "IRONApp/1.0 (+https://iron.app)")
	req.Header.Set("Accept", "application/json")

	resp, err := v.client.Do(req)
	if err != nil {
		return nil, fmt.Errorf("auth.fetchJWKS request: %w", err)
	}
	defer func() {
		if closeErr := resp.Body.Close(); closeErr != nil {
			retErr = errors.Join(retErr, fmt.Errorf("auth.fetchJWKS close body: %w", closeErr))
		}
	}()

	if resp.StatusCode != http.StatusOK {
		return nil, fmt.Errorf("auth.fetchJWKS unexpected status %d", resp.StatusCode)
	}

	var payload struct {
		Keys []struct {
			Kid string `json:"kid"`
			Kty string `json:"kty"`
			N   string `json:"n"`
			E   string `json:"e"`
		} `json:"keys"`
	}
	if err := json.NewDecoder(resp.Body).Decode(&payload); err != nil {
		return nil, fmt.Errorf("auth.fetchJWKS decode: %w", err)
	}

	out = make(map[string]*rsa.PublicKey, len(payload.Keys))
	for _, k := range payload.Keys {
		if k.Kty != "RSA" || k.Kid == "" || k.N == "" || k.E == "" {
			continue
		}
		pub, err := parseRSAPublicKey(k.N, k.E)
		if err != nil {
			continue
		}
		out[k.Kid] = pub
	}
	return out, nil
}

func parseRSAPublicKey(nB64, eB64 string) (*rsa.PublicKey, error) {
	nBytes, err := base64.RawURLEncoding.DecodeString(nB64)
	if err != nil {
		return nil, err
	}
	eBytes, err := base64.RawURLEncoding.DecodeString(eB64)
	if err != nil {
		return nil, err
	}
	n := new(big.Int).SetBytes(nBytes)
	e := new(big.Int).SetBytes(eBytes)
	if !e.IsInt64() {
		return nil, errors.New("exponent overflows int64")
	}
	exp := int(e.Int64())
	if exp <= 0 {
		return nil, errors.New("invalid exponent")
	}
	return &rsa.PublicKey{N: n, E: exp}, nil
}

func containsString(list []string, target string) bool {
	for _, item := range list {
		if item == target {
			return true
		}
	}
	return false
}

func audienceMatches(tokenAud jwt.ClaimStrings, allowed []string) bool {
	for _, aud := range tokenAud {
		if containsString(allowed, aud) {
			return true
		}
	}
	return false
}

func parseBoolClaim(raw any) bool {
	switch v := raw.(type) {
	case bool:
		return v
	case string:
		b, err := strconv.ParseBool(strings.TrimSpace(v))
		return err == nil && b
	default:
		return false
	}
}

// MockOAuthVerifier is a deterministic OAuthVerifier implementation for tests and CI.
type MockOAuthVerifier struct {
	mu     sync.RWMutex
	tokens map[string]OAuthClaims
}

// NewMockOAuthVerifier constructs an empty MockOAuthVerifier.
func NewMockOAuthVerifier() *MockOAuthVerifier {
	return &MockOAuthVerifier{
		tokens: make(map[string]OAuthClaims),
	}
}

// RegisterToken registers a mock (provider, idToken) -> OAuthClaims mapping.
func (m *MockOAuthVerifier) RegisterToken(provider, idToken string, claims OAuthClaims) {
	m.mu.Lock()
	defer m.mu.Unlock()
	claims.Provider = provider
	m.tokens[provider+":"+idToken] = claims
}

// VerifyIDToken resolves registered mock tokens or returns ErrOAuthFailed.
func (m *MockOAuthVerifier) VerifyIDToken(_ context.Context, provider, idToken string) (OAuthClaims, error) {
	m.mu.RLock()
	defer m.mu.RUnlock()
	claims, ok := m.tokens[provider+":"+idToken]
	if !ok {
		return OAuthClaims{}, fmt.Errorf("%w: unrecognized test token", ErrOAuthFailed)
	}
	return claims, nil
}
