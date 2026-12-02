import 'package:iron_mobile/features/nutrition/domain/entities/nutrition_entities.dart';

/// Pure SI recipe aggregator computing totals for the whole recipe, per serving, and per 100g.
final class RecipeNutritionAggregator {
  const RecipeNutritionAggregator._();

  /// Computes [RecipeNutritionBreakdown] for [recipe] using embedded ingredient foods or [foodsById].
  static RecipeNutritionBreakdown aggregate(
    Recipe recipe, {
    Map<String, Food>? foodsById,
  }) {
    return aggregateIngredients(
      ingredients: recipe.ingredients,
      servingsYield: recipe.servingsYield,
      foodsById: foodsById,
    );
  }

  /// Computes [RecipeNutritionBreakdown] from raw [ingredients] and [servingsYield].
  static RecipeNutritionBreakdown aggregateIngredients({
    required List<RecipeIngredient> ingredients,
    required double servingsYield,
    Map<String, Food>? foodsById,
  }) {
    final safeYield = (servingsYield.isNaN ||
            servingsYield.isInfinite ||
            servingsYield <= 0)
        ? 1.0
        : servingsYield;

    var totalWeightG = 0.0;
    var totalKcal = 0.0;
    var totalProteinG = 0.0;
    var totalCarbsG = 0.0;
    var totalFatsG = 0.0;
    final microAcc = MicronutrientAccumulator();

    for (final ing in ingredients) {
      final safeAmount = _sanitizeNonNegative(ing.amountG);
      totalWeightG += safeAmount;

      final food = ing.food ?? foodsById?[ing.foodId];
      if (food == null ||
          food.baseAmountG.isNaN ||
          food.baseAmountG.isInfinite ||
          food.baseAmountG <= 0 ||
          safeAmount <= 0) {
        continue;
      }

      final factor = safeAmount / food.baseAmountG;
      totalKcal += _sanitizeNonNegative(food.kcal) * factor;
      totalProteinG += _sanitizeNonNegative(food.proteinG) * factor;
      totalCarbsG += _sanitizeNonNegative(food.carbsG) * factor;
      totalFatsG += _sanitizeNonNegative(food.fatsG) * factor;
      microAcc.addScaled(food.micronutrients, factor);
    }

    final weightPerServing = totalWeightG > 0 ? totalWeightG / safeYield : 0.0;
    final perServingFactor = 1.0 / safeYield;
    final per100gFactor = totalWeightG > 0 ? 100.0 / totalWeightG : 0.0;

    return RecipeNutritionBreakdown(
      totalWeightG: _round3(totalWeightG),
      servingsYield: _round2(safeYield),
      weightPerServingG: _round3(weightPerServing),
      total: NutritionTotals(
        quantityG: _round3(totalWeightG),
        scaleFactor: 1.0,
        kcal: _round2(totalKcal),
        proteinG: _round3(totalProteinG),
        carbsG: _round3(totalCarbsG),
        fatsG: _round3(totalFatsG),
        micronutrients: microAcc.buildScaled(1.0),
      ),
      perServing: NutritionTotals(
        quantityG: _round3(weightPerServing),
        scaleFactor: perServingFactor,
        kcal: _round2(totalKcal * perServingFactor),
        proteinG: _round3(totalProteinG * perServingFactor),
        carbsG: _round3(totalCarbsG * perServingFactor),
        fatsG: _round3(totalFatsG * perServingFactor),
        micronutrients: microAcc.buildScaled(perServingFactor),
      ),
      per100g: totalWeightG > 0
          ? NutritionTotals(
              quantityG: 100.0,
              scaleFactor: per100gFactor,
              kcal: _round2(totalKcal * per100gFactor),
              proteinG: _round3(totalProteinG * per100gFactor),
              carbsG: _round3(totalCarbsG * per100gFactor),
              fatsG: _round3(totalFatsG * per100gFactor),
              micronutrients: microAcc.buildScaled(per100gFactor),
            )
          : const NutritionTotals.zero(quantityG: 100.0),
    );
  }

  /// Resolves the serving multiplier of a diary entry pointing to a recipe,
  /// matching backend `resolveRecipeEntryFactor`.
  static double resolveRecipeEntryFactor(
    RecipeNutritionBreakdown breakdown, {
    required double quantityG,
    double? servingsCount,
  }) {
    if (servingsCount != null &&
        !servingsCount.isNaN &&
        !servingsCount.isInfinite &&
        servingsCount > 0) {
      return servingsCount;
    }
    final safeQty = _sanitizeNonNegative(quantityG);
    if (breakdown.weightPerServingG > 0) {
      return safeQty / breakdown.weightPerServingG;
    }
    return safeQty;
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

/// Accumulates optional micronutrients across multiple foods/entries while
/// preserving `null` for micronutrients that were never specified.
final class MicronutrientAccumulator {
  double _sugars = 0;
  bool _hasSugars = false;
  double _fiber = 0;
  bool _hasFiber = false;
  double _satFat = 0;
  bool _hasSatFat = false;
  double _monoFat = 0;
  bool _hasMonoFat = false;
  double _polyFat = 0;
  bool _hasPolyFat = false;
  double _transFat = 0;
  bool _hasTransFat = false;
  double _salt = 0;
  bool _hasSalt = false;
  double _sodium = 0;
  bool _hasSodium = false;
  double _chol = 0;
  bool _hasChol = false;

  void addScaled(Micronutrients micros, double factor) {
    if (factor.isNaN || factor.isInfinite || factor <= 0) {
      return;
    }
    if (micros.sugarsG != null && !micros.sugarsG!.isNaN && micros.sugarsG! >= 0) {
      _sugars += micros.sugarsG! * factor;
      _hasSugars = true;
    }
    if (micros.fiberG != null && !micros.fiberG!.isNaN && micros.fiberG! >= 0) {
      _fiber += micros.fiberG! * factor;
      _hasFiber = true;
    }
    if (micros.saturatedFatG != null &&
        !micros.saturatedFatG!.isNaN &&
        micros.saturatedFatG! >= 0) {
      _satFat += micros.saturatedFatG! * factor;
      _hasSatFat = true;
    }
    if (micros.monounsaturatedFatG != null &&
        !micros.monounsaturatedFatG!.isNaN &&
        micros.monounsaturatedFatG! >= 0) {
      _monoFat += micros.monounsaturatedFatG! * factor;
      _hasMonoFat = true;
    }
    if (micros.polyunsaturatedFatG != null &&
        !micros.polyunsaturatedFatG!.isNaN &&
        micros.polyunsaturatedFatG! >= 0) {
      _polyFat += micros.polyunsaturatedFatG! * factor;
      _hasPolyFat = true;
    }
    if (micros.transFatG != null &&
        !micros.transFatG!.isNaN &&
        micros.transFatG! >= 0) {
      _transFat += micros.transFatG! * factor;
      _hasTransFat = true;
    }
    if (micros.saltG != null && !micros.saltG!.isNaN && micros.saltG! >= 0) {
      _salt += micros.saltG! * factor;
      _hasSalt = true;
    }
    if (micros.sodiumMg != null &&
        !micros.sodiumMg!.isNaN &&
        micros.sodiumMg! >= 0) {
      _sodium += micros.sodiumMg! * factor;
      _hasSodium = true;
    }
    if (micros.cholesterolMg != null &&
        !micros.cholesterolMg!.isNaN &&
        micros.cholesterolMg! >= 0) {
      _chol += micros.cholesterolMg! * factor;
      _hasChol = true;
    }
  }

  Micronutrients buildScaled(double factor) {
    if (factor.isNaN || factor.isInfinite || factor < 0) {
      return const Micronutrients.empty();
    }
    double? opt(double value, bool has) {
      if (!has) {
        return null;
      }
      return ((value * factor) * 1000.0).round() / 1000.0;
    }

    return Micronutrients(
      sugarsG: opt(_sugars, _hasSugars),
      fiberG: opt(_fiber, _hasFiber),
      saturatedFatG: opt(_satFat, _hasSatFat),
      monounsaturatedFatG: opt(_monoFat, _hasMonoFat),
      polyunsaturatedFatG: opt(_polyFat, _hasPolyFat),
      transFatG: opt(_transFat, _hasTransFat),
      saltG: opt(_salt, _hasSalt),
      sodiumMg: opt(_sodium, _hasSodium),
      cholesterolMg: opt(_chol, _hasChol),
    );
  }
}
