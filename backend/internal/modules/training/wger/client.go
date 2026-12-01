package wger

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"net/http"
	"strings"
	"time"
)

// ExerciseInfoPage models a paginated response from wger /api/v2/exerciseinfo/.
type ExerciseInfoPage struct {
	Count   int               `json:"count"`
	Next    *string           `json:"next"`
	Results []RawExerciseInfo `json:"results"`
}

// Client fetches exercise catalog pages from wger REST API v2.
type Client struct {
	baseURL string
	http    *http.Client
}

// NewClient constructs a wger REST API v2 HTTP client with a strict per-request timeout.
func NewClient(baseURL string, httpClient *http.Client) *Client {
	trimmed := strings.TrimRight(strings.TrimSpace(baseURL), "/")
	if trimmed == "" {
		trimmed = "https://wger.de/api/v2"
	}
	if httpClient == nil {
		httpClient = &http.Client{Timeout: 10 * time.Second}
	}
	return &Client{
		baseURL: trimmed,
		http:    httpClient,
	}
}

// FetchExerciseInfoPage fetches one page from /exerciseinfo/ using either pageURL (pagination next link) or limit/offset.
func (c *Client) FetchExerciseInfoPage(ctx context.Context, pageURL string, limit, offset int) (page ExerciseInfoPage, retErr error) {
	target := strings.TrimSpace(pageURL)
	if target == "" {
		target = fmt.Sprintf("%s/exerciseinfo/?limit=%d&offset=%d", c.baseURL, limit, offset)
	}

	reqCtx, cancel := context.WithTimeout(ctx, 10*time.Second)
	defer cancel()

	req, err := http.NewRequestWithContext(reqCtx, http.MethodGet, target, nil)
	if err != nil {
		return ExerciseInfoPage{}, fmt.Errorf("wger.FetchExerciseInfoPage build request: %w", err)
	}
	req.Header.Set("User-Agent", "IRONApp/1.0 (+https://iron.app; exercise-seeder)")
	req.Header.Set("Accept", "application/json")

	resp, err := c.http.Do(req)
	if err != nil {
		return ExerciseInfoPage{}, fmt.Errorf("wger.FetchExerciseInfoPage request: %w", err)
	}
	defer func() {
		if closeErr := resp.Body.Close(); closeErr != nil {
			retErr = errors.Join(retErr, fmt.Errorf("wger.FetchExerciseInfoPage close body: %w", closeErr))
		}
	}()

	if resp.StatusCode != http.StatusOK {
		return ExerciseInfoPage{}, fmt.Errorf("wger.FetchExerciseInfoPage unexpected status %d", resp.StatusCode)
	}

	if err := json.NewDecoder(resp.Body).Decode(&page); err != nil {
		return ExerciseInfoPage{}, fmt.Errorf("wger.FetchExerciseInfoPage decode: %w", err)
	}
	return page, nil
}
