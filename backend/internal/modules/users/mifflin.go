package users

import (
	"math"
	"time"
)

// CalculateMifflinStJeorBMR computes Basal Metabolic Rate (kcal/day) in SI units using the Mifflin-St Jeor equation.
// Returns (0, false) if any anthropometric parameter is missing or out of physiological range.
func CalculateMifflinStJeorBMR(weightKg, heightCm float64, ageYears int, biologicalSex string) (int, bool) {
	if weightKg < 20 || weightKg > 400 || heightCm < 80 || heightCm > 260 || ageYears < 13 || ageYears > 120 {
		return 0, false
	}
	base := (10.0 * weightKg) + (6.25 * heightCm) - (5.0 * float64(ageYears))
	switch biologicalSex {
	case "male":
		base += 5.0
	case "female":
		base -= 161.0
	default:
		return 0, false
	}
	bmr := int(math.Round(base))
	if bmr < 500 {
		bmr = 500
	}
	return bmr, true
}

// ActivityFactorForDays maps weekly training days (1..7) to a TDEE activity multiplier.
func ActivityFactorForDays(exerciseDaysPerWeek int) float64 {
	switch {
	case exerciseDaysPerWeek <= 1:
		return 1.2
	case exerciseDaysPerWeek <= 3:
		return 1.375
	case exerciseDaysPerWeek <= 5:
		return 1.55
	case exerciseDaysPerWeek == 6:
		return 1.725
	default:
		return 1.9
	}
}

// CalculateMaintenanceKcal computes TDEE maintenance calories from BMR and weekly training days, clamped to [800, 10000].
func CalculateMaintenanceKcal(bmr int, exerciseDaysPerWeek int) int {
	raw := int(math.Round(float64(bmr) * ActivityFactorForDays(exerciseDaysPerWeek)))
	return clampKcal(raw)
}

// CalculateTargetKcal applies a percentage surplus/deficit in [-25, +25] to maintenance calories, clamped to [800, 10000].
func CalculateTargetKcal(maintenanceKcal int, goalDeltaPct float64) int {
	raw := int(math.Round(float64(maintenanceKcal) * (1.0 + goalDeltaPct/100.0)))
	return clampKcal(raw)
}

func clampKcal(v int) int {
	if v < 800 {
		return 800
	}
	if v > 10000 {
		return 10000
	}
	return v
}

// ComputeBMI calculates Body Mass Index from weight (kg) and height (cm), rounded to 1 decimal place.
func ComputeBMI(weightKg, heightCm float64) (float64, bool) {
	if weightKg < 20 || heightCm < 80 {
		return 0, false
	}
	heightM := heightCm / 100.0
	bmi := weightKg / (heightM * heightM)
	return math.Round(bmi*10.0) / 10.0, true
}

// ComputeAgeYears calculates completed calendar years between birthDate and now in UTC.
func ComputeAgeYears(birthDate, now time.Time) int {
	b := birthDate.UTC()
	n := now.UTC()
	age := n.Year() - b.Year()
	if n.Month() < b.Month() || (n.Month() == b.Month() && n.Day() < b.Day()) {
		age--
	}
	if age < 0 {
		return 0
	}
	return age
}
