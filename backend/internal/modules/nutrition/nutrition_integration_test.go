package nutrition_test

import (
	"bytes"
	"context"
	"encoding/json"
	"fmt"
	"io"
	"math"
	"net/http"
	"net/http/httptest"
	"strings"
	"sync"
	"sync/atomic"
	"testing"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgxpool"

	"github.com/Javier0703/iron/backend/internal/modules/auth"
	"github.com/Javier0703/iron/backend/internal/modules/nutrition"
	"github.com/Javier0703/iron/backend/internal/modules/nutrition/openfoodfacts"
	"github.com/Javier0703/iron/backend/internal/modules/users"
	"github.com/Javier0703/iron/backend/internal/platform/config"
	"github.com/Javier0703/iron/backend/internal/platform/database"
	"github.com/Javier0703/iron/backend/internal/platform/logger"
	"github.com/Javier0703/iron/backend/internal/platform/server"
	"github.com/Javier0703/iron/backend/internal/platform/timeutil"
)

type nutritionTestEnv struct {
	pool     *pgxpool.Pool
	router   http.Handler
	jwt      *auth.JWTManager
	usersSvc *users.Service
	nRepo    *nutrition.PostgresRepository
}

func setupNutritionTestEnv(t *testing.T, offHandler http.HandlerFunc, offTimeout time.Duration) *nutritionTestEnv {
	t.Helper()
	pool := database.OpenTestPool(t)
	log := logger.New("error", io.Discard)

	uRepo := users.NewPostgresRepository(pool)
	usersSvc := users.NewService(uRepo)
	nRepo := nutrition.NewPostgresRepository(pool)

	var ext nutrition.ExternalFoodProvider
	if offHandler != nil {
		srv := httptest.NewServer(offHandler)
		t.Cleanup(srv.Close)
		if offTimeout <= 0 {
			offTimeout = 2 * time.Second
		}
		ext = openfoodfacts.NewClient(srv.URL, "IRONApp/1.0 (integration-test)", offTimeout, srv.Client())
	}

	nSvc := nutrition.NewService(nRepo, usersSvc, ext)
	nHandler := nutrition.NewHTTPHandler(nSvc, log)

	jwtMgr, err := auth.NewJWTManager("test-jwt-secret-key-at-least-32-bytes-long", "iron-api", 15*time.Minute)
	if err != nil {
		t.Fatalf("new jwt manager: %v", err)
	}

	r := server.NewRouter(server.RouterDeps{
		Config: config.Config{
			AppEnv:             "test",
			AppVersion:         "1.0.0-test",
			CORSAllowedOrigins: []string{"*"},
			RateLimitRPS:       1000,
			RateLimitBurst:     1000,
		},
		Logger:         log,
		DB:             pool,
		AuthVerifier:   jwtMgr,
		MountNutrition: nHandler.RegisterRoutes,
	})

	return &nutritionTestEnv{
		pool:     pool,
		router:   r,
		jwt:      jwtMgr,
		usersSvc: usersSvc,
		nRepo:    nRepo,
	}
}

func provisionNutritionUser(t *testing.T, env *nutritionTestEnv, label string) (string, []users.UserMealSlot) {
	t.Helper()
	uid, err := uuid.NewV7()
	if err != nil {
		t.Fatalf("uuid v7: %v", err)
	}
	suffix := strings.ReplaceAll(uuid.NewString(), "-", "")[:8]
	prof, err := env.usersSvc.ProvisionUser(context.Background(), users.ProvisionUserInput{
		ID:          uid,
		Email:       "nutri_" + label + "_" + suffix + "@iron.local",
		DisplayName: "Nutri " + label,
	})
	if err != nil {
		t.Fatalf("provision user: %v", err)
	}
	t.Cleanup(func() {
		ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
		defer cancel()
		if _, delErr := env.pool.Exec(ctx, `DELETE FROM diary_entries WHERE user_id = $1`, prof.ID); delErr != nil {
			t.Errorf("cleanup diary_entries for %s: %v", prof.ID, delErr)
		}
		if _, delErr := env.pool.Exec(ctx, `DELETE FROM recipes WHERE user_id = $1`, prof.ID); delErr != nil {
			t.Errorf("cleanup recipes for %s: %v", prof.ID, delErr)
		}
		if _, delErr := env.pool.Exec(ctx, `DELETE FROM users WHERE id = $1`, prof.ID); delErr != nil {
			t.Errorf("cleanup user %s: %v", prof.ID, delErr)
		}
	})
	tok, _, err := env.jwt.IssueAccessToken(prof.ID, timeutil.NowUTC())
	if err != nil {
		t.Fatalf("issue token: %v", err)
	}
	slots, err := env.usersSvc.ListMealSlots(context.Background(), prof.ID)
	if err != nil || len(slots) == 0 {
		t.Fatalf("list meal slots: %v", err)
	}
	return tok, slots
}

func cleanupPublicBarcodes(t *testing.T, pool *pgxpool.Pool, barcodes ...string) {
	t.Helper()
	t.Cleanup(func() {
		ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
		defer cancel()
		for _, bc := range barcodes {
			if _, err := pool.Exec(ctx, `DELETE FROM foods WHERE owner_user_id IS NULL AND barcode = $1`, bc); err != nil {
				t.Errorf("cleanup public barcode %s: %v", bc, err)
			}
		}
	})
}

func doNutriReq(t *testing.T, r http.Handler, method, path, tok string, body any, headers map[string]string) (int, http.Header, []byte) {
	t.Helper()
	var bodyReader io.Reader
	if body != nil {
		raw, err := json.Marshal(body)
		if err != nil {
			t.Fatalf("marshal body: %v", err)
		}
		bodyReader = bytes.NewReader(raw)
	}
	req, err := http.NewRequestWithContext(context.Background(), method, path, bodyReader)
	if err != nil {
		t.Fatalf("new request: %v", err)
	}
	if body != nil {
		req.Header.Set("Content-Type", "application/json")
	}
	if tok != "" {
		req.Header.Set("Authorization", "Bearer "+tok)
	}
	for k, v := range headers {
		req.Header.Set(k, v)
	}
	rec := httptest.NewRecorder()
	r.ServeHTTP(rec, req)
	res := rec.Result()
	defer func() {
		if closeErr := res.Body.Close(); closeErr != nil {
			t.Errorf("close body: %v", closeErr)
		}
	}()
	raw, err := io.ReadAll(res.Body)
	if err != nil {
		t.Fatalf("read body: %v", err)
	}
	return res.StatusCode, res.Header, raw
}

func TestBarcodeCascadeLocalOFFAutoCacheConcurrentAndErrorHandling(t *testing.T) {
	var offCalls atomic.Int32
	suffix := strings.ReplaceAll(uuid.NewString(), "-", "")[:8]
	bcHitOFF := "8480001" + suffix
	bcConcurrent := "8480002" + suffix
	bcLocal := "8480003" + suffix
	bcNotFound := "8480404" + suffix
	bcCorrupt := "8480500" + suffix
	bcTimeout := "8480504" + suffix

	offHandler := func(w http.ResponseWriter, r *http.Request) {
		offCalls.Add(1)
		switch {
		case strings.Contains(r.URL.Path, bcHitOFF):
			w.Header().Set("Content-Type", "application/json")
			_, _ = fmt.Fprintf(w, `{
				"code":"%s","status":1,
				"product":{
					"product_name_es":"Yogur Proteico Test OFF",
					"brands":"Hacendado",
					"serving_quantity":"125",
					"nutrition_data_per":"100g",
					"nutriments":{
						"energy-kcal_100g":65,"proteins_100g":10.2,"carbohydrates_100g":4.1,"fat_100g":0.5,
						"sugars_100g":4.0,"fiber_100g":0,"saturated-fat_100g":0.3,"salt_100g":0.12,"sodium_100g":0.048
					}
				}
			}`, bcHitOFF)
		case strings.Contains(r.URL.Path, bcConcurrent):
			time.Sleep(40 * time.Millisecond)
			w.Header().Set("Content-Type", "application/json")
			_, _ = fmt.Fprintf(w, `{
				"code":"%s","status":1,
				"product":{
					"product_name":"Bebida Concurrente OFF",
					"nutrition_data_per":"100ml",
					"nutriments":{"energy-kcal_100g":42,"proteins_100g":3.5,"carbohydrates_100g":4.5,"fat_100g":1.1}
				}
			}`, bcConcurrent)
		case strings.Contains(r.URL.Path, bcNotFound):
			w.WriteHeader(http.StatusNotFound)
		case strings.Contains(r.URL.Path, bcCorrupt):
			if _, wErr := io.WriteString(w, `{corrupt-json`); wErr != nil {
				t.Errorf("write corrupt body: %v", wErr)
			}
		case strings.Contains(r.URL.Path, bcTimeout):
			time.Sleep(350 * time.Millisecond)
			if _, wErr := io.WriteString(w, `{"status":1}`); wErr != nil {
				t.Errorf("write timeout body: %v", wErr)
			}
		default:
			w.WriteHeader(http.StatusNotFound)
		}
	}

	env := setupNutritionTestEnv(t, offHandler, 120*time.Millisecond)
	cleanupPublicBarcodes(t, env.pool, bcHitOFF, bcConcurrent)
	tokA, _ := provisionNutritionUser(t, env, "bc_a")
	tokB, _ := provisionNutritionUser(t, env, "bc_b")

	// 1. Local hit -> 0 calls to OFF
	code, _, _ := doNutriReq(t, env.router, http.MethodPost, "/api/v1/nutrition/foods", tokA, map[string]any{
		"name":          "Barrita Local A",
		"barcode":       bcLocal,
		"base_amount_g": 100,
		"serving_label": "g",
		"protein_g":     20,
		"carbs_g":       30,
		"fats_g":        8,
	}, nil)
	if code != http.StatusCreated {
		t.Fatalf("create local food expected 201, got %d", code)
	}
	code, _, raw := doNutriReq(t, env.router, http.MethodGet, "/api/v1/nutrition/foods/barcode/"+bcLocal, tokA, nil, nil)
	if code != http.StatusOK || offCalls.Load() != 0 {
		t.Fatalf("expected 200 and 0 OFF calls on local hit, got code=%d calls=%d body=%s", code, offCalls.Load(), string(raw))
	}

	// 2. Miss local -> hit OFF -> auto-cached in DB -> 2nd call by User B uses DB (OFF calls remains 1)
	code, _, raw = doNutriReq(t, env.router, http.MethodGet, "/api/v1/nutrition/foods/barcode/"+bcHitOFF, tokA, nil, nil)
	if code != http.StatusOK {
		t.Fatalf("expected 200 on OFF hit, got %d: %s", code, string(raw))
	}
	var offFood nutrition.FoodSyncRecord
	if err := json.Unmarshal(raw, &offFood); err != nil {
		t.Fatalf("decode offFood: %v", err)
	}
	if offFood.Source != "openfoodfacts" || offFood.OwnerUserID != nil || offFood.Kcal != 65 || offFood.Micronutrients == nil || offFood.Micronutrients.SodiumMg == nil || *offFood.Micronutrients.SodiumMg != 48 {
		t.Fatalf("unexpected cached OFF food: %+v", offFood)
	}
	if offCalls.Load() != 1 {
		t.Fatalf("expected exactly 1 OFF call after first lookup, got %d", offCalls.Load())
	}

	code, _, raw = doNutriReq(t, env.router, http.MethodGet, "/api/v1/nutrition/foods/barcode/"+bcHitOFF, tokB, nil, nil)
	if code != http.StatusOK || offCalls.Load() != 1 {
		t.Fatalf("expected 2nd lookup by User B to hit DB (0 extra OFF calls), got code=%d calls=%d body=%s", code, offCalls.Load(), string(raw))
	}

	// 3. Concurrent requests for same cold barcode -> both return 200 with same ID and zero 500s
	var wg sync.WaitGroup
	codes := make([]int, 2)
	ids := make([]uuid.UUID, 2)
	for i := 0; i < 2; i++ {
		wg.Add(1)
		go func(idx int) {
			defer wg.Done()
			c, _, b := doNutriReq(t, env.router, http.MethodGet, "/api/v1/nutrition/foods/barcode/"+bcConcurrent, tokA, nil, nil)
			codes[idx] = c
			if c == http.StatusOK {
				var item nutrition.FoodSyncRecord
				if err := json.Unmarshal(b, &item); err == nil {
					ids[idx] = item.ID
				}
			}
		}(i)
	}
	wg.Wait()
	if codes[0] != http.StatusOK || codes[1] != http.StatusOK || ids[0] == uuid.Nil || ids[0] != ids[1] {
		t.Fatalf("expected both concurrent barcode requests to succeed with identical ID, got codes=%v ids=%v", codes, ids)
	}

	// 4. OFF 404 -> 404 FOOD_NOT_FOUND; OFF corrupt JSON / timeout -> controlled 503 UPSTREAM_UNAVAILABLE (never 500)
	c404, _, _ := doNutriReq(t, env.router, http.MethodGet, "/api/v1/nutrition/foods/barcode/"+bcNotFound, tokA, nil, nil)
	if c404 != http.StatusNotFound {
		t.Fatalf("expected 404 on OFF 404, got %d", c404)
	}
	cCorrupt, _, _ := doNutriReq(t, env.router, http.MethodGet, "/api/v1/nutrition/foods/barcode/"+bcCorrupt, tokA, nil, nil)
	if cCorrupt != http.StatusServiceUnavailable {
		t.Fatalf("expected 503 on corrupt OFF JSON, got %d", cCorrupt)
	}
	cTimeout, _, _ := doNutriReq(t, env.router, http.MethodGet, "/api/v1/nutrition/foods/barcode/"+bcTimeout, tokA, nil, nil)
	if cTimeout != http.StatusServiceUnavailable {
		t.Fatalf("expected 503 on OFF timeout, got %d", cTimeout)
	}
}

func TestStaticFoodSeedIdempotentCatalogPaginationAndETag304(t *testing.T) {
	env := setupNutritionTestEnv(t, nil, 0)
	ctx := context.Background()

	// Seed twice consecutively -> idempotent
	if _, err := nutrition.ApplyEmbeddedFoodSeeds(ctx, env.nRepo); err != nil {
		t.Fatalf("seed #1: %v", err)
	}
	if _, err := nutrition.ApplyEmbeddedFoodSeeds(ctx, env.nRepo); err != nil {
		t.Fatalf("seed #2: %v", err)
	}

	var sysCount int64
	if err := env.pool.QueryRow(ctx, `SELECT COUNT(*) FROM foods WHERE source = 'system' AND owner_user_id IS NULL AND deleted_at IS NULL`).Scan(&sysCount); err != nil {
		t.Fatalf("count system foods: %v", err)
	}
	if sysCount < 40 {
		t.Fatalf("expected >= 40 system base foods, got %d", sysCount)
	}

	tok, _ := provisionNutritionUser(t, env, "cat")

	code, hdr, raw := doNutriReq(t, env.router, http.MethodGet, "/api/v1/nutrition/foods/catalog?source=system&limit=15", tok, nil, nil)
	if code != http.StatusOK {
		t.Fatalf("expected 200 on catalog page 1, got %d: %s", code, string(raw))
	}
	etag := hdr.Get("ETag")
	if etag == "" || !strings.Contains(hdr.Get("Cache-Control"), "max-age=3600") {
		t.Fatalf("missing ETag or Cache-Control headers: etag=%q cc=%q", etag, hdr.Get("Cache-Control"))
	}

	var page1 nutrition.FoodCatalogResponse
	if err := json.Unmarshal(raw, &page1); err != nil {
		t.Fatalf("decode page1: %v", err)
	}
	if len(page1.Items) != 15 || !page1.HasMore || page1.TotalCount < 40 || page1.NextCursorTS == nil || page1.NextCursorID == nil {
		t.Fatalf("unexpected page1 catalog response: len=%d hasMore=%v total=%d", len(page1.Items), page1.HasMore, page1.TotalCount)
	}

	// If-None-Match -> 304 Not Modified
	code304, _, _ := doNutriReq(t, env.router, http.MethodGet, "/api/v1/nutrition/foods/catalog?source=system&limit=15", tok, nil, map[string]string{"If-None-Match": etag})
	if code304 != http.StatusNotModified {
		t.Fatalf("expected 304 Not Modified, got %d", code304)
	}

	// Page 2 using keyset cursor -> distinct items
	nextURL := fmt.Sprintf("/api/v1/nutrition/foods/catalog?source=system&limit=15&cursor_ts=%s&cursor_id=%s", *page1.NextCursorTS, page1.NextCursorID.String())
	code2, _, raw2 := doNutriReq(t, env.router, http.MethodGet, nextURL, tok, nil, nil)
	if code2 != http.StatusOK {
		t.Fatalf("expected 200 on catalog page 2, got %d: %s", code2, string(raw2))
	}
	var page2 nutrition.FoodCatalogResponse
	if err := json.Unmarshal(raw2, &page2); err != nil {
		t.Fatalf("decode page2: %v", err)
	}
	if len(page2.Items) == 0 || page2.Items[0].ID == page1.Items[len(page1.Items)-1].ID {
		t.Fatalf("expected distinct page 2 items, got %+v", page2.Items)
	}

	// Text search on Spanish system seed ("Pechuga de pollo")
	cSearch, _, sRaw := doNutriReq(t, env.router, http.MethodGet, "/api/v1/nutrition/foods/search?q=pollo&scope=library", tok, nil, nil)
	if cSearch != http.StatusOK || !strings.Contains(string(sRaw), "Pechuga de pollo") {
		t.Fatalf("expected search hit for pollo, got code=%d body=%s", cSearch, string(sRaw))
	}
}

func TestFoodCRUDCommunityContributionRecipesDiaryWaterAndAntiIDOR(t *testing.T) {
	env := setupNutritionTestEnv(t, nil, 0)
	commBarcode := "84999" + strings.ReplaceAll(uuid.NewString(), "-", "")[:8]
	cleanupPublicBarcodes(t, env.pool, commBarcode)
	tokA, slotsA := provisionNutritionUser(t, env, "crud_a")
	tokB, slotsB := provisionNutritionUser(t, env, "crud_b")

	// 1. Create custom food with auto-calculated kcal + 9 micronutrients
	code, _, raw := doNutriReq(t, env.router, http.MethodPost, "/api/v1/nutrition/foods", tokA, map[string]any{
		"name":              "Avena Proteica Casera",
		"brand":             "Marca Propia",
		"base_amount_g":     100,
		"default_serving_g": 50,
		"serving_label":     "g",
		"protein_g":         20, // 80 kcal
		"carbs_g":           50, // 200 kcal
		"fats_g":            5,  // 45 kcal => 325 kcal
		"micronutrients": map[string]any{
			"sugars_g":              2.5,
			"fiber_g":               8.0,
			"saturated_fat_g":       1.0,
			"monounsaturated_fat_g": 2.0,
			"polyunsaturated_fat_g": 1.5,
			"trans_fat_g":           0.0,
			"salt_g":                0.2,
			"sodium_mg":             80.0,
			"cholesterol_mg":        10.0,
		},
	}, nil)
	if code != http.StatusCreated {
		t.Fatalf("create custom food expected 201, got %d: %s", code, string(raw))
	}
	var foodA nutrition.FoodSyncRecord
	if err := json.Unmarshal(raw, &foodA); err != nil {
		t.Fatalf("decode foodA: %v", err)
	}
	if foodA.Kcal != 325 || foodA.Source != "user" {
		t.Fatalf("expected auto-calculated 325 kcal and source=user, got %+v", foodA)
	}

	// 2. PATCH food: omit fiber_g (keep 8.0), explicitly set brand: null and sugars_g: null (clear to null)
	code, _, raw = doNutriReq(t, env.router, http.MethodPatch, "/api/v1/nutrition/foods/"+foodA.ID.String(), tokA, map[string]any{
		"brand": nil,
		"kcal":  330,
		"micronutrients": map[string]any{
			"sugars_g": nil,
		},
	}, nil)
	if code != http.StatusOK {
		t.Fatalf("patch foodA expected 200, got %d: %s", code, string(raw))
	}
	var updatedFood nutrition.FoodSyncRecord
	if err := json.Unmarshal(raw, &updatedFood); err != nil {
		t.Fatalf("decode updatedFood: %v", err)
	}
	if updatedFood.Brand != nil || updatedFood.Kcal != 330 ||
		updatedFood.Micronutrients == nil ||
		updatedFood.Micronutrients.SugarsG != nil ||
		updatedFood.Micronutrients.FiberG == nil || *updatedFood.Micronutrients.FiberG != 8.0 {
		t.Fatalf("expected brand & sugars_g cleared while fiber_g preserved, got %+v", updatedFood)
	}

	// 3. Contribute food to community catalog -> visible to User B; duplicate barcode returns 409
	code, _, raw = doNutriReq(t, env.router, http.MethodPost, "/api/v1/nutrition/foods", tokA, map[string]any{
		"name":                    "Queso Comunitario",
		"barcode":                 commBarcode,
		"base_amount_g":           100,
		"serving_label":           "g",
		"protein_g":               12,
		"carbs_g":                 3,
		"fats_g":                  1,
		"contribute_to_community": true,
	}, nil)
	if code != http.StatusCreated {
		t.Fatalf("contribute community food expected 201, got %d: %s", code, string(raw))
	}
	var commFood nutrition.FoodSyncRecord
	if err := json.Unmarshal(raw, &commFood); err != nil {
		t.Fatalf("decode commFood: %v", err)
	}
	if commFood.Source != "community" || commFood.OwnerUserID != nil {
		t.Fatalf("expected community food with nil owner, got %+v", commFood)
	}

	// Duplicate community barcode -> 409 BARCODE_ALREADY_EXISTS
	cDup, _, _ := doNutriReq(t, env.router, http.MethodPost, "/api/v1/nutrition/foods", tokB, map[string]any{
		"name":                    "Duplicado",
		"barcode":                 commBarcode,
		"base_amount_g":           100,
		"serving_label":           "g",
		"protein_g":               10,
		"carbs_g":                 1,
		"fats_g":                  1,
		"contribute_to_community": true,
	}, nil)
	if cDup != http.StatusConflict {
		t.Fatalf("expected 409 on duplicate community barcode, got %d", cDup)
	}

	// User B cannot edit or delete community food or User A's private food
	cForbComm, _, _ := doNutriReq(t, env.router, http.MethodPatch, "/api/v1/nutrition/foods/"+commFood.ID.String(), tokB, map[string]any{"name": "Hack"}, nil)
	if cForbComm != http.StatusForbidden {
		t.Fatalf("expected 403 editing community food, got %d", cForbComm)
	}
	cForbPrivGet, _, _ := doNutriReq(t, env.router, http.MethodGet, "/api/v1/nutrition/foods/"+foodA.ID.String(), tokB, nil, nil)
	if cForbPrivGet != http.StatusNotFound {
		t.Fatalf("expected 404 reading User A private food as User B, got %d", cForbPrivGet)
	}
	cForbPrivPatch, _, _ := doNutriReq(t, env.router, http.MethodPatch, "/api/v1/nutrition/foods/"+foodA.ID.String(), tokB, map[string]any{"name": "Hack"}, nil)
	if cForbPrivPatch != http.StatusForbidden {
		t.Fatalf("expected 403 editing User A private food as User B, got %d", cForbPrivPatch)
	}

	// 4. Create composite recipe with 2 ingredients (foodA 50g + commFood 100g, servings_yield 2)
	// foodA 50g => 165 kcal, P 10, C 25, G 2.5, fiber 4.0
	// commFood 100g => 69 kcal, P 12, C 3, G 1
	// total => 234 kcal, P 22, C 28, G 3.5, fiber 4.0 => per serving (/2): 117 kcal, P 11, C 14, G 1.75, fiber 2.0
	code, _, raw = doNutriReq(t, env.router, http.MethodPost, "/api/v1/nutrition/recipes", tokA, map[string]any{
		"name":           "Bol Desayuno",
		"servings_yield": 2,
		"ingredients": []map[string]any{
			{"food_id": foodA.ID, "amount_g": 50, "position": 0},
			{"food_id": commFood.ID, "amount_g": 100, "position": 1},
		},
	}, nil)
	if code != http.StatusCreated {
		t.Fatalf("create recipe expected 201, got %d: %s", code, string(raw))
	}
	var recipeA nutrition.RecipeView
	if err := json.Unmarshal(raw, &recipeA); err != nil {
		t.Fatalf("decode recipeA: %v", err)
	}
	if recipeA.KcalPerServing != 117 || recipeA.ProteinG != 11 || recipeA.CarbsG != 14 || math.Abs(recipeA.FatsG-1.75) > 0.01 ||
		recipeA.Micronutrients == nil || recipeA.Micronutrients.FiberG == nil || *recipeA.Micronutrients.FiberG != 2 {
		t.Fatalf("unexpected computed recipe macros/micros: %+v", recipeA)
	}

	// Servings_yield <= 0 rejected with 422 (div-by-zero protection)
	cDivZero, _, _ := doNutriReq(t, env.router, http.MethodPost, "/api/v1/nutrition/recipes", tokA, map[string]any{
		"name":           "Bad Yield",
		"servings_yield": 0,
		"ingredients":    []map[string]any{{"food_id": commFood.ID, "amount_g": 50, "position": 0}},
	}, nil)
	if cDivZero != http.StatusUnprocessableEntity {
		t.Fatalf("expected 422 for servings_yield=0, got %d", cDivZero)
	}

	// Anti-IDOR: User B cannot reference User A's private food in a recipe or edit User A's recipe
	cIDORRecFood, _, _ := doNutriReq(t, env.router, http.MethodPost, "/api/v1/nutrition/recipes", tokB, map[string]any{
		"name":           "Steal Food",
		"servings_yield": 1,
		"ingredients":    []map[string]any{{"food_id": foodA.ID, "amount_g": 50, "position": 0}},
	}, nil)
	if cIDORRecFood != http.StatusForbidden {
		t.Fatalf("expected 403 referencing User A private food in User B recipe, got %d", cIDORRecFood)
	}
	cIDORRecPut, _, _ := doNutriReq(t, env.router, http.MethodPut, "/api/v1/nutrition/recipes/"+recipeA.ID.String(), tokB, map[string]any{
		"name":           "Hijack",
		"servings_yield": 1,
		"ingredients":    []map[string]any{{"food_id": commFood.ID, "amount_g": 50, "position": 0}},
	}, nil)
	if cIDORRecPut != http.StatusForbidden {
		t.Fatalf("expected 403 updating User A recipe as User B, got %d", cIDORRecPut)
	}

	// 5. Diary entries + Water logs + Daily summary
	const diaryDate = "2026-12-01"
	code, _, raw = doNutriReq(t, env.router, http.MethodPost, "/api/v1/nutrition/diary/entries", tokA, map[string]any{
		"diary_date":   diaryDate,
		"meal_slot_id": slotsA[0].ID,
		"food_id":      foodA.ID,
		"quantity_g":   100, // 330 kcal, fiber 8.0
	}, nil)
	if code != http.StatusCreated {
		t.Fatalf("create diary food entry expected 201, got %d: %s", code, string(raw))
	}
	var entry1 nutrition.DiaryEntrySyncRecord
	if err := json.Unmarshal(raw, &entry1); err != nil {
		t.Fatalf("decode entry1: %v", err)
	}

	code, _, raw = doNutriReq(t, env.router, http.MethodPost, "/api/v1/nutrition/diary/entries", tokA, map[string]any{
		"diary_date":     diaryDate,
		"meal_slot_id":   slotsA[1].ID,
		"recipe_id":      recipeA.ID,
		"quantity_g":     75,
		"servings_count": 1, // 117 kcal, fiber 2.0
	}, nil)
	if code != http.StatusCreated {
		t.Fatalf("create diary recipe entry expected 201, got %d: %s", code, string(raw))
	}
	var entry2 nutrition.DiaryEntrySyncRecord
	if err := json.Unmarshal(raw, &entry2); err != nil {
		t.Fatalf("decode entry2: %v", err)
	}

	// Water logs: +500ml, -250ml -> 250ml; -500ml -> rejected 422
	code, _, raw = doNutriReq(t, env.router, http.MethodPost, "/api/v1/nutrition/water/logs", tokA, map[string]any{
		"diary_date":   diaryDate,
		"amount_ml":    500,
		"step_used_ml": 250,
	}, nil)
	if code != http.StatusCreated {
		t.Fatalf("water +500ml expected 201, got %d: %s", code, string(raw))
	}
	var wl1 nutrition.WaterLogSyncRecord
	if err := json.Unmarshal(raw, &wl1); err != nil {
		t.Fatalf("decode wl1: %v", err)
	}

	code, _, _ = doNutriReq(t, env.router, http.MethodPost, "/api/v1/nutrition/water/logs", tokA, map[string]any{
		"diary_date":   diaryDate,
		"amount_ml":    -250,
		"step_used_ml": 250,
	}, nil)
	if code != http.StatusCreated {
		t.Fatalf("water -250ml expected 201, got %d", code)
	}
	cNegWater, _, _ := doNutriReq(t, env.router, http.MethodPost, "/api/v1/nutrition/water/logs", tokA, map[string]any{
		"diary_date":   diaryDate,
		"amount_ml":    -500,
		"step_used_ml": 500,
	}, nil)
	if cNegWater != http.StatusUnprocessableEntity {
		t.Fatalf("expected 422 when water delta would make total negative, got %d", cNegWater)
	}

	// GET daily diary -> 330 + 117 = 447 kcal, fiber 8 + 2 = 10, water 250 ml
	code, _, raw = doNutriReq(t, env.router, http.MethodGet, "/api/v1/nutrition/diary?date="+diaryDate, tokA, nil, nil)
	if code != http.StatusOK {
		t.Fatalf("get daily diary expected 200, got %d: %s", code, string(raw))
	}
	var diary nutrition.DailyDiaryResponse
	if err := json.Unmarshal(raw, &diary); err != nil {
		t.Fatalf("decode diary: %v", err)
	}
	if diary.TotalKcal != 447 || diary.TotalWaterMl != 250 ||
		diary.TotalMicronutrients == nil || diary.TotalMicronutrients.FiberG == nil || *diary.TotalMicronutrients.FiberG != 10 {
		t.Fatalf("unexpected daily diary totals: %+v", diary)
	}

	// PATCH diary entry2: clear servings_count with null and set quantity_g=150 (2 servings of 75g -> 234 kcal)
	code, _, raw = doNutriReq(t, env.router, http.MethodPatch, "/api/v1/nutrition/diary/entries/"+entry2.ID.String(), tokA, map[string]any{
		"quantity_g":     150,
		"servings_count": nil,
	}, nil)
	if code != http.StatusOK {
		t.Fatalf("patch diary entry2 expected 200, got %d: %s", code, string(raw))
	}
	var updatedEntry2 nutrition.DiaryEntrySyncRecord
	if err := json.Unmarshal(raw, &updatedEntry2); err != nil {
		t.Fatalf("decode updatedEntry2: %v", err)
	}
	if updatedEntry2.ServingsCount != nil || updatedEntry2.Kcal != 234 {
		t.Fatalf("expected servings_count cleared and kcal 234, got %+v", updatedEntry2)
	}

	// Anti-IDOR on diary & water logs: User B cannot log into User A's slot or edit/delete User A's entries/water
	cSlotIDOR, _, _ := doNutriReq(t, env.router, http.MethodPost, "/api/v1/nutrition/diary/entries", tokB, map[string]any{
		"diary_date":   diaryDate,
		"meal_slot_id": slotsA[0].ID,
		"food_id":      commFood.ID,
		"quantity_g":   50,
	}, nil)
	if cSlotIDOR != http.StatusForbidden {
		t.Fatalf("expected 403 logging into User A meal slot, got %d", cSlotIDOR)
	}
	cDiaryIDOR, _, _ := doNutriReq(t, env.router, http.MethodDelete, "/api/v1/nutrition/diary/entries/"+entry1.ID.String(), tokB, nil, nil)
	if cDiaryIDOR != http.StatusForbidden {
		t.Fatalf("expected 403 deleting User A diary entry, got %d", cDiaryIDOR)
	}
	cWaterIDOR, _, _ := doNutriReq(t, env.router, http.MethodPatch, "/api/v1/nutrition/water/logs/"+wl1.ID.String(), tokB, map[string]any{"amount_ml": 300}, nil)
	if cWaterIDOR != http.StatusForbidden {
		t.Fatalf("expected 403 updating User A water log, got %d", cWaterIDOR)
	}

	// Clean deletes by User A
	if c, _, _ := doNutriReq(t, env.router, http.MethodDelete, "/api/v1/nutrition/diary/entries/"+entry1.ID.String(), tokA, nil, nil); c != http.StatusNoContent {
		t.Fatalf("delete diary entry expected 204, got %d", c)
	}
	if c, _, _ := doNutriReq(t, env.router, http.MethodDelete, "/api/v1/nutrition/recipes/"+recipeA.ID.String(), tokA, nil, nil); c != http.StatusNoContent {
		t.Fatalf("delete recipe expected 204, got %d", c)
	}
	if c, _, _ := doNutriReq(t, env.router, http.MethodDelete, "/api/v1/nutrition/foods/"+foodA.ID.String(), tokA, nil, nil); c != http.StatusNoContent {
		t.Fatalf("delete food expected 204, got %d", c)
	}
	if c, _, _ := doNutriReq(t, env.router, http.MethodGet, "/api/v1/nutrition/foods/"+foodA.ID.String(), tokA, nil, nil); c != http.StatusNotFound {
		t.Fatalf("get deleted food expected 404, got %d", c)
	}
	_ = slotsB
}
