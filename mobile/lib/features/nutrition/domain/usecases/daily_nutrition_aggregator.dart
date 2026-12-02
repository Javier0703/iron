import 'package:iron_mobile/features/nutrition/domain/entities/nutrition_entities.dart';
import 'package:iron_mobile/features/nutrition/domain/usecases/energy_auto_calculator.dart';
import 'package:iron_mobile/features/nutrition/domain/usecases/recipe_nutrition_aggregator.dart';
import 'package:iron_mobile/features/users/domain/entities/user_entities.dart';

/// Aggregates daily diary entries by meal slot, hydration logs, and [NutritionGoalsEntity] targets.
final class DailyNutritionAggregator {
  const DailyNutritionAggregator._();

  static const int defaultTargetKcal = 2200;
  static const int defaultProteinPct = 30;
  static const int defaultCarbsPct = 40;
  static const int defaultFatsPct = 30;
  static const int defaultWaterGoalMl = 2500;

  static DailyNutritionSummary aggregate({
    required String diaryDateIso,
    required List<UserMealSlotEntity> mealSlots,
    required List<DiaryEntry> entries,
    required List<WaterLog> waterLogs,
    NutritionGoalsEntity? goals,
    Map<String, Food>? foodsById,
    Map<String, RecipeNutritionBreakdown>? recipesById,
  }) {
    final sortedSlots = List<UserMealSlotEntity>.from(mealSlots)
      ..sort(
        (UserMealSlotEntity a, UserMealSlotEntity b) =>
            a.slotIndex.compareTo(b.slotIndex),
      );

    final knownSlotIds = sortedSlots.map((UserMealSlotEntity s) => s.id).toSet();
    final entriesBySlot = <String, List<DiaryEntry>>{
      for (final slot in sortedSlots) slot.id: <DiaryEntry>[],
    };
    final orphanEntries = <DiaryEntry>[];

    var totalKcal = 0.0;
    var totalProteinG = 0.0;
    var totalCarbsG = 0.0;
    var totalFatsG = 0.0;
    final dayMicroAcc = MicronutrientAccumulator();

    for (final entry in entries) {
      totalKcal += _sanitizeNonNegative(entry.kcal);
      totalProteinG += _sanitizeNonNegative(entry.proteinG);
      totalCarbsG += _sanitizeNonNegative(entry.carbsG);
      totalFatsG += _sanitizeNonNegative(entry.fatsG);

      if (knownSlotIds.contains(entry.mealSlotId)) {
        entriesBySlot[entry.mealSlotId]!.add(entry);
      } else {
        orphanEntries.add(entry);
      }
    }

    final slotSummaries = <MealSlotNutritionSummary>[];
    for (final slot in sortedSlots) {
      final slotEntries = entriesBySlot[slot.id] ?? const <DiaryEntry>[];
      slotSummaries.add(
        _buildSlotSummary(
          mealSlotId: slot.id,
          mealSlotName: slot.name,
          slotIndex: slot.slotIndex,
          entries: slotEntries,
          dayMicroAcc: dayMicroAcc,
          foodsById: foodsById,
          recipesById: recipesById,
        ),
      );
    }

    if (orphanEntries.isNotEmpty) {
      slotSummaries.add(
        _buildSlotSummary(
          mealSlotId: '__unassigned__',
          mealSlotName: 'Otras comidas',
          slotIndex: 999,
          entries: orphanEntries,
          dayMicroAcc: dayMicroAcc,
          foodsById: foodsById,
          recipesById: recipesById,
        ),
      );
    }

    var rawWaterMl = 0;
    for (final log in waterLogs) {
      rawWaterMl += log.amountMl;
    }
    final totalWaterMl = rawWaterMl < 0 ? 0 : rawWaterMl;

    final targetKcal = goals != null && goals.targetKcal > 0
        ? goals.targetKcal
        : defaultTargetKcal;
    final proteinPct = goals != null ? goals.proteinPct : defaultProteinPct;
    final carbsPct = goals != null ? goals.carbsPct : defaultCarbsPct;
    final fatsPct = goals != null ? goals.fatsPct : defaultFatsPct;
    final targetWaterMl = goals != null && goals.waterGoalMl > 0
        ? goals.waterGoalMl
        : defaultWaterGoalMl;

    final targetProteinG = _round1(
      (targetKcal * proteinPct / 100.0) /
          EnergyAutoCalculator.kcalPerGramProtein,
    );
    final targetCarbsG = _round1(
      (targetKcal * carbsPct / 100.0) / EnergyAutoCalculator.kcalPerGramCarbs,
    );
    final targetFatsG = _round1(
      (targetKcal * fatsPct / 100.0) / EnergyAutoCalculator.kcalPerGramFats,
    );

    final roundedKcal = _round2(totalKcal);
    final roundedProtein = _round3(totalProteinG);
    final roundedCarbs = _round3(totalCarbsG);
    final roundedFats = _round3(totalFatsG);

    final kcalUnclamped = targetKcal > 0 ? roundedKcal / targetKcal : 0.0;
    final remainingWater = targetWaterMl - totalWaterMl;

    return DailyNutritionSummary(
      diaryDateIso: diaryDateIso,
      mealSlots: slotSummaries,
      allEntries: List<DiaryEntry>.unmodifiable(entries),
      totalKcal: roundedKcal,
      totalProteinG: roundedProtein,
      totalCarbsG: roundedCarbs,
      totalFatsG: roundedFats,
      totalMicronutrients: dayMicroAcc.buildScaled(1.0),
      totalWaterMl: totalWaterMl,
      targetKcal: targetKcal,
      targetProteinG: targetProteinG,
      targetCarbsG: targetCarbsG,
      targetFatsG: targetFatsG,
      targetWaterMl: targetWaterMl,
      remainingKcal: _round2(targetKcal - roundedKcal),
      remainingWaterMl: remainingWater < 0 ? 0 : remainingWater,
      kcalProgress: kcalUnclamped.clamp(0.0, 1.0),
      kcalProgressUnclamped: kcalUnclamped,
      proteinProgress:
          targetProteinG > 0 ? (roundedProtein / targetProteinG).clamp(0.0, 1.0) : 0.0,
      carbsProgress:
          targetCarbsG > 0 ? (roundedCarbs / targetCarbsG).clamp(0.0, 1.0) : 0.0,
      fatsProgress:
          targetFatsG > 0 ? (roundedFats / targetFatsG).clamp(0.0, 1.0) : 0.0,
      waterProgress:
          targetWaterMl > 0 ? (totalWaterMl / targetWaterMl).clamp(0.0, 1.0) : 0.0,
    );
  }

  static MealSlotNutritionSummary _buildSlotSummary({
    required String mealSlotId,
    required String mealSlotName,
    required int slotIndex,
    required List<DiaryEntry> entries,
    required MicronutrientAccumulator dayMicroAcc,
    Map<String, Food>? foodsById,
    Map<String, RecipeNutritionBreakdown>? recipesById,
  }) {
    var slotKcal = 0.0;
    var slotProtein = 0.0;
    var slotCarbs = 0.0;
    var slotFats = 0.0;
    final slotMicroAcc = MicronutrientAccumulator();

    for (final entry in entries) {
      slotKcal += _sanitizeNonNegative(entry.kcal);
      slotProtein += _sanitizeNonNegative(entry.proteinG);
      slotCarbs += _sanitizeNonNegative(entry.carbsG);
      slotFats += _sanitizeNonNegative(entry.fatsG);

      if (entry.micronutrients.hasAny) {
        slotMicroAcc.addScaled(entry.micronutrients, 1.0);
        dayMicroAcc.addScaled(entry.micronutrients, 1.0);
      } else if (entry.foodId != null && foodsById != null) {
        final food = foodsById[entry.foodId];
        if (food != null && food.baseAmountG > 0) {
          final factor = _sanitizeNonNegative(entry.quantityG) / food.baseAmountG;
          slotMicroAcc.addScaled(food.micronutrients, factor);
          dayMicroAcc.addScaled(food.micronutrients, factor);
        }
      } else if (entry.recipeId != null && recipesById != null) {
        final recipeBreakdown = recipesById[entry.recipeId];
        if (recipeBreakdown != null) {
          final factor = RecipeNutritionAggregator.resolveRecipeEntryFactor(
            recipeBreakdown,
            quantityG: entry.quantityG,
            servingsCount: entry.servingsCount,
          );
          slotMicroAcc.addScaled(
            recipeBreakdown.perServing.micronutrients,
            factor,
          );
          dayMicroAcc.addScaled(
            recipeBreakdown.perServing.micronutrients,
            factor,
          );
        }
      }
    }

    return MealSlotNutritionSummary(
      mealSlotId: mealSlotId,
      mealSlotName: mealSlotName,
      slotIndex: slotIndex,
      entries: List<DiaryEntry>.unmodifiable(entries),
      totalKcal: _round2(slotKcal),
      totalProteinG: _round3(slotProtein),
      totalCarbsG: _round3(slotCarbs),
      totalFatsG: _round3(slotFats),
      totalMicronutrients: slotMicroAcc.buildScaled(1.0),
    );
  }

  static double _sanitizeNonNegative(double v) {
    if (v.isNaN || v.isInfinite || v < 0) {
      return 0.0;
    }
    return v;
  }

  static double _round1(double v) => (v * 10.0).round() / 10.0;
  static double _round2(double v) => (v * 100.0).round() / 100.0;
  static double _round3(double v) => (v * 1000.0).round() / 1000.0;
}
