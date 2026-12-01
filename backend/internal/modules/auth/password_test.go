package auth_test

import (
	"strings"
	"testing"

	"github.com/Javier0703/iron/backend/internal/modules/auth"
)

func TestArgon2idHasherHashAndVerify(t *testing.T) {
	hasher := auth.NewArgon2idHasher()

	h1, err := hasher.Hash("SuperSecret123!")
	if err != nil {
		t.Fatalf("hash password: %v", err)
	}
	if !strings.HasPrefix(h1, "$argon2id$v=19$") {
		t.Fatalf("expected PHC argon2id prefix, got %q", h1)
	}

	h2, err := hasher.Hash("SuperSecret123!")
	if err != nil {
		t.Fatalf("hash password second time: %v", err)
	}
	if h1 == h2 {
		t.Fatal("expected random salt to produce distinct hashes")
	}

	ok, err := hasher.Verify("SuperSecret123!", h1)
	if err != nil || !ok {
		t.Fatalf("expected valid password to verify true, got ok=%v err=%v", ok, err)
	}

	ok, err = hasher.Verify("WrongPassword!", h1)
	if err != nil {
		t.Fatalf("unexpected verify error on mismatch: %v", err)
	}
	if ok {
		t.Fatal("expected wrong password to verify false")
	}

	if _, err := hasher.Verify("pass", "not-a-valid-phc-string"); err == nil {
		t.Fatal("expected error for malformed hash format")
	}
}
