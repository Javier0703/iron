package middleware

import (
	"log/slog"
	"net"
	"net/http"
	"strings"
	"sync"
	"time"

	"github.com/Javier0703/iron/backend/internal/platform/httpx"
)

type visitorBucket struct {
	tokens   float64
	lastSeen time.Time
}

// RateLimiter implements an in-memory per-IP token bucket with bounded state eviction.
type RateLimiter struct {
	mu                sync.Mutex
	rps               float64
	burst             float64
	trustProxyHeaders bool
	visitors          map[string]*visitorBucket
	lastCleanup       time.Time
	log               *slog.Logger
}

// NewRateLimiter constructs a per-IP RateLimiter without spawning background goroutines.
// When trustProxyHeaders is false, X-Forwarded-For is ignored to prevent rate-limit spoofing.
func NewRateLimiter(rps float64, burst int, trustProxyHeaders bool, log *slog.Logger) *RateLimiter {
	return &RateLimiter{
		rps:               rps,
		burst:             float64(burst),
		trustProxyHeaders: trustProxyHeaders,
		visitors:          make(map[string]*visitorBucket),
		lastCleanup:       time.Now().UTC(),
		log:               log,
	}
}

// Handler returns the Chi-compatible HTTP middleware enforcing token bucket limits.
func (rl *RateLimiter) Handler(next http.Handler) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		ip := extractClientIP(r, rl.trustProxyHeaders)
		if !rl.allow(ip, time.Now().UTC()) {
			w.Header().Set("Retry-After", "1")
			httpx.WriteError(
				w,
				rl.log,
				http.StatusTooManyRequests,
				"RATE_LIMITED",
				"Too many requests. Please slow down.",
				GetRequestID(r.Context()),
				nil,
			)
			return
		}
		next.ServeHTTP(w, r)
	})
}

func (rl *RateLimiter) allow(ip string, now time.Time) bool {
	rl.mu.Lock()
	defer rl.mu.Unlock()

	if now.Sub(rl.lastCleanup) > 3*time.Minute {
		for k, v := range rl.visitors {
			if now.Sub(v.lastSeen) > 5*time.Minute {
				delete(rl.visitors, k)
			}
		}
		rl.lastCleanup = now
	}

	b, exists := rl.visitors[ip]
	if !exists {
		rl.visitors[ip] = &visitorBucket{
			tokens:   rl.burst - 1,
			lastSeen: now,
		}
		return true
	}

	elapsed := now.Sub(b.lastSeen).Seconds()
	if elapsed > 0 {
		b.tokens += elapsed * rl.rps
		if b.tokens > rl.burst {
			b.tokens = rl.burst
		}
	}
	b.lastSeen = now

	if b.tokens < 1.0 {
		return false
	}
	b.tokens -= 1.0
	return true
}

func extractClientIP(r *http.Request, trustProxyHeaders bool) string {
	if trustProxyHeaders {
		if xff := strings.TrimSpace(r.Header.Get("X-Forwarded-For")); xff != "" {
			first := strings.TrimSpace(strings.Split(xff, ",")[0])
			if first != "" {
				return first
			}
		}
	}
	host, _, err := net.SplitHostPort(strings.TrimSpace(r.RemoteAddr))
	if err == nil && host != "" {
		return host
	}
	return r.RemoteAddr
}
