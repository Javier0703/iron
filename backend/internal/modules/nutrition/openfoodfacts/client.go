package openfoodfacts

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"net/http"
	"net/url"
	"strings"
	"time"

	"github.com/Javier0703/iron/backend/internal/modules/nutrition"
)

const (
	defaultBaseURL   = "https://world.openfoodfacts.org"
	defaultUserAgent = "IRONApp/1.0 (+https://iron.app; contact@iron.app)"
	defaultTimeout   = 3500 * time.Millisecond
	maxResponseBytes = 2 << 20 // 2 MiB safety cap
	productFields    = "code,status,status_verbose,product_name,product_name_es,product_name_en,generic_name,generic_name_es,brands,quantity,serving_size,serving_quantity,nutrition_data_per,nutriments"
)

var (
	// ErrProductNotFound indicates the requested barcode does not exist on OpenFoodFacts.
	ErrProductNotFound = errors.New("openfoodfacts product not found")
	// ErrUpstreamUnavailable indicates OpenFoodFacts returned a server error, timed out, or sent invalid JSON.
	ErrUpstreamUnavailable = errors.New("openfoodfacts upstream unavailable")
)

// HTTPDoer abstracts HTTP request execution for deterministic unit tests without live network traffic.
type HTTPDoer interface {
	Do(req *http.Request) (*http.Response, error)
}

// Client consumes OpenFoodFacts API v2 product endpoints with strict timeout and User-Agent headers.
type Client struct {
	baseURL   string
	userAgent string
	timeout   time.Duration
	http      HTTPDoer
}

// NewClient constructs an OpenFoodFacts API v2 client with safe defaults and bounded timeout (<= 3.5s).
func NewClient(baseURL, userAgent string, timeout time.Duration, httpClient HTTPDoer) *Client {
	trimmedURL := strings.TrimRight(strings.TrimSpace(baseURL), "/")
	if trimmedURL == "" {
		trimmedURL = defaultBaseURL
	}
	trimmedUA := strings.TrimSpace(userAgent)
	if trimmedUA == "" {
		trimmedUA = defaultUserAgent
	}
	if timeout <= 0 || timeout > defaultTimeout {
		timeout = defaultTimeout
	}
	if httpClient == nil {
		httpClient = &http.Client{Timeout: timeout}
	}
	return &Client{
		baseURL:   trimmedURL,
		userAgent: trimmedUA,
		timeout:   timeout,
		http:      httpClient,
	}
}

// FetchProductByBarcode queries OpenFoodFacts /api/v2/product/{barcode}.json with context timeout.
func (c *Client) FetchProductByBarcode(ctx context.Context, barcode string) (raw RawProductResponse, retErr error) {
	trimmedCode := strings.TrimSpace(barcode)
	if trimmedCode == "" {
		return RawProductResponse{}, ErrProductNotFound
	}

	target := fmt.Sprintf("%s/api/v2/product/%s.json?fields=%s", c.baseURL, url.PathEscape(trimmedCode), productFields)

	reqCtx, cancel := context.WithTimeout(ctx, c.timeout)
	defer cancel()

	req, err := http.NewRequestWithContext(reqCtx, http.MethodGet, target, nil)
	if err != nil {
		return RawProductResponse{}, fmt.Errorf("%w: build request: %w", ErrUpstreamUnavailable, err)
	}
	req.Header.Set("User-Agent", c.userAgent)
	req.Header.Set("Accept", "application/json")

	resp, err := c.http.Do(req)
	if err != nil {
		return RawProductResponse{}, fmt.Errorf("%w: request failed: %w", ErrUpstreamUnavailable, err)
	}
	defer func() {
		if closeErr := resp.Body.Close(); closeErr != nil {
			retErr = errors.Join(retErr, fmt.Errorf("openfoodfacts close body: %w", closeErr))
		}
	}()

	if resp.StatusCode == http.StatusNotFound {
		return RawProductResponse{}, ErrProductNotFound
	}
	if resp.StatusCode != http.StatusOK {
		return RawProductResponse{}, fmt.Errorf("%w: unexpected status %d", ErrUpstreamUnavailable, resp.StatusCode)
	}

	body, err := io.ReadAll(io.LimitReader(resp.Body, maxResponseBytes))
	if err != nil {
		return RawProductResponse{}, fmt.Errorf("%w: read body: %w", ErrUpstreamUnavailable, err)
	}

	if err := json.Unmarshal(body, &raw); err != nil {
		return RawProductResponse{}, fmt.Errorf("%w: decode json: %w", ErrUpstreamUnavailable, err)
	}
	if raw.Status != 1 || raw.Product == nil {
		return RawProductResponse{}, ErrProductNotFound
	}
	return raw, nil
}

// LookupByBarcode implements nutrition.ExternalFoodProvider, returning normalized SI food data.
func (c *Client) LookupByBarcode(ctx context.Context, barcode string) (nutrition.ExternalFood, bool, error) {
	raw, err := c.FetchProductByBarcode(ctx, barcode)
	if err != nil {
		if errors.Is(err, ErrProductNotFound) {
			return nutrition.ExternalFood{}, false, nil
		}
		return nutrition.ExternalFood{}, false, err
	}
	normalized, ok := NormalizeProduct(barcode, raw)
	if !ok {
		return nutrition.ExternalFood{}, false, nil
	}
	return normalized, true, nil
}
