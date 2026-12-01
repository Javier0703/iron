package httpx

import (
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"net/http"
	"strings"

	"github.com/google/uuid"
)

// DefaultMaxBodyBytes bounds incoming JSON request bodies to 1 MiB.
const DefaultMaxBodyBytes int64 = 1 << 20

var (
	// ErrBodyTooLarge indicates the request body exceeded the allowed byte limit.
	ErrBodyTooLarge = errors.New("request body exceeds maximum allowed size")
	// ErrInvalidJSON indicates malformed JSON, unknown fields, or trailing data.
	ErrInvalidJSON = errors.New("malformed JSON request body")
)

// DecodeJSON enforces maxBytes via http.MaxBytesReader and strictly decodes a single JSON object into dst.
func DecodeJSON(w http.ResponseWriter, r *http.Request, maxBytes int64, dst any) error {
	if maxBytes <= 0 {
		maxBytes = DefaultMaxBodyBytes
	}
	r.Body = http.MaxBytesReader(w, r.Body, maxBytes)
	dec := json.NewDecoder(r.Body)
	dec.DisallowUnknownFields()

	if err := dec.Decode(dst); err != nil {
		var maxErr *http.MaxBytesError
		if errors.As(err, &maxErr) {
			return fmt.Errorf("%w: %w", ErrBodyTooLarge, err)
		}
		return fmt.Errorf("%w: %w", ErrInvalidJSON, err)
	}

	var trailing any
	if err := dec.Decode(&trailing); !errors.Is(err, io.EOF) {
		return fmt.Errorf("%w: unexpected trailing JSON data", ErrInvalidJSON)
	}
	return nil
}

// DecodeOptionalJSON decodes an optional JSON body into dst, treating an empty body as a valid no-op.
func DecodeOptionalJSON(w http.ResponseWriter, r *http.Request, maxBytes int64, dst any) error {
	if r.Body == nil || r.ContentLength == 0 {
		return nil
	}
	if maxBytes <= 0 {
		maxBytes = DefaultMaxBodyBytes
	}
	r.Body = http.MaxBytesReader(w, r.Body, maxBytes)
	dec := json.NewDecoder(r.Body)
	dec.DisallowUnknownFields()

	err := dec.Decode(dst)
	if errors.Is(err, io.EOF) {
		return nil
	}
	if err != nil {
		var maxErr *http.MaxBytesError
		if errors.As(err, &maxErr) {
			return fmt.Errorf("%w: %w", ErrBodyTooLarge, err)
		}
		return fmt.Errorf("%w: %w", ErrInvalidJSON, err)
	}

	var trailing any
	if err := dec.Decode(&trailing); !errors.Is(err, io.EOF) {
		return fmt.Errorf("%w: unexpected trailing JSON data", ErrInvalidJSON)
	}
	return nil
}

// WriteNoContent writes an HTTP 204 No Content response.
func WriteNoContent(w http.ResponseWriter) {
	w.WriteHeader(http.StatusNoContent)
}

// ParseUUID validates and parses a canonical UUID string.
func ParseUUID(raw string) (uuid.UUID, error) {
	trimmed := strings.TrimSpace(raw)
	if trimmed == "" {
		return uuid.Nil, errors.New("httpx.ParseUUID: empty UUID")
	}
	parsed, err := uuid.Parse(trimmed)
	if err != nil {
		return uuid.Nil, fmt.Errorf("httpx.ParseUUID %q: %w", trimmed, err)
	}
	return parsed, nil
}
