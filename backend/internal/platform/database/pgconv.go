package database

import (
	"errors"
	"fmt"
	"math"
	"strconv"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgconn"
	"github.com/jackc/pgx/v5/pgtype"

	"github.com/Javier0703/iron/backend/internal/platform/timeutil"
)

// TimestamptzFromTime converts t into a UTC millisecond-truncated pgtype.Timestamptz.
func TimestamptzFromTime(t time.Time) pgtype.Timestamptz {
	return pgtype.Timestamptz{
		Time:  timeutil.TruncateMillisUTC(t),
		Valid: true,
	}
}

// TimestamptzFromTimePtr converts an optional time pointer into a pgtype.Timestamptz.
func TimestamptzFromTimePtr(t *time.Time) pgtype.Timestamptz {
	if t == nil {
		return pgtype.Timestamptz{}
	}
	return TimestamptzFromTime(*t)
}

// TimestamptzFromMillis converts UTC epoch milliseconds into pgtype.Timestamptz.
func TimestamptzFromMillis(ms int64) pgtype.Timestamptz {
	return pgtype.Timestamptz{
		Time:  timeutil.FromUnixMilli(ms),
		Valid: true,
	}
}

// TimestamptzFromMillisPtr converts optional UTC epoch milliseconds into pgtype.Timestamptz.
func TimestamptzFromMillisPtr(ms *int64) pgtype.Timestamptz {
	if ms == nil {
		return pgtype.Timestamptz{}
	}
	return TimestamptzFromMillis(*ms)
}

// TimestamptzToMillisPtr converts a pgtype.Timestamptz into optional UTC epoch milliseconds.
func TimestamptzToMillisPtr(ts pgtype.Timestamptz) *int64 {
	if !ts.Valid {
		return nil
	}
	ms := timeutil.ToUnixMilli(ts.Time)
	return &ms
}

// TextFromPtr converts an optional string pointer into pgtype.Text.
func TextFromPtr(s *string) pgtype.Text {
	if s == nil {
		return pgtype.Text{}
	}
	return pgtype.Text{String: *s, Valid: true}
}

// TextFromNonEmpty converts a string into pgtype.Text, treating empty string as NULL.
func TextFromNonEmpty(s string) pgtype.Text {
	if s == "" {
		return pgtype.Text{}
	}
	return pgtype.Text{String: s, Valid: true}
}

// TextToPtr converts pgtype.Text into an optional string pointer.
func TextToPtr(t pgtype.Text) *string {
	if !t.Valid {
		return nil
	}
	v := t.String
	return &v
}

// UUIDFromPtr converts an optional UUID pointer into pgtype.UUID.
func UUIDFromPtr(id *uuid.UUID) pgtype.UUID {
	if id == nil {
		return pgtype.UUID{}
	}
	return pgtype.UUID{Bytes: *id, Valid: true}
}

// UUIDToPtr converts pgtype.UUID into an optional UUID pointer.
func UUIDToPtr(id pgtype.UUID) *uuid.UUID {
	if !id.Valid {
		return nil
	}
	v := uuid.UUID(id.Bytes)
	return &v
}

// Int4FromPtr converts an optional int32 pointer into pgtype.Int4.
func Int4FromPtr(v *int32) pgtype.Int4 {
	if v == nil {
		return pgtype.Int4{}
	}
	return pgtype.Int4{Int32: *v, Valid: true}
}

// Int4FromIntPtr converts an optional int pointer into pgtype.Int4 with overflow check.
func Int4FromIntPtr(v *int) (pgtype.Int4, error) {
	if v == nil {
		return pgtype.Int4{}, nil
	}
	if *v < math.MinInt32 || *v > math.MaxInt32 {
		return pgtype.Int4{}, fmt.Errorf("value %d overflows int32", *v)
	}
	return pgtype.Int4{Int32: int32(*v), Valid: true}, nil
}

// Int4ToIntPtr converts pgtype.Int4 into an optional int pointer.
func Int4ToIntPtr(v pgtype.Int4) *int {
	if !v.Valid {
		return nil
	}
	out := int(v.Int32)
	return &out
}

// Int4ToInt32Ptr converts pgtype.Int4 into an optional int32 pointer.
func Int4ToInt32Ptr(v pgtype.Int4) *int32 {
	if !v.Valid {
		return nil
	}
	out := v.Int32
	return &out
}

// Int2FromIntPtr converts an optional int pointer into pgtype.Int2 with overflow check.
func Int2FromIntPtr(v *int) (pgtype.Int2, error) {
	if v == nil {
		return pgtype.Int2{}, nil
	}
	if *v < math.MinInt16 || *v > math.MaxInt16 {
		return pgtype.Int2{}, fmt.Errorf("value %d overflows int16", *v)
	}
	return pgtype.Int2{Int16: int16(*v), Valid: true}, nil
}

// Int2ToIntPtr converts pgtype.Int2 into an optional int pointer.
func Int2ToIntPtr(v pgtype.Int2) *int {
	if !v.Valid {
		return nil
	}
	out := int(v.Int16)
	return &out
}

// DateFromString parses a YYYY-MM-DD date string into pgtype.Date.
func DateFromString(raw string) (pgtype.Date, error) {
	parsed, err := time.Parse("2006-01-02", raw)
	if err != nil {
		return pgtype.Date{}, fmt.Errorf("database.DateFromString %q: %w", raw, err)
	}
	return pgtype.Date{Time: parsed.UTC(), Valid: true}, nil
}

// DateFromStringPtr parses an optional YYYY-MM-DD date pointer into pgtype.Date.
func DateFromStringPtr(raw *string) (pgtype.Date, error) {
	if raw == nil {
		return pgtype.Date{}, nil
	}
	return DateFromString(*raw)
}

// DateToStringPtr converts pgtype.Date into an optional YYYY-MM-DD string pointer.
func DateToStringPtr(d pgtype.Date) *string {
	if !d.Valid {
		return nil
	}
	formatted := d.Time.UTC().Format("2006-01-02")
	return &formatted
}

// DateToString converts pgtype.Date into a YYYY-MM-DD string (empty if NULL).
func DateToString(d pgtype.Date) string {
	if !d.Valid {
		return ""
	}
	return d.Time.UTC().Format("2006-01-02")
}

// Float64ToNumeric converts a finite float64 into pgtype.Numeric with the given decimal scale.
func Float64ToNumeric(v float64, scale int) (pgtype.Numeric, error) {
	if math.IsNaN(v) || math.IsInf(v, 0) {
		return pgtype.Numeric{}, errors.New("database.Float64ToNumeric: non-finite float")
	}
	var num pgtype.Numeric
	formatted := strconv.FormatFloat(v, 'f', scale, 64)
	if err := num.Scan(formatted); err != nil {
		return pgtype.Numeric{}, fmt.Errorf("database.Float64ToNumeric scan %q: %w", formatted, err)
	}
	return num, nil
}

// Float64PtrToNumeric converts an optional finite float64 pointer into pgtype.Numeric.
func Float64PtrToNumeric(v *float64, scale int) (pgtype.Numeric, error) {
	if v == nil {
		return pgtype.Numeric{}, nil
	}
	return Float64ToNumeric(*v, scale)
}

// NumericToFloat64 converts pgtype.Numeric into float64 (0 if NULL).
func NumericToFloat64(n pgtype.Numeric) float64 {
	if !n.Valid {
		return 0
	}
	f8, err := n.Float64Value()
	if err != nil || !f8.Valid {
		return 0
	}
	return f8.Float64
}

// NumericToFloat64Ptr converts pgtype.Numeric into an optional float64 pointer.
func NumericToFloat64Ptr(n pgtype.Numeric) *float64 {
	if !n.Valid {
		return nil
	}
	f8, err := n.Float64Value()
	if err != nil || !f8.Valid {
		return nil
	}
	v := f8.Float64
	return &v
}

// IsUniqueViolation reports whether err is a PostgreSQL 23505 unique constraint error.
func IsUniqueViolation(err error) (string, bool) {
	var pgErr *pgconn.PgError
	if errors.As(err, &pgErr) && pgErr.Code == "23505" {
		return pgErr.ConstraintName, true
	}
	return "", false
}

// IsForeignKeyViolation reports whether err is a PostgreSQL 23503 foreign key violation.
func IsForeignKeyViolation(err error) bool {
	var pgErr *pgconn.PgError
	return errors.As(err, &pgErr) && pgErr.Code == "23503"
}
