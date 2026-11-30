package auth

import (
	"context"

	"github.com/google/uuid"
)

// IdentityRecord represents a verified user authentication credential.
type IdentityRecord struct {
	ID              uuid.UUID
	UserID          uuid.UUID
	Provider        string
	ProviderSubject string
}

// Service defines the public cross-module contract of the auth module.
type Service interface {
	FindIdentity(ctx context.Context, provider, subject string) (IdentityRecord, error)
}
