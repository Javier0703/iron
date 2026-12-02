package openfoodfacts_test

import (
	"context"
	"errors"
	"io"
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"
	"time"

	"github.com/Javier0703/iron/backend/internal/modules/nutrition/openfoodfacts"
)

func writeTestBody(t *testing.T, w http.ResponseWriter, body string) {
	t.Helper()
	if _, err := io.WriteString(w, body); err != nil {
		t.Errorf("write mock response: %v", err)
	}
}

func TestLookupByBarcodeNormalizesMacrosAndNineMicronutrients(t *testing.T) {
	var capturedUA, capturedPath string
	srv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		capturedUA = r.Header.Get("User-Agent")
		capturedPath = r.URL.Path
		w.Header().Set("Content-Type", "application/json")
		writeTestBody(t, w, `{
			"code": "8480000123456",
			"status": 1,
			"product": {
				"product_name_es": "  <b>Avena</b> molida\tintegral  ",
				"brands": "Hacendado, Mercadona",
				"serving_quantity": "60",
				"nutrition_data_per": "100g",
				"nutriments": {
					"energy-kcal_100g": 375,
					"proteins_100g": "15,0",
					"carbohydrates_100g": 58.5,
					"fat_100g": 6.7,
					"sugars_100g": 1.2,
					"fiber_100g": 10.0,
					"saturated-fat_100g": 1.2,
					"monounsaturated-fat_100g": 2.3,
					"polyunsaturated-fat_100g": 2.5,
					"trans-fat_100g": 0,
					"salt_100g": 0.02,
					"sodium_100g": 0.008,
					"cholesterol_100g": 0.005
				}
			}
		}`)
	}))
	defer srv.Close()

	client := openfoodfacts.NewClient(srv.URL, "IRONApp/1.0 (test)", 2*time.Second, srv.Client())
	food, found, err := client.LookupByBarcode(context.Background(), "8480000123456")
	if err != nil {
		t.Fatalf("LookupByBarcode failed: %v", err)
	}
	if !found {
		t.Fatal("expected food to be found")
	}
	if capturedUA != "IRONApp/1.0 (test)" {
		t.Fatalf("expected custom User-Agent, got %q", capturedUA)
	}
	if capturedPath != "/api/v2/product/8480000123456.json" {
		t.Fatalf("unexpected request path %q", capturedPath)
	}
	if food.Name != "Avena molida integral" {
		t.Fatalf("expected sanitized name, got %q", food.Name)
	}
	if food.Brand == nil || *food.Brand != "Hacendado" {
		t.Fatalf("expected first brand Hacendado, got %v", food.Brand)
	}
	if food.BaseAmountG != 100 || food.DefaultServingG != 60 || food.ServingLabel != "g" {
		t.Fatalf("unexpected serving metadata: base=%v def=%v label=%q", food.BaseAmountG, food.DefaultServingG, food.ServingLabel)
	}
	if food.Kcal != 375 || food.ProteinG != 15 || food.CarbsG != 58.5 || food.FatsG != 6.7 {
		t.Fatalf("unexpected macros: %+v", food)
	}
	if food.Micronutrients == nil ||
		food.Micronutrients.SugarsG == nil || *food.Micronutrients.SugarsG != 1.2 ||
		food.Micronutrients.FiberG == nil || *food.Micronutrients.FiberG != 10 ||
		food.Micronutrients.SaturatedFatG == nil || *food.Micronutrients.SaturatedFatG != 1.2 ||
		food.Micronutrients.MonounsaturatedFatG == nil || *food.Micronutrients.MonounsaturatedFatG != 2.3 ||
		food.Micronutrients.PolyunsaturatedFatG == nil || *food.Micronutrients.PolyunsaturatedFatG != 2.5 ||
		food.Micronutrients.TransFatG == nil || *food.Micronutrients.TransFatG != 0 ||
		food.Micronutrients.SaltG == nil || *food.Micronutrients.SaltG != 0.02 ||
		food.Micronutrients.SodiumMg == nil || *food.Micronutrients.SodiumMg != 8 ||
		food.Micronutrients.CholesterolMg == nil || *food.Micronutrients.CholesterolMg != 5 {
		t.Fatalf("unexpected micronutrients: %+v", food.Micronutrients)
	}
}

func TestNormalizeProductKJLiquidFallbackAndOutOfRangeMicros(t *testing.T) {
	raw := openfoodfacts.RawProductResponse{
		Code:   "8410000000011",
		Status: 1,
		Product: &openfoodfacts.RawProduct{
			ProductName:      "Bebida de soja",
			NutritionDataPer: "100ml",
			Nutriments: openfoodfacts.RawNutriments{
				EnergyKJ100g:      openfoodfacts.FlexFloat{Value: 167.36, Valid: true}, // 40 kcal
				Proteins100g:      openfoodfacts.FlexFloat{Value: 3.1, Valid: true},
				Carbohydrates100g: openfoodfacts.FlexFloat{Value: 2.5, Valid: true},
				Fat100g:           openfoodfacts.FlexFloat{Value: 1.8, Valid: true},
				Sugars100g:        openfoodfacts.FlexFloat{Value: -5, Valid: true},     // invalid -> nil
				Sodium100g:        openfoodfacts.FlexFloat{Value: 99999, Valid: true},  // absurd -> nil
				Fiber100g:         openfoodfacts.FlexFloat{Value: 0.6, Valid: true},    // valid
			},
		},
	}

	food, ok := openfoodfacts.NormalizeProduct("8410000000011", raw)
	if !ok {
		t.Fatal("expected valid normalized liquid food")
	}
	if food.ServingLabel != "ml" {
		t.Fatalf("expected ml serving_label, got %q", food.ServingLabel)
	}
	if food.Kcal != 40 {
		t.Fatalf("expected 40 kcal from kJ conversion, got %v", food.Kcal)
	}
	if food.Micronutrients.SugarsG != nil || food.Micronutrients.SodiumMg != nil {
		t.Fatalf("expected invalid/absurd micros discarded to nil, got %+v", food.Micronutrients)
	}
	if food.Micronutrients.FiberG == nil || *food.Micronutrients.FiberG != 0.6 {
		t.Fatalf("expected fiber_g 0.6 preserved, got %+v", food.Micronutrients)
	}
}

func TestLookupByBarcodeHandlesIncomplete404TimeoutAndCorruptJSON(t *testing.T) {
	t.Run("incomplete product without macros", func(t *testing.T) {
		srv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, _ *http.Request) {
			writeTestBody(t, w, `{"code":"12345678","status":1,"product":{"product_name":"Sin datos","nutriments":{}}}`)
		}))
		defer srv.Close()

		c := openfoodfacts.NewClient(srv.URL, "", 2*time.Second, srv.Client())
		_, found, err := c.LookupByBarcode(context.Background(), "12345678")
		if err != nil || found {
			t.Fatalf("expected (found=false, err=nil), got found=%v err=%v", found, err)
		}
	})

	t.Run("absurd negative macro rejected", func(t *testing.T) {
		srv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, _ *http.Request) {
			writeTestBody(t, w, `{"code":"12345678","status":1,"product":{"product_name":"Alimento invalido","nutriments":{"proteins_100g":-3,"energy-kcal_100g":100}}}`)
		}))
		defer srv.Close()

		c := openfoodfacts.NewClient(srv.URL, "", 2*time.Second, srv.Client())
		_, found, err := c.LookupByBarcode(context.Background(), "12345678")
		if err != nil || found {
			t.Fatalf("expected (found=false, err=nil) for negative macro, got found=%v err=%v", found, err)
		}
	})

	t.Run("http 404 or status 0", func(t *testing.T) {
		srv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
			if strings.Contains(r.URL.Path, "00000000") {
				w.WriteHeader(http.StatusNotFound)
				return
			}
			writeTestBody(t, w, `{"code":"11111111","status":0}`)
		}))
		defer srv.Close()

		c := openfoodfacts.NewClient(srv.URL, "", 2*time.Second, srv.Client())
		if _, found, err := c.LookupByBarcode(context.Background(), "00000000"); err != nil || found {
			t.Fatalf("expected (false, nil) on 404, got found=%v err=%v", found, err)
		}
		if _, found, err := c.LookupByBarcode(context.Background(), "11111111"); err != nil || found {
			t.Fatalf("expected (false, nil) on status 0, got found=%v err=%v", found, err)
		}
	})

	t.Run("timeout returns ErrUpstreamUnavailable", func(t *testing.T) {
		srv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, _ *http.Request) {
			time.Sleep(250 * time.Millisecond)
			writeTestBody(t, w, `{"status":1}`)
		}))
		defer srv.Close()

		c := openfoodfacts.NewClient(srv.URL, "", 50*time.Millisecond, srv.Client())
		_, found, err := c.LookupByBarcode(context.Background(), "8480000123456")
		if found || !errors.Is(err, openfoodfacts.ErrUpstreamUnavailable) {
			t.Fatalf("expected ErrUpstreamUnavailable on timeout, got found=%v err=%v", found, err)
		}
	})

	t.Run("corrupt json returns ErrUpstreamUnavailable", func(t *testing.T) {
		srv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, _ *http.Request) {
			writeTestBody(t, w, `{not valid json`)
		}))
		defer srv.Close()

		c := openfoodfacts.NewClient(srv.URL, "", 2*time.Second, srv.Client())
		_, found, err := c.LookupByBarcode(context.Background(), "8480000123456")
		if found || !errors.Is(err, openfoodfacts.ErrUpstreamUnavailable) {
			t.Fatalf("expected ErrUpstreamUnavailable on corrupt JSON, got found=%v err=%v", found, err)
		}
	})
}

type mockHTTPDoer struct {
	fn func(req *http.Request) (*http.Response, error)
}

func (m mockHTTPDoer) Do(req *http.Request) (*http.Response, error) {
	return m.fn(req)
}

func TestClientCustomHTTPDoerError(t *testing.T) {
	c := openfoodfacts.NewClient("https://example.invalid", "", 500*time.Millisecond, mockHTTPDoer{
		fn: func(_ *http.Request) (*http.Response, error) {
			return nil, errors.New("dial tcp timeout")
		},
	})
	_, found, err := c.LookupByBarcode(context.Background(), "8480000123456")
	if found || !errors.Is(err, openfoodfacts.ErrUpstreamUnavailable) {
		t.Fatalf("expected ErrUpstreamUnavailable, got found=%v err=%v", found, err)
	}
}
