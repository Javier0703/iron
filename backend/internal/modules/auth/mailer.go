package auth

import (
	"context"
	"log/slog"
)

// LogEmailSender implements EmailSender by emitting structured slog audit records (safe for dev/CI).
type LogEmailSender struct {
	log    *slog.Logger
	appEnv string
}

// NewLogEmailSender constructs a LogEmailSender.
func NewLogEmailSender(log *slog.Logger, appEnv string) *LogEmailSender {
	return &LogEmailSender{log: log, appEnv: appEnv}
}

// SendPasswordReset logs a password recovery dispatch without leaking tokens in production logs.
func (s *LogEmailSender) SendPasswordReset(_ context.Context, msg PasswordResetEmail) error {
	if s.log == nil {
		return nil
	}
	attrs := []any{
		slog.String("user_id", msg.UserID.String()),
		slog.String("expires_at", msg.ExpiresAt.UTC().Format("2006-01-02T15:04:05.000Z")),
	}
	if s.appEnv != "production" {
		attrs = append(attrs, slog.String("dev_reset_token", msg.RawToken))
	}
	s.log.Info("auth.password_reset_dispatched", attrs...)
	return nil
}
