import 'package:iron_mobile/features/nutrition/domain/entities/nutrition_entities.dart';

/// Pure SI nutritional scaling engine supporting gram/ml quantities, servings, and `×factor`.
final class FoodScalingEngine {
  const FoodScalingEngine._();

  /// Scales [food] kcal, 3 macros, and 9 optional micronutrients for [amountG] (`g` or `ml`).
  /// Guards against division by zero (`baseAmountG <= 0`) and negative/non-finite inputs.
  static NutritionTotals scaleByAmount(Food food, double amountG) {
    final safeAmount = _sanitizeNonNegative(amountG);
    if (food.baseAmountG.isNaN ||
        food.baseAmountG.isInfinite ||
        food.baseAmountG <= 0) {
      return NutritionTotals.zero(quantityG: safeAmount);
    }

    final factor = safeAmount / food.baseAmountG;
    return NutritionTotals(
      quantityG: _round3(safeAmount),
      scaleFactor: factor,
      kcal: _round2(_sanitizeNonNegative(food.kcal) * factor),
      proteinG: _round3(_sanitizeNonNegative(food.proteinG) * factor),
      carbsG: _round3(_sanitizeNonNegative(food.carbsG) * factor),
      fatsG: _round3(_sanitizeNonNegative(food.fatsG) * factor),
      micronutrients: scaleMicronutrients(food.micronutrients, factor),
    );
  }

  /// Scales [food] by a direct multiplier [factor] (`×0.5`, `×1.5`, `×2`, etc.)
  /// relative to `food.baseAmountG`.
  static NutritionTotals scaleByFactor(Food food, double factor) {
    final safeFactor = _sanitizeNonNegative(factor);
    final safeBase =
        (food.baseAmountG.isNaN || food.baseAmountG.isInfinite || food.baseAmountG <= 0)
            ? 0.0
            : food.baseAmountG;
    if (safeBase <= 0) {
      return const NutritionTotals.zero();
    }

    final quantityG = safeBase * safeFactor;
    return NutritionTotals(
      quantityG: _round3(quantityG),
      scaleFactor: safeFactor,
      kcal: _round2(_sanitizeNonNegative(food.kcal) * safeFactor),
      proteinG: _round3(_sanitizeNonNegative(food.proteinG) * safeFactor),
      carbsG: _round3(_sanitizeNonNegative(food.carbsG) * safeFactor),
      fatsG: _round3(_sanitizeNonNegative(food.fatsG) * safeFactor),
      micronutrients: scaleMicronutrients(food.micronutrients, safeFactor),
    );
  }

  /// Scales [food] by [servings] using `food.defaultServingG` (falling back to `baseAmountG`).
  static NutritionTotals scaleByServings(Food food, double servings) {
    final safeServings = _sanitizeNonNegative(servings);
    final servingWeight = (food.defaultServingG.isNaN ||
            food.defaultServingG.isInfinite ||
            food.defaultServingG <= 0)
        ? food.baseAmountG
        : food.defaultServingG;
    if (servingWeight.isNaN || servingWeight.isInfinite || servingWeight <= 0) {
      return const NutritionTotals.zero();
    }
    return scaleByAmount(food, safeServings * servingWeight);
  }

  /// Scales all present micronutrients by [factor] while strictly preserving `null`s.
  static Micronutrients scaleMicronutrients(
    Micronutrients source,
    double factor,
  ) {
    final safeFactor = _sanitizeNonNegative(factor);
    double? scaleOpt(double? v) {
      if (v == null) {
        return null;
      }
      return _round3(_sanitizeNonNegative(v) * safeFactor);
    }

    return Micronutrients(
      sugarsG: scaleOpt(source.sugarsG),
      fiberG: scaleOpt(source.fiberG),
      saturatedFatG: scaleOpt(source.saturatedFatG),
      monounsaturatedFatG: scaleOpt(source.monounsaturatedFatG),
      polyunsaturatedFatG: scaleOpt(source.polyunsaturatedFatG),
      transFatG: scaleOpt(source.transFatG),
      saltG: scaleOpt(source.saltG),
      sodiumMg: scaleOpt(source.sodiumMg),
      cholesterolMg: scaleOpt(source.cholesterolMg),
    );
  }

  static double _sanitizeNonNegative(double v) {
    if (v.isNaN || v.isInfinite || v < 0) {
      return 0.0;
    }
    return v;
  }

  static double _round2(double v) => (v * 100.0).round() / 100.0;
  static double _round3(double v) => (v * 1000.0).round() / 1000.0;
}
