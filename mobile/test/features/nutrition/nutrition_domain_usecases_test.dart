import 'package:flutter_test/flutter_test.dart';
import 'package:iron_mobile/features/nutrition/domain/entities/nutrition_entities.dart';
import 'package:iron_mobile/features/nutrition/domain/usecases/daily_nutrition_aggregator.dart';
import 'package:iron_mobile/features/nutrition/domain/usecases/energy_auto_calculator.dart';
import 'package:iron_mobile/features/nutrition/domain/usecases/food_scaling_engine.dart';
import 'package:iron_mobile/features/nutrition/domain/usecases/recipe_nutrition_aggregator.dart';
import 'package:iron_mobile/features/users/domain/entities/user_entities.dart';

void main() {
  const nowMs = 1764600000000;

  Food makeFood({
    String id = 'food-1',
    String name = 'Avena',
    double baseAmountG = 100,
    double defaultServingG = 60,
    double kcal = 375,
    double proteinG = 15,
    double carbsG = 60,
    double fatsG = 8,
    Micronutrients micronutrients = const Micronutrients(
      sugarsG: 1.2,
      fiberG: 10.0,
      saturatedFatG: 1.4,
      sodiumMg: 5.0,
    ),
  }) {
    return Food(
      id: id,
      name: name,
      source: FoodSource.system,
      baseAmountG: baseAmountG,
      defaultServingG: defaultServingG,
      servingLabel: ServingLabel.g,
      kcal: kcal,
      proteinG: proteinG,
      carbsG: carbsG,
      fatsG: fatsG,
      micronutrients: micronutrients,
      version: 1,
      createdAtMs: nowMs,
      updatedAtMs: nowMs,
    );
  }

  group('EnergyAutoCalculator', () {
    test('computes 4*P + 4*C + 9*G and supports manual override including 0 kcal', () {
      expect(
        EnergyAutoCalculator.calculateAutoKcal(
          proteinG: 25.0,
          carbsG: 40.0,
          fatsG: 10.0,
        ),
        350.0,
      );

      final autoRes = EnergyAutoCalculator.resolve(
        proteinG: 15.0,
        carbsG: 50.0,
        fatsG: 7.5,
      );
      expect(autoRes.isManualOverride, isFalse);
      expect(autoRes.autoKcal, 327.5);
      expect(autoRes.kcal, 327.5);

      final overrideRes = EnergyAutoCalculator.resolve(
        proteinG: 15.0,
        carbsG: 50.0,
        fatsG: 7.5,
        manualKcalOverride: 0.0,
      );
      expect(overrideRes.isManualOverride, isTrue);
      expect(overrideRes.kcal, 0.0);
      expect(overrideRes.autoKcal, 327.5);

      expect(
        EnergyAutoCalculator.hasManualDivergence(
          kcal: 360.0,
          proteinG: 15.0,
          carbsG: 50.0,
          fatsG: 7.5,
        ),
        isTrue,
      );
    });

    test('clamps negative, NaN, and infinite inputs safely to zero', () {
      expect(
        EnergyAutoCalculator.calculateAutoKcal(
          proteinG: -10,
          carbsG: double.nan,
          fatsG: double.infinity,
        ),
        0.0,
      );
    });
  });

  group('FoodScalingEngine', () {
    test('scales kcal, macros, and 9 optional micronutrients by grams and ×factor', () {
      final oats = makeFood();

      final by60g = FoodScalingEngine.scaleByAmount(oats, 60);
      expect(by60g.quantityG, 60.0);
      expect(by60g.scaleFactor, closeTo(0.6, 1e-6));
      expect(by60g.kcal, 225.0);
      expect(by60g.proteinG, 9.0);
      expect(by60g.carbsG, 36.0);
      expect(by60g.fatsG, 4.8);
      expect(by60g.micronutrients.sugarsG, 0.72);
      expect(by60g.micronutrients.fiberG, 6.0);
      expect(by60g.micronutrients.saturatedFatG, 0.84);
      expect(by60g.micronutrients.sodiumMg, 3.0);
      // Unspecified micronutrients remain strictly null
      expect(by60g.micronutrients.transFatG, isNull);
      expect(by60g.micronutrients.cholesterolMg, isNull);

      final byFactor = FoodScalingEngine.scaleByFactor(oats, 1.5);
      expect(byFactor.quantityG, 150.0);
      expect(byFactor.kcal, 562.5);
      expect(byFactor.proteinG, 22.5);
      expect(byFactor.micronutrients.fiberG, 15.0);

      final byServings = FoodScalingEngine.scaleByServings(oats, 2);
      expect(byServings.quantityG, 120.0);
      expect(byServings.kcal, 450.0);
    });

    test('guards against 0g, negative quantities, and baseAmountG == 0', () {
      final oats = makeFood();
      final zeroQty = FoodScalingEngine.scaleByAmount(oats, 0);
      expect(zeroQty.kcal, 0.0);
      expect(zeroQty.proteinG, 0.0);
      expect(zeroQty.micronutrients.fiberG, 0.0);
      expect(zeroQty.micronutrients.cholesterolMg, isNull);

      final negQty = FoodScalingEngine.scaleByAmount(oats, -50);
      expect(negQty.quantityG, 0.0);
      expect(negQty.kcal, 0.0);

      final brokenFood = makeFood(baseAmountG: 0);
      final divSafe = FoodScalingEngine.scaleByAmount(brokenFood, 100);
      expect(divSafe.kcal, 0.0);
      expect(divSafe.scaleFactor, 0.0);
    });
  });

  group('RecipeNutritionAggregator', () {
    test('computes whole recipe, per-serving, and per-100g SI breakdowns preserving null micros', () {
      final oats = makeFood(
        id: 'oats',
        name: 'Avena',
        kcal: 380,
        proteinG: 14,
        carbsG: 60,
        fatsG: 7,
        micronutrients: const Micronutrients(fiberG: 10, sugarsG: 1),
      );
      final milk = makeFood(
        id: 'milk',
        name: 'Leche',
        kcal: 60,
        proteinG: 3.5,
        carbsG: 4.8,
        fatsG: 3.0,
        micronutrients: const Micronutrients(sugarsG: 4.8, cholesterolMg: 12),
      );

      final recipe = Recipe(
        id: 'rec-1',
        userId: 'user-1',
        name: 'Porridge',
        servingsYield: 2,
        ingredients: <RecipeIngredient>[
          RecipeIngredient(
            id: 'i1',
            recipeId: 'rec-1',
            foodId: 'oats',
            foodName: 'Avena',
            amountG: 100,
            position: 0,
            food: oats,
            version: 1,
            createdAtMs: nowMs,
            updatedAtMs: nowMs,
          ),
          RecipeIngredient(
            id: 'i2',
            recipeId: 'rec-1',
            foodId: 'milk',
            foodName: 'Leche',
            amountG: 300,
            position: 1,
            food: milk,
            version: 1,
            createdAtMs: nowMs,
            updatedAtMs: nowMs,
          ),
        ],
        version: 1,
        createdAtMs: nowMs,
        updatedAtMs: nowMs,
      );

      final breakdown = RecipeNutritionAggregator.aggregate(recipe);
      expect(breakdown.totalWeightG, 400.0);
      expect(breakdown.weightPerServingG, 200.0);

      // Total: oats(380) + 3*milk(180) = 560 kcal
      expect(breakdown.total.kcal, 560.0);
      expect(breakdown.total.proteinG, 24.5);
      expect(breakdown.total.carbsG, 74.4);
      expect(breakdown.total.fatsG, 16.0);
      expect(breakdown.total.micronutrients.fiberG, 10.0);
      expect(breakdown.total.micronutrients.sugarsG, 15.4);
      expect(breakdown.total.micronutrients.cholesterolMg, 36.0);
      expect(breakdown.total.micronutrients.sodiumMg, isNull);

      // Per serving (/2)
      expect(breakdown.perServing.kcal, 280.0);
      expect(breakdown.perServing.proteinG, 12.25);
      expect(breakdown.perServing.micronutrients.fiberG, 5.0);

      // Per 100g (/4)
      expect(breakdown.per100g.quantityG, 100.0);
      expect(breakdown.per100g.kcal, 140.0);
      expect(breakdown.per100g.proteinG, 6.125);
    });

    test('handles empty recipes and zero servingsYield safely without NaN or division by zero', () {
      const emptyRecipe = Recipe(
        id: 'rec-empty',
        userId: 'user-1',
        name: 'Vacía',
        servingsYield: 0,
        ingredients: <RecipeIngredient>[],
        version: 1,
        createdAtMs: nowMs,
        updatedAtMs: nowMs,
      );

      final breakdown = RecipeNutritionAggregator.aggregate(emptyRecipe);
      expect(breakdown.totalWeightG, 0.0);
      expect(breakdown.total.kcal, 0.0);
      expect(breakdown.perServing.kcal, 0.0);
      expect(breakdown.per100g.kcal, 0.0);
      expect(breakdown.total.micronutrients.isEmpty, isTrue);
    });
  });

  group('DailyNutritionAggregator', () {
    test('aggregates by meal_slot_id, hydrates micros, clamps water, and compares against goals', () {
      final slots = <UserMealSlotEntity>[
        const UserMealSlotEntity(
          id: 'slot-1',
          userId: 'u1',
          slotIndex: 0,
          name: 'Desayuno',
          version: 1,
          createdAtMs: nowMs,
          updatedAtMs: nowMs,
        ),
        const UserMealSlotEntity(
          id: 'slot-2',
          userId: 'u1',
          slotIndex: 1,
          name: 'Comida',
          version: 1,
          createdAtMs: nowMs,
          updatedAtMs: nowMs,
        ),
      ];

      final entries = <DiaryEntry>[
        const DiaryEntry(
          id: 'e1',
          userId: 'u1',
          diaryDateIso: '2026-12-02',
          mealSlotId: 'slot-1',
          foodId: 'f1',
          itemNameSnapshot: 'Avena',
          quantityG: 60,
          kcal: 225,
          proteinG: 9,
          carbsG: 36,
          fatsG: 4.8,
          micronutrients: Micronutrients(fiberG: 6.0),
          version: 1,
          createdAtMs: nowMs,
          updatedAtMs: nowMs,
        ),
        const DiaryEntry(
          id: 'e2',
          userId: 'u1',
          diaryDateIso: '2026-12-02',
          mealSlotId: 'slot-deleted',
          foodId: 'f2',
          itemNameSnapshot: 'Snack',
          quantityG: 30,
          kcal: 150,
          proteinG: 5,
          carbsG: 15,
          fatsG: 7,
          version: 1,
          createdAtMs: nowMs,
          updatedAtMs: nowMs,
        ),
      ];

      final waterLogs = <WaterLog>[
        const WaterLog(
          id: 'w1',
          userId: 'u1',
          diaryDateIso: '2026-12-02',
          amountMl: 500,
          stepUsedMl: 250,
          version: 1,
          createdAtMs: nowMs,
          updatedAtMs: nowMs,
        ),
        const WaterLog(
          id: 'w2',
          userId: 'u1',
          diaryDateIso: '2026-12-02',
          amountMl: -250,
          stepUsedMl: 250,
          version: 1,
          createdAtMs: nowMs,
          updatedAtMs: nowMs,
        ),
      ];

      const goals = NutritionGoalsEntity(
        id: 'g1',
        userId: 'u1',
        targetKcal: 2000,
        maintenanceKcal: 2200,
        dietType: DietType.balanced,
        proteinPct: 30,
        carbsPct: 40,
        fatsPct: 30,
        exerciseDaysPerWeek: 4,
        goalDeltaPct: -10,
        waterGoalMl: 2500,
        version: 1,
        createdAtMs: nowMs,
        updatedAtMs: nowMs,
      );

      final summary = DailyNutritionAggregator.aggregate(
        diaryDateIso: '2026-12-02',
        mealSlots: slots,
        entries: entries,
        waterLogs: waterLogs,
        goals: goals,
      );

      expect(summary.totalKcal, 375.0);
      expect(summary.totalProteinG, 14.0);
      expect(summary.totalCarbsG, 51.0);
      expect(summary.totalFatsG, 11.8);
      expect(summary.totalMicronutrients.fiberG, 6.0);
      expect(summary.totalWaterMl, 250);
      expect(summary.remainingKcal, 1625.0);
      expect(summary.remainingWaterMl, 2250);
      expect(summary.targetProteinG, 150.0);
      expect(summary.targetCarbsG, 200.0);
      expect(summary.targetFatsG, 66.7);
      expect(summary.mealSlots, hasLength(3));
      expect(summary.mealSlots[0].totalKcal, 225.0);
      expect(summary.mealSlots[1].entries, isEmpty);
      expect(summary.mealSlots[2].mealSlotId, '__unassigned__');
      expect(summary.isOverKcalGoal, isFalse);
    });
  });
}
