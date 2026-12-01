import 'dart:math' as math;

import 'package:iron_mobile/features/users/domain/entities/user_entities.dart';

/// Grams and kcal breakdown derived from target calories and macro percentages.
final class MacroGramsBreakdown {
  const MacroGramsBreakdown({
    required this.proteinGrams,
    required this.carbsGrams,
    required this.fatsGrams,
    required this.proteinKcal,
    required this.carbsKcal,
    required this.fatsKcal,
  });

  final int proteinGrams;
  final int carbsGrams;
  final int fatsGrams;
  final int proteinKcal;
  final int carbsKcal;
  final int fatsKcal;
}

/// Pure SI metabolic and anthropometric calculator aligned 1:1 with
/// `backend/internal/modules/users/mifflin.go`.
abstract final class NutritionCalculator {
  /// Computes Basal Metabolic Rate (`kcal/day`) using the Mifflin-St Jeor equation.
  /// Returns `null` when anthropometric bounds are not met (`20..400 kg`, `80..260 cm`, `13..120 yrs`).
  static int? calculateMifflinStJeorBmr({
    required double weightKg,
    required double heightCm,
    required int ageYears,
    required BiologicalSex sex,
  }) {
    if (weightKg.isNaN ||
        weightKg.isInfinite ||
        heightCm.isNaN ||
        heightCm.isInfinite ||
        weightKg < 20 ||
        weightKg > 400 ||
        heightCm < 80 ||
        heightCm > 260 ||
        ageYears < 13 ||
        ageYears > 120) {
      return null;
    }
    final sexOffset = sex == BiologicalSex.male ? 5.0 : -161.0;
    final raw = (10.0 * weightKg) + (6.25 * heightCm) - (5.0 * ageYears) + sexOffset;
    final rounded = raw.round();
    return rounded < 500 ? 500 : rounded;
  }

  /// Maps weekly training frequency (`1..7`) to the backend's TDEE activity multiplier.
  static double activityFactorForDays(int exerciseDaysPerWeek) {
    if (exerciseDaysPerWeek <= 1) {
      return 1.2;
    }
    if (exerciseDaysPerWeek <= 3) {
      return 1.375;
    }
    if (exerciseDaysPerWeek <= 5) {
      return 1.55;
    }
    if (exerciseDaysPerWeek == 6) {
      return 1.725;
    }
    return 1.9;
  }

  /// Computes TDEE maintenance calories from [bmrKcal] and [exerciseDaysPerWeek],
  /// clamped to `[800, 10000]`.
  static int calculateMaintenanceKcal({
    required int bmrKcal,
    required int exerciseDaysPerWeek,
  }) {
    final raw = (bmrKcal * activityFactorForDays(exerciseDaysPerWeek)).round();
    return clampKcal(raw);
  }

  /// Applies a percentage surplus/deficit in `[-25, +25]` to [maintenanceKcal],
  /// clamped to `[800, 10000]`.
  static int calculateTargetKcal({
    required int maintenanceKcal,
    required double goalDeltaPct,
  }) {
    final clampedDelta = goalDeltaPct.clamp(-25.0, 25.0);
    final raw = (maintenanceKcal * (1.0 + clampedDelta / 100.0)).round();
    return clampKcal(raw);
  }

  /// Clamps kcal into the API contract range `[800, 10000]`.
  static int clampKcal(int kcal) => math.max(800, math.min(10000, kcal));

  /// Computes Body Mass Index (`kg/m^2`) rounded to 1 decimal place.
  static double? calculateBmi({
    required double weightKg,
    required double heightCm,
  }) {
    if (weightKg.isNaN ||
        weightKg.isInfinite ||
        heightCm.isNaN ||
        heightCm.isInfinite ||
        weightKg < 20 ||
        heightCm < 80) {
      return null;
    }
    final heightM = heightCm / 100.0;
    final bmi = weightKg / (heightM * heightM);
    return (bmi * 10.0).round() / 10.0;
  }

  /// Computes completed calendar years between [birthDateUtc] and [nowUtc] in UTC.
  static int calculateAgeYears(DateTime birthDateUtc, DateTime nowUtc) {
    final b = birthDateUtc.toUtc();
    final n = nowUtc.toUtc();
    var age = n.year - b.year;
    if (n.month < b.month || (n.month == b.month && n.day < b.day)) {
      age--;
    }
    return age < 0 ? 0 : age;
  }

  /// Computes daily macro grams (`4 kcal/g` P & C, `9 kcal/g` F).
  static MacroGramsBreakdown calculateMacroGrams({
    required int targetKcal,
    required int proteinPct,
    required int carbsPct,
    required int fatsPct,
  }) {
    final proteinKcal = ((targetKcal * proteinPct) / 100.0).round();
    final carbsKcal = ((targetKcal * carbsPct) / 100.0).round();
    final fatsKcal = math.max(0, targetKcal - proteinKcal - carbsKcal);
    return MacroGramsBreakdown(
      proteinGrams: (proteinKcal / 4.0).round(),
      carbsGrams: (carbsKcal / 4.0).round(),
      fatsGrams: (fatsKcal / 9.0).round(),
      proteinKcal: proteinKcal,
      carbsKcal: carbsKcal,
      fatsKcal: fatsKcal,
    );
  }
}
