package auth_test

import (
	"context"
	"crypto/rand"
	"crypto/rsa"
	"encoding/base64"
	"encoding/json"
	"math/big"
	"net/http"
	"net/http/httptest"
	"testing"
	"time"

	"github.com/golang-jwt/jwt/v5"

	"github.com/Javier0703/iron/backend/internal/modules/auth"
)

func TestJWKSOAuthVerifierGoogleAndApple(t *testing.T) {
	privKey, err := rsa.GenerateKey(rand.Reader, 2048)
	if err != nil {
		t.Fatalf("generate rsa key: %v", err)
	}

	const kid = "test-kid-1"
	jwksPayload := map[string]any{
		"keys": []map[string]any{
			{
				"kid": kid,
				"kty": "RSA",
				"alg": "RS256",
				"use": "sig",
				"n":   base64.RawURLEncoding.EncodeToString(privKey.N.Bytes()),
				"e":   base64.RawURLEncoding.EncodeToString(big.NewInt(int64(privKey.E)).Bytes()),
			},
		},
	}

	srv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, _ *http.Request) {
		w.Header().Set("Content-Type", "application/json")
		if encErr := json.NewEncoder(w).Encode(jwksPayload); encErr != nil {
			t.Errorf("encode jwks: %v", encErr)
		}
	}))
	defer srv.Close()

	verifier := auth.NewJWKSOAuthVerifierWithEndpoints(
		[]string{"google-client-1"},
		[]string{"com.iron.app"},
		srv.URL,
		srv.URL,
		srv.Client(),
	)

	now := time.Now().UTC()
	googleToken := signRS256IDToken(t, privKey, kid, jwt.MapClaims{
		"iss":            "https://accounts.google.com",
		"aud":            "google-client-1",
		"sub":            "google-sub-123",
		"email":          "Athlete@Example.com",
		"email_verified": true,
		"name":           "Javier Test",
		"iat":            now.Unix(),
		"exp":            now.Add(10 * time.Minute).Unix(),
	})

	claims, err := verifier.VerifyIDToken(context.Background(), auth.ProviderGoogle, googleToken)
	if err != nil {
		t.Fatalf("verify google token: %v", err)
	}
	if claims.Subject != "google-sub-123" || claims.Email != "athlete@example.com" || !claims.EmailVerified {
		t.Fatalf("unexpected google claims: %+v", claims)
	}

	appleToken := signRS256IDToken(t, privKey, kid, jwt.MapClaims{
		"iss":            "https://appleid.apple.com",
		"aud":            "com.iron.app",
		"sub":            "apple-sub-999",
		"email":          "apple@example.com",
		"email_verified": "true",
		"iat":            now.Unix(),
		"exp":            now.Add(10 * time.Minute).Unix(),
	})

	appleClaims, err := verifier.VerifyIDToken(context.Background(), auth.ProviderApple, appleToken)
	if err != nil {
		t.Fatalf("verify apple token: %v", err)
	}
	if appleClaims.Subject != "apple-sub-999" || !appleClaims.EmailVerified {
		t.Fatalf("unexpected apple claims: %+v", appleClaims)
	}

	// Wrong audience must fail
	badAudToken := signRS256IDToken(t, privKey, kid, jwt.MapClaims{
		"iss": "https://appleid.apple.com",
		"aud": "wrong-client",
		"sub": "apple-sub-999",
		"iat": now.Unix(),
		"exp": now.Add(10 * time.Minute).Unix(),
	})
	if _, err := verifier.VerifyIDToken(context.Background(), auth.ProviderApple, badAudToken); err == nil {
		t.Fatal("expected audience mismatch error")
	}
}

func signRS256IDToken(t *testing.T, priv *rsa.PrivateKey, kid string, claims jwt.MapClaims) string {
	t.Helper()
	tok := jwt.NewWithClaims(jwt.SigningMethodRS256, claims)
	tok.Header["kid"] = kid
	signed, err := tok.SignedString(priv)
	if err != nil {
		t.Fatalf("sign RS256 token: %v", err)
	}
	return signed
}
