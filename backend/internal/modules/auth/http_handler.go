package auth

import (
	"errors"
	"log/slog"
	"net"
	"net/http"
	"strings"

	"github.com/go-chi/chi/v5"

	"github.com/Javier0703/iron/backend/internal/platform/httpx"
	"github.com/Javier0703/iron/backend/internal/platform/middleware"
)

// HTTPHandler exposes HTTP endpoints for the auth module under /api/v1/auth.
type HTTPHandler struct {
	svc *Authenticator
	log *slog.Logger
}

// NewHTTPHandler constructs an auth HTTPHandler.
func NewHTTPHandler(svc *Authenticator, log *slog.Logger) *HTTPHandler {
	return &HTTPHandler{svc: svc, log: log}
}

// RegisterRoutes mounts public and authenticated auth endpoints on r.
func (h *HTTPHandler) RegisterRoutes(r chi.Router, authMW func(http.Handler) http.Handler) {
	r.Post("/register", h.register)
	r.Post("/login", h.login)
	r.Post("/refresh", h.refresh)
	r.Post("/oauth", h.oauth)
	r.Post("/oauth/google", h.oauthProvider(ProviderGoogle))
	r.Post("/oauth/apple", h.oauthProvider(ProviderApple))
	r.Post("/forgot-password", h.forgotPassword)
	r.Post("/reset-password", h.resetPassword)

	r.Group(func(protected chi.Router) {
		protected.Use(authMW)
		protected.Post("/logout", h.logout)
	})
}

func (h *HTTPHandler) register(w http.ResponseWriter, r *http.Request) {
	var body struct {
		DisplayName string `json:"display_name"`
		Email       string `json:"email"`
		Password    string `json:"password"`
		AcceptLegal bool   `json:"accept_legal"`
	}
	if err := httpx.DecodeJSON(w, r, httpx.DefaultMaxBodyBytes, &body); err != nil {
		h.writeDecodeError(w, r, err)
		return
	}

	session, err := h.svc.Register(r.Context(), body.DisplayName, body.Email, body.Password, body.AcceptLegal, r.UserAgent(), clientIP(r))
	if err != nil {
		h.writeDomainError(w, r, err)
		return
	}
	httpx.WriteJSON(w, h.log, http.StatusCreated, session)
}

func (h *HTTPHandler) login(w http.ResponseWriter, r *http.Request) {
	var body struct {
		Email      string `json:"email"`
		Password   string `json:"password"`
		RememberMe *bool  `json:"remember_me"`
	}
	if err := httpx.DecodeJSON(w, r, httpx.DefaultMaxBodyBytes, &body); err != nil {
		h.writeDecodeError(w, r, err)
		return
	}

	session, err := h.svc.Login(r.Context(), body.Email, body.Password, r.UserAgent(), clientIP(r))
	if err != nil {
		h.writeDomainError(w, r, err)
		return
	}
	httpx.WriteJSON(w, h.log, http.StatusOK, session)
}

func (h *HTTPHandler) refresh(w http.ResponseWriter, r *http.Request) {
	var body struct {
		RefreshToken string `json:"refresh_token"`
	}
	if err := httpx.DecodeJSON(w, r, httpx.DefaultMaxBodyBytes, &body); err != nil {
		h.writeDecodeError(w, r, err)
		return
	}

	session, err := h.svc.Refresh(r.Context(), body.RefreshToken, r.UserAgent(), clientIP(r))
	if err != nil {
		h.writeDomainError(w, r, err)
		return
	}
	httpx.WriteJSON(w, h.log, http.StatusOK, session)
}

func (h *HTTPHandler) logout(w http.ResponseWriter, r *http.Request) {
	userID, ok := middleware.GetAuthUserID(r.Context())
	if !ok {
		httpx.WriteError(w, h.log, http.StatusUnauthorized, "UNAUTHORIZED", "Authentication required.", middleware.GetRequestID(r.Context()), nil)
		return
	}
	var body struct {
		RefreshToken string `json:"refresh_token"`
	}
	if err := httpx.DecodeOptionalJSON(w, r, httpx.DefaultMaxBodyBytes, &body); err != nil {
		h.writeDecodeError(w, r, err)
		return
	}
	if err := h.svc.Logout(r.Context(), userID, body.RefreshToken); err != nil {
		h.writeDomainError(w, r, err)
		return
	}
	httpx.WriteNoContent(w)
}

func (h *HTTPHandler) oauth(w http.ResponseWriter, r *http.Request) {
	var body struct {
		Provider    string  `json:"provider"`
		IDToken     string  `json:"id_token"`
		DisplayName *string `json:"display_name"`
	}
	if err := httpx.DecodeJSON(w, r, httpx.DefaultMaxBodyBytes, &body); err != nil {
		h.writeDecodeError(w, r, err)
		return
	}
	session, err := h.svc.OAuthSignIn(r.Context(), body.Provider, body.IDToken, body.DisplayName, r.UserAgent(), clientIP(r))
	if err != nil {
		h.writeDomainError(w, r, err)
		return
	}
	httpx.WriteJSON(w, h.log, http.StatusOK, session)
}

func (h *HTTPHandler) oauthProvider(provider string) http.HandlerFunc {
	return func(w http.ResponseWriter, r *http.Request) {
		var body struct {
			IDToken     string  `json:"id_token"`
			DisplayName *string `json:"display_name"`
		}
		if err := httpx.DecodeJSON(w, r, httpx.DefaultMaxBodyBytes, &body); err != nil {
			h.writeDecodeError(w, r, err)
			return
		}
		session, err := h.svc.OAuthSignIn(r.Context(), provider, body.IDToken, body.DisplayName, r.UserAgent(), clientIP(r))
		if err != nil {
			h.writeDomainError(w, r, err)
			return
		}
		httpx.WriteJSON(w, h.log, http.StatusOK, session)
	}
}

func (h *HTTPHandler) forgotPassword(w http.ResponseWriter, r *http.Request) {
	var body struct {
		Email string `json:"email"`
	}
	if err := httpx.DecodeJSON(w, r, httpx.DefaultMaxBodyBytes, &body); err != nil {
		h.writeDecodeError(w, r, err)
		return
	}
	if err := h.svc.ForgotPassword(r.Context(), body.Email); err != nil {
		if errors.Is(err, ErrValidation) {
			httpx.WriteError(w, h.log, http.StatusBadRequest, "VALIDATION_ERROR", err.Error(), middleware.GetRequestID(r.Context()), nil)
			return
		}
		h.writeDomainError(w, r, err)
		return
	}
	httpx.WriteJSON(w, h.log, http.StatusAccepted, map[string]string{
		"message": "If an account exists for that email, recovery instructions have been dispatched.",
	})
}

func (h *HTTPHandler) resetPassword(w http.ResponseWriter, r *http.Request) {
	var body struct {
		Token       string `json:"token"`
		NewPassword string `json:"new_password"`
	}
	if err := httpx.DecodeJSON(w, r, httpx.DefaultMaxBodyBytes, &body); err != nil {
		h.writeDecodeError(w, r, err)
		return
	}
	if err := h.svc.ResetPassword(r.Context(), body.Token, body.NewPassword); err != nil {
		h.writeDomainError(w, r, err)
		return
	}
	httpx.WriteNoContent(w)
}

func (h *HTTPHandler) writeDecodeError(w http.ResponseWriter, r *http.Request, err error) {
	reqID := middleware.GetRequestID(r.Context())
	if errors.Is(err, httpx.ErrBodyTooLarge) {
		httpx.WriteError(w, h.log, http.StatusBadRequest, "BODY_TOO_LARGE", "Request body exceeds allowed size.", reqID, nil)
		return
	}
	httpx.WriteError(w, h.log, http.StatusBadRequest, "INVALID_JSON", "Malformed JSON request body.", reqID, nil)
}

func (h *HTTPHandler) writeDomainError(w http.ResponseWriter, r *http.Request, err error) {
	reqID := middleware.GetRequestID(r.Context())
	var valErr *ValidationError
	switch {
	case errors.As(err, &valErr):
		httpx.WriteError(w, h.log, http.StatusUnprocessableEntity, "VALIDATION_ERROR", valErr.Message, reqID, valErr.Details)
	case errors.Is(err, ErrValidation):
		httpx.WriteError(w, h.log, http.StatusUnprocessableEntity, "VALIDATION_ERROR", err.Error(), reqID, nil)
	case errors.Is(err, ErrEmailAlreadyExists):
		httpx.WriteError(w, h.log, http.StatusConflict, "EMAIL_TAKEN", "Email is already registered.", reqID, map[string]any{"field": "email"})
	case errors.Is(err, ErrInvalidCredentials):
		httpx.WriteError(w, h.log, http.StatusUnauthorized, "INVALID_CREDENTIALS", "Invalid email or password.", reqID, nil)
	case errors.Is(err, ErrTokenReuseDetected):
		httpx.WriteError(w, h.log, http.StatusUnauthorized, "TOKEN_REUSE_DETECTED", "Refresh token reuse detected. Session family revoked.", reqID, nil)
	case errors.Is(err, ErrTokenInvalid):
		httpx.WriteError(w, h.log, http.StatusUnauthorized, "UNAUTHORIZED", "Invalid or expired token.", reqID, nil)
	case errors.Is(err, ErrOAuthFailed):
		httpx.WriteError(w, h.log, http.StatusUnauthorized, "OAUTH_FAILED", "OAuth identity verification failed.", reqID, nil)
	case errors.Is(err, ErrResetTokenInvalid):
		httpx.WriteError(w, h.log, http.StatusUnprocessableEntity, "INVALID_RESET_TOKEN", "Password reset token is invalid or expired.", reqID, nil)
	default:
		if h.log != nil {
			h.log.Error("auth handler internal error", slog.String("request_id", reqID), slog.String("error", err.Error()))
		}
		httpx.WriteError(w, h.log, http.StatusInternalServerError, "INTERNAL_ERROR", "An internal server error occurred.", reqID, nil)
	}
}

func clientIP(r *http.Request) string {
	host, _, err := net.SplitHostPort(strings.TrimSpace(r.RemoteAddr))
	if err == nil && host != "" {
		return host
	}
	return strings.TrimSpace(r.RemoteAddr)
}
