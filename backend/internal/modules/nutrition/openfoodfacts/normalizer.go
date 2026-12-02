package openfoodfacts

import (
	"bytes"
	"encoding/json"
	"math"
	"regexp"
	"strconv"
	"strings"
	"unicode"

	"github.com/Javier0703/iron/backend/internal/modules/nutrition"
)

var htmlTagRe = regexp.MustCompile(`<[^>]*>`)

// FlexFloat decodes OpenFoodFacts numeric fields that may arrive as JSON numbers, quoted strings, or empty strings.
type FlexFloat struct {
	Value float64
	Valid bool
}

// UnmarshalJSON parses a float64 from JSON numbers or numeric strings while gracefully ignoring null/empty/non-numeric tokens.
func (f *FlexFloat) UnmarshalJSON(data []byte) error {
	trimmed := bytes.TrimSpace(data)
	if len(trimmed) == 0 || bytes.Equal(trimmed, []byte("null")) {
		*f = FlexFloat{}
		return nil
	}
	if trimmed[0] == '"' {
		var s string
		if err := json.Unmarshal(trimmed, &s); err != nil {
			*f = FlexFloat{}
			return nil
		}
		s = strings.TrimSpace(strings.ReplaceAll(s, ",", "."))
		if s == "" {
			*f = FlexFloat{}
			return nil
		}
		v, err := strconv.ParseFloat(s, 64)
		if err != nil || math.IsNaN(v) || math.IsInf(v, 0) {
			*f = FlexFloat{}
			return nil
		}
		*f = FlexFloat{Value: v, Valid: true}
		return nil
	}
	v, err := strconv.ParseFloat(string(trimmed), 64)
	if err != nil || math.IsNaN(v) || math.IsInf(v, 0) {
		*f = FlexFloat{}
		return nil
	}
	*f = FlexFloat{Value: v, Valid: true}
	return nil
}

// RawProductResponse models the top-level OpenFoodFacts /api/v2/product/{barcode}.json payload.
type RawProductResponse struct {
	Code          string      `json:"code"`
	Status        int         `json:"status"`
	StatusVerbose string      `json:"status_verbose"`
	Product       *RawProduct `json:"product"`
}

// RawProduct models the product block returned by OpenFoodFacts v2.
type RawProduct struct {
	Code             string        `json:"code"`
	ProductName      string        `json:"product_name"`
	ProductNameES    string        `json:"product_name_es"`
	ProductNameEN    string        `json:"product_name_en"`
	GenericName      string        `json:"generic_name"`
	GenericNameES    string        `json:"generic_name_es"`
	Brands           string        `json:"brands"`
	Quantity         string        `json:"quantity"`
	ServingSize      string        `json:"serving_size"`
	ServingQuantity  FlexFloat     `json:"serving_quantity"`
	NutritionDataPer string        `json:"nutrition_data_per"`
	Nutriments       RawNutriments `json:"nutriments"`
}

// RawNutriments models per-100g/100ml nutritional values returned by OpenFoodFacts v2.
type RawNutriments struct {
	EnergyKcal100g         FlexFloat `json:"energy-kcal_100g"`
	EnergyKJ100g           FlexFloat `json:"energy-kj_100g"`
	Energy100g             FlexFloat `json:"energy_100g"`
	EnergyUnit             string    `json:"energy_unit"`
	Proteins100g           FlexFloat `json:"proteins_100g"`
	Carbohydrates100g      FlexFloat `json:"carbohydrates_100g"`
	Fat100g                FlexFloat `json:"fat_100g"`
	Sugars100g             FlexFloat `json:"sugars_100g"`
	Fiber100g              FlexFloat `json:"fiber_100g"`
	SaturatedFat100g       FlexFloat `json:"saturated-fat_100g"`
	MonounsaturatedFat100g FlexFloat `json:"monounsaturated-fat_100g"`
	PolyunsaturatedFat100g FlexFloat `json:"polyunsaturated-fat_100g"`
	TransFat100g           FlexFloat `json:"trans-fat_100g"`
	Salt100g               FlexFloat `json:"salt_100g"`
	Sodium100g             FlexFloat `json:"sodium_100g"`
	Cholesterol100g        FlexFloat `json:"cholesterol_100g"`
}

// NormalizeProduct converts a raw OpenFoodFacts response into IRON's SI per-100g/100ml model.
// Returns (zero, false) when the product lacks a valid name or valid non-negative energy/macros.
func NormalizeProduct(barcode string, resp RawProductResponse) (nutrition.ExternalFood, bool) {
	if resp.Product == nil {
		return nutrition.ExternalFood{}, false
	}
	p := resp.Product

	name := firstCleanText(140, p.ProductNameES, p.ProductName, p.ProductNameEN, p.GenericNameES, p.GenericName)
	if name == "" {
		return nutrition.ExternalFood{}, false
	}

	brandStr := sanitizeText(firstBrand(p.Brands), 100)
	var brand *string
	if brandStr != "" {
		brand = &brandStr
	}

	resolvedBarcode := strings.TrimSpace(barcode)
	if resolvedBarcode == "" {
		resolvedBarcode = strings.TrimSpace(p.Code)
	}
	if resolvedBarcode == "" {
		resolvedBarcode = strings.TrimSpace(resp.Code)
	}
	if resolvedBarcode == "" {
		return nutrition.ExternalFood{}, false
	}

	servingLabel := "g"
	if strings.Contains(strings.ToLower(p.NutritionDataPer), "ml") {
		servingLabel = "ml"
	} else if strings.TrimSpace(p.NutritionDataPer) == "" && isLiquidQuantity(p.Quantity) && !strings.Contains(strings.ToLower(p.ServingSize), "g") {
		servingLabel = "ml"
	}

	defaultServing := 100.0
	if p.ServingQuantity.Valid && p.ServingQuantity.Value > 0 && p.ServingQuantity.Value <= 2000 {
		defaultServing = roundTo(p.ServingQuantity.Value, 3)
	}

	n := p.Nutriments
	if !validateOptionalRange(n.Proteins100g, 0, 100) ||
		!validateOptionalRange(n.Carbohydrates100g, 0, 100) ||
		!validateOptionalRange(n.Fat100g, 0, 100) {
		return nutrition.ExternalFood{}, false
	}

	kcalVal, hasKcal, kcalValid := resolveEnergyKcal(n)
	if !kcalValid {
		return nutrition.ExternalFood{}, false
	}

	hasAnyMacro := n.Proteins100g.Valid || n.Carbohydrates100g.Valid || n.Fat100g.Valid
	if !hasKcal && !hasAnyMacro {
		return nutrition.ExternalFood{}, false
	}

	protein := 0.0
	if n.Proteins100g.Valid {
		protein = roundTo(n.Proteins100g.Value, 3)
	}
	carbs := 0.0
	if n.Carbohydrates100g.Valid {
		carbs = roundTo(n.Carbohydrates100g.Value, 3)
	}
	fats := 0.0
	if n.Fat100g.Valid {
		fats = roundTo(n.Fat100g.Value, 3)
	}

	if !hasKcal {
		kcalVal = protein*4 + carbs*4 + fats*9
	}
	kcalVal = roundTo(kcalVal, 2)
	if kcalVal < 0 || kcalVal > 1000 {
		return nutrition.ExternalFood{}, false
	}

	micro := &nutrition.Micronutrients{
		SugarsG:             optionalScaledBound(n.Sugars100g, 1, 100),
		FiberG:              optionalScaledBound(n.Fiber100g, 1, 100),
		SaturatedFatG:       optionalScaledBound(n.SaturatedFat100g, 1, 100),
		MonounsaturatedFatG: optionalScaledBound(n.MonounsaturatedFat100g, 1, 100),
		PolyunsaturatedFatG: optionalScaledBound(n.PolyunsaturatedFat100g, 1, 100),
		TransFatG:           optionalScaledBound(n.TransFat100g, 1, 100),
		SaltG:               optionalScaledBound(n.Salt100g, 1, 100),
		SodiumMg:            optionalScaledBound(n.Sodium100g, 1000, 40000),
		CholesterolMg:       optionalScaledBound(n.Cholesterol100g, 1000, 5000),
	}

	return nutrition.ExternalFood{
		Name:            name,
		Brand:           brand,
		Barcode:         resolvedBarcode,
		Source:          "openfoodfacts",
		BaseAmountG:     100,
		DefaultServingG: defaultServing,
		ServingLabel:    servingLabel,
		Kcal:            kcalVal,
		ProteinG:        protein,
		CarbsG:          carbs,
		FatsG:           fats,
		Micronutrients:  micro,
	}, true
}

func resolveEnergyKcal(n RawNutriments) (kcal float64, present bool, valid bool) {
	if n.EnergyKcal100g.Valid {
		if n.EnergyKcal100g.Value < 0 || n.EnergyKcal100g.Value > 1000 {
			return 0, true, false
		}
		return n.EnergyKcal100g.Value, true, true
	}
	if n.EnergyKJ100g.Valid {
		if n.EnergyKJ100g.Value < 0 || n.EnergyKJ100g.Value > 4200 {
			return 0, true, false
		}
		return n.EnergyKJ100g.Value / 4.184, true, true
	}
	if n.Energy100g.Valid {
		if n.Energy100g.Value < 0 {
			return 0, true, false
		}
		if strings.EqualFold(strings.TrimSpace(n.EnergyUnit), "kcal") {
			if n.Energy100g.Value > 1000 {
				return 0, true, false
			}
			return n.Energy100g.Value, true, true
		}
		if n.Energy100g.Value > 4200 {
			return 0, true, false
		}
		return n.Energy100g.Value / 4.184, true, true
	}
	return 0, false, true
}

func validateOptionalRange(f FlexFloat, minVal, maxVal float64) bool {
	if !f.Valid {
		return true
	}
	if math.IsNaN(f.Value) || math.IsInf(f.Value, 0) {
		return false
	}
	return f.Value >= minVal && f.Value <= maxVal
}

func optionalScaledBound(f FlexFloat, multiplier, maxOut float64) *float64 {
	if !f.Valid || math.IsNaN(f.Value) || math.IsInf(f.Value, 0) {
		return nil
	}
	scaled := f.Value * multiplier
	if scaled < 0 || scaled > maxOut {
		return nil
	}
	v := roundTo(scaled, 3)
	return &v
}

func firstCleanText(maxRunes int, candidates ...string) string {
	for _, c := range candidates {
		cleaned := sanitizeText(c, maxRunes)
		if cleaned != "" {
			return cleaned
		}
	}
	return ""
}

func firstBrand(raw string) string {
	for _, part := range strings.Split(raw, ",") {
		trimmed := strings.TrimSpace(part)
		if trimmed != "" {
			return trimmed
		}
	}
	return ""
}

func sanitizeText(raw string, maxRunes int) string {
	noHTML := htmlTagRe.ReplaceAllString(raw, " ")
	var b strings.Builder
	b.Grow(len(noHTML))
	lastSpace := true
	for _, r := range noHTML {
		if unicode.IsControl(r) {
			if !lastSpace {
				b.WriteByte(' ')
				lastSpace = true
			}
			continue
		}
		if unicode.IsSpace(r) {
			if !lastSpace {
				b.WriteByte(' ')
				lastSpace = true
			}
			continue
		}
		b.WriteRune(r)
		lastSpace = false
	}
	cleaned := strings.TrimSpace(b.String())
	runes := []rune(cleaned)
	if len(runes) <= maxRunes {
		return cleaned
	}
	return strings.TrimSpace(string(runes[:maxRunes]))
}

func isLiquidQuantity(qty string) bool {
	lower := strings.ToLower(strings.TrimSpace(qty))
	return strings.HasSuffix(lower, "ml") || strings.HasSuffix(lower, " l") || strings.HasSuffix(lower, "cl")
}

func roundTo(v float64, decimals int) float64 {
	pow := math.Pow10(decimals)
	return math.Round(v*pow) / pow
}
