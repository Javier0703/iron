package timeutil

import (
	"fmt"
	"time"
)

// RFC3339Milli enforces fixed 3-digit millisecond precision in UTC ISO-8601 strings,
// matching PostgreSQL TIMESTAMPTZ(3) and Drift epoch_ms without subsecond drift.
const RFC3339Milli = "2006-01-02T15:04:05.000Z"

// TruncateMillisUTC converts t to UTC and truncates sub-millisecond nanoseconds
// so PostgreSQL TIMESTAMPTZ(3) never rounds .999500s up to the next millisecond.
func TruncateMillisUTC(t time.Time) time.Time {
	return t.UTC().Truncate(time.Millisecond)
}

// NowUTC returns the current UTC timestamp truncated to millisecond precision.
func NowUTC() time.Time {
	return TruncateMillisUTC(time.Now())
}

// FromUnixMilli constructs a UTC time.Time from epoch milliseconds.
func FromUnixMilli(ms int64) time.Time {
	return time.UnixMilli(ms).UTC()
}

// ToUnixMilli returns the UTC epoch milliseconds after truncating sub-milliseconds.
func ToUnixMilli(t time.Time) int64 {
	return TruncateMillisUTC(t).UnixMilli()
}

// FormatCursorISO formats t as a strict UTC millisecond ISO-8601 cursor string.
func FormatCursorISO(t time.Time) string {
	return TruncateMillisUTC(t).Format(RFC3339Milli)
}

// ParseCursorISO parses an ISO-8601 UTC cursor and truncates to milliseconds.
func ParseCursorISO(raw string) (time.Time, error) {
	parsed, err := time.Parse(time.RFC3339Nano, raw)
	if err != nil {
		return time.Time{}, fmt.Errorf("timeutil.ParseCursorISO %q: %w", raw, err)
	}
	return TruncateMillisUTC(parsed), nil
}
