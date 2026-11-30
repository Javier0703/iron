package timeutil_test

import (
	"testing"
	"time"

	"github.com/Javier0703/iron/backend/internal/platform/timeutil"
)

func TestTruncateMillisUTCDoesNotRoundUpSubMilliseconds(t *testing.T) {
	// 2026-11-30T21:00:00.999900Z -> must truncate to .999Z, never round to 21:00:01.000Z
	raw := time.Date(2026, 11, 30, 21, 0, 0, 999_900_000, time.UTC)

	truncated := timeutil.TruncateMillisUTC(raw)
	if got := timeutil.FormatCursorISO(truncated); got != "2026-11-30T21:00:00.999Z" {
		t.Fatalf("expected 2026-11-30T21:00:00.999Z, got %q", got)
	}

	ms := timeutil.ToUnixMilli(raw)
	roundTrip := timeutil.FromUnixMilli(ms)
	if !roundTrip.Equal(truncated) {
		t.Fatalf("expected lossless ms round-trip %v == %v", roundTrip, truncated)
	}

	parsed, err := timeutil.ParseCursorISO("2026-11-30T21:00:00.999Z")
	if err != nil {
		t.Fatalf("ParseCursorISO failed: %v", err)
	}
	if parsed.UnixMilli() != ms {
		t.Fatalf("expected parsed ms %d == %d", parsed.UnixMilli(), ms)
	}
}
