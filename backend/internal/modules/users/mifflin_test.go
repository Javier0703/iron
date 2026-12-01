package users_test

import (
	"testing"
	"time"

	"github.com/Javier0703/iron/backend/internal/modules/users"
)

func TestCalculateMifflinStJeorBMR(t *testing.T) {
	// Male: 80kg, 180cm, 30y -> 800 + 1125 - 150 + 5 = 1780
	bmrMale, ok := users.CalculateMifflinStJeorBMR(80, 180, 30, "male")
	if !ok || bmrMale != 1780 {
		t.Fatalf("expected male BMR 1780, got %d (ok=%v)", bmrMale, ok)
	}

	// Female: 60kg, 165cm, 28y -> 600 + 1031.25 - 140 - 161 = 1330.25 -> 1330
	bmrFemale, ok := users.CalculateMifflinStJeorBMR(60, 165, 28, "female")
	if !ok || bmrFemale != 1330 {
		t.Fatalf("expected female BMR 1330, got %d (ok=%v)", bmrFemale, ok)
	}

	if _, ok := users.CalculateMifflinStJeorBMR(80, 180, 30, "other"); ok {
		t.Fatal("expected invalid biological sex to return ok=false")
	}
	if _, ok := users.CalculateMifflinStJeorBMR(10, 180, 30, "male"); ok {
		t.Fatal("expected out-of-range weight to return ok=false")
	}
}

func TestMaintenanceTargetKcalAndBMI(t *testing.T) {
	maint := users.CalculateMaintenanceKcal(1780, 4) // 1780 * 1.55 = 2759
	if maint != 2759 {
		t.Fatalf("expected maintenance 2759, got %d", maint)
	}

	cut := users.CalculateTargetKcal(2759, -20) // 2207
	if cut != 2207 {
		t.Fatalf("expected target 2207, got %d", cut)
	}

	if clamped := users.CalculateTargetKcal(850, -25); clamped != 800 {
		t.Fatalf("expected lower clamp 800, got %d", clamped)
	}

	bmi, ok := users.ComputeBMI(80, 180)
	if !ok || bmi != 24.7 {
		t.Fatalf("expected BMI 24.7, got %v (ok=%v)", bmi, ok)
	}

	birth := time.Date(1996, 12, 15, 0, 0, 0, 0, time.UTC)
	nowBefore := time.Date(2026, 12, 1, 0, 0, 0, 0, time.UTC)
	if age := users.ComputeAgeYears(birth, nowBefore); age != 29 {
		t.Fatalf("expected age 29 before birthday, got %d", age)
	}
	nowAfter := time.Date(2026, 12, 20, 0, 0, 0, 0, time.UTC)
	if age := users.ComputeAgeYears(birth, nowAfter); age != 30 {
		t.Fatalf("expected age 30 after birthday, got %d", age)
	}
}
