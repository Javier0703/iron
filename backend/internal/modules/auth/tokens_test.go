package auth_test

import (
	"testing"
	"time"

	"github.com/google/uuid"

	"github.com/Javier0703/iron/backend/internal/modules/auth"
)

func TestJWTManagerIssueAndVerify(t *testing.T) {
	mgr, err := auth.NewJWTManager("0123456789abcdef0123456789abcdef", "iron-api", 15*time.Minute)
	if err != nil {
		t.Fatalf("create JWTManager: %v", err)
	}

	uid, err := uuid.NewV7()
	if err != nil {
		t.Fatalf("uuid v7: %v", err)
	}

	now := time.Now().UTC()
	tok, exp, err := mgr.IssueAccessToken(uid, now)
	if err != nil {
		t.Fatalf("issue access token: %v", err)
	}
	if exp.Sub(now) < 14*time.Minute {
		t.Fatalf("unexpected expiration: %v", exp)
	}

	claims, err := mgr.VerifyAccessToken(tok)
	if err != nil {
		t.Fatalf("verify valid token: %v", err)
	}
	if claims.UserID != uid {
		t.Fatalf("expected userID %s, got %s", uid, claims.UserID)
	}

	// Wrong secret must fail
	otherMgr, err := auth.NewJWTManager("fedcba9876543210fedcba9876543210", "iron-api", 15*time.Minute)
	if err != nil {
		t.Fatalf("create other JWTManager: %v", err)
	}
	if _, err := otherMgr.VerifyAccessToken(tok); err == nil {
		t.Fatal("expected verification failure with wrong signing secret")
	}

	// Expired token must fail
	expiredTok, _, err := mgr.IssueAccessToken(uid, now.Add(-1*time.Hour))
	if err != nil {
		t.Fatalf("issue expired token: %v", err)
	}
	if _, err := mgr.VerifyAccessToken(expiredTok); err == nil {
		t.Fatal("expected verification failure for expired token")
	}
}

func TestGenerateOpaqueTokenAndHash(t *testing.T) {
	raw, digest, err := auth.GenerateOpaqueToken(32)
	if err != nil {
		t.Fatalf("generate opaque token: %v", err)
	}
	if len(raw) < 32 {
		t.Fatalf("expected >= 32 chars raw token, got %d", len(raw))
	}
	if len(digest) != 64 {
		t.Fatalf("expected 64-char sha256 hex digest, got %d", len(digest))
	}
	if auth.HashToken(raw) != digest {
		t.Fatal("HashToken did not match GenerateOpaqueToken digest")
	}
}
