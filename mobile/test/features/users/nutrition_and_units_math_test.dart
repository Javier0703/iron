import 'package:flutter_test/flutter_test.dart';
import 'package:iron_mobile/features/users/domain/entities/user_entities.dart';
import 'package:iron_mobile/features/users/domain/usecases/macro_distribution_engine.dart';
import 'package:iron_mobile/features/users/domain/usecases/nutrition_calculator.dart';
import 'package:iron_mobile/features/users/domain/usecases/unit_converter.dart';

void main() {
  group('NutritionCalculator (Mifflin-St Jeor)', () {
    test('matches backend BMR, maintenance, target kcal, BMI, and UTC age formulas', () {
      // Male: 80kg, 180cm, 30y -> 800 + 1125 - 150 + 5 = 1780
      expect(
        NutritionCalculator.calculateMifflinStJeorBmr(
          weightKg: 80,
          heightCm: 180,
          ageYears: 30,
          sex: BiologicalSex.male,
        ),
        1780,
      );

      // Female: 60kg, 165cm, 28y -> 600 + 1031.25 - 140 - 161 = 1330.25 -> 1330
      expect(
        NutritionCalculator.calculateMifflinStJeorBmr(
          weightKg: 60,
          heightCm: 165,
          ageYears: 28,
          sex: BiologicalSex.female,
        ),
        1330,
      );

      // Out-of-bounds checks
      expect(
        NutritionCalculator.calculateMifflinStJeorBmr(
          weightKg: 15,
          heightCm: 180,
          ageYears: 30,
          sex: BiologicalSex.male,
        ),
        isNull,
      );
      expect(
        NutritionCalculator.calculateMifflinStJeorBmr(
          weightKg: 80,
          heightCm: 180,
          ageYears: 12,
          sex: BiologicalSex.male,
        ),
        isNull,
      );

      // Maintenance & target clamps
      final maint = NutritionCalculator.calculateMaintenanceKcal(
        bmrKcal: 1780,
        exerciseDaysPerWeek: 4,
      );
      expect(maint, 2759); // 1780 * 1.55
      expect(
        NutritionCalculator.calculateTargetKcal(
          maintenanceKcal: maint,
          goalDeltaPct: -20,
        ),
        2207,
      );
      expect(
        NutritionCalculator.calculateTargetKcal(
          maintenanceKcal: 850,
          goalDeltaPct: -25,
        ),
        800,
      );
      expect(
        NutritionCalculator.calculateTargetKcal(
          maintenanceKcal: 9500,
          goalDeltaPct: 25,
        ),
        10000,
      );

      expect(
        NutritionCalculator.calculateBmi(weightKg: 80, heightCm: 180),
        24.7,
      );

      final birth = DateTime.utc(1996, 12, 15);
      expect(
        NutritionCalculator.calculateAgeYears(birth, DateTime.utc(2026, 12, 1)),
        29,
      );
      expect(
        NutritionCalculator.calculateAgeYears(birth, DateTime.utc(2026, 12, 20)),
        30,
      );

      final grams = NutritionCalculator.calculateMacroGrams(
        targetKcal: 2000,
        proteinPct: 30,
        carbsPct: 40,
        fatsPct: 30,
      );
      expect(grams.proteinGrams, 150);
      expect(grams.carbsGrams, 200);
      expect(grams.fatsGrams, 67);
    });
  });

  group('MacroDistributionEngine (100% invariant + lock)', () {
    test('maintains protein + carbs + fats == 100 across unlocked and locked slider edge cases', () {
      var split = MacroDistributionEngine.presetFor(DietType.balanced);
      expect(split.proteinPct + split.carbsPct + split.fatsPct, 100);

      // Adjust protein without lock -> carbs and fats rebalance proportionally
      split = MacroDistributionEngine.adjustMacro(
        current: split,
        changed: MacroType.protein,
        desiredPct: 50,
      );
      expect(split.proteinPct, 50);
      expect(split.proteinPct + split.carbsPct + split.fatsPct, 100);
      expect(split.dietType, DietType.custom);

      // Lock protein at 50% and attempt to move protein -> ignored cleanly
      split = MacroDistributionEngine.toggleLock(
        current: split,
        macro: MacroType.protein,
      );
      expect(split.lockedMacro, MacroType.protein);
      final unchanged = MacroDistributionEngine.adjustMacro(
        current: split,
        changed: MacroType.protein,
        desiredPct: 20,
      );
      expect(unchanged, split);

      // With protein locked at 50%, move carbs to 80% -> clamped to 50%, fats becomes 0%
      final clamped = MacroDistributionEngine.adjustMacro(
        current: split,
        changed: MacroType.carbs,
        desiredPct: 80,
      );
      expect(clamped.proteinPct, 50);
      expect(clamped.carbsPct, 50);
      expect(clamped.fatsPct, 0);
      expect(clamped.proteinPct + clamped.carbsPct + clamped.fatsPct, 100);

      // Exhaustive sweep across every target 0..100 for every macro and lock state
      for (final locked in <MacroType?>[null, ...MacroType.values]) {
        final base = MacroSplit(
          proteinPct: 30,
          carbsPct: 40,
          fatsPct: 30,
          dietType: DietType.balanced,
          lockedMacro: locked,
        );
        for (final changed in MacroType.values) {
          for (var desired = -10; desired <= 110; desired += 7) {
            final next = MacroDistributionEngine.adjustMacro(
              current: base,
              changed: changed,
              desiredPct: desired,
            );
            expect(
              next.proteinPct + next.carbsPct + next.fatsPct,
              100,
              reason: 'lock=$locked changed=$changed desired=$desired',
            );
            expect(next.proteinPct, inInclusiveRange(0, 100));
            expect(next.carbsPct, inInclusiveRange(0, 100));
            expect(next.fatsPct, inInclusiveRange(0, 100));
            if (locked != null) {
              expect(next.valueOf(locked), base.valueOf(locked));
            }
          }
        }
      }
    });
  });

  group('UnitConverter (SI <-> Imperial without DB precision loss)', () {
    test('converts kg<->lb, cm<->ft/in, g<->oz, kcal<->kJ, ml<->fl oz and formats locales', () {
      const originalKg = 78.4;
      final lb = UnitConverter.kgToLb(originalKg);
      expect(lb, closeTo(172.842, 0.01));
      expect(UnitConverter.lbToKg(lb), closeTo(originalKg, 1e-9));

      // Height cm <-> ft/in including 12-inch carry check (182.88 cm = 6' 0")
      expect(
        UnitConverter.cmToFeetInches(182.88),
        const FeetInches(feet: 6, inches: 0),
      );
      expect(
        UnitConverter.cmToFeetInches(179),
        const FeetInches(feet: 5, inches: 10),
      );
      expect(
        UnitConverter.feetInchesToCm(feet: 6, inches: 0),
        closeTo(182.88, 0.001),
      );

      // Food g <-> oz
      const grams = 150.0;
      final oz = UnitConverter.gramsToOz(grams);
      expect(oz, closeTo(5.291, 0.01));
      expect(UnitConverter.ozToGrams(oz), closeTo(grams, 1e-9));

      // Energy kcal <-> kJ
      const kcal = 2200.0;
      final kj = UnitConverter.kcalToKj(kcal);
      expect(kj, closeTo(9204.8, 0.01));
      expect(UnitConverter.kjToKcal(kj), closeTo(kcal, 1e-9));

      // Water ml <-> fl oz
      const ml = 1500.0;
      final flOz = UnitConverter.mlToFlOz(ml);
      expect(flOz, closeTo(50.721, 0.01));
      expect(UnitConverter.flOzToMl(flOz), closeTo(ml, 1e-9));

      // Formatting with Metric+comma vs Imperial+dot
      const metricPrefs = UserPreferencesEntity(
        id: 'p1',
        userId: 'u1',
        weightUnit: WeightUnit.kg,
        heightUnit: HeightUnit.cm,
        foodUnit: FoodUnit.g,
        energyUnit: EnergyUnit.kcal,
        waterUnit: WaterUnit.ml,
        timeFormat: TimeFormat.h24,
        weekStart: WeekStart.monday,
        decimalSeparator: DecimalSeparator.comma,
        defaultWaterStepMl: 250,
        mealReminderEnabled: false,
        mealReminderTime: '14:00',
        waterReminderEnabled: false,
        healthSyncEnabled: false,
        version: 1,
        createdAtMs: 1,
        updatedAtMs: 1,
      );
      expect(UnitConverter.formatWeight(78.4, metricPrefs), '78,4 kg');
      expect(UnitConverter.formatHeight(179, metricPrefs), '179 cm');
      expect(UnitConverter.formatEnergy(2200, metricPrefs), '2.200 kcal');
      expect(UnitConverter.formatWaterMl(1500, metricPrefs), '1.500 ml');

      const imperialPrefs = UserPreferencesEntity(
        id: 'p2',
        userId: 'u1',
        weightUnit: WeightUnit.lb,
        heightUnit: HeightUnit.ftIn,
        foodUnit: FoodUnit.oz,
        energyUnit: EnergyUnit.kj,
        waterUnit: WaterUnit.flOz,
        timeFormat: TimeFormat.h12,
        weekStart: WeekStart.sunday,
        decimalSeparator: DecimalSeparator.dot,
        defaultWaterStepMl: 250,
        mealReminderEnabled: false,
        mealReminderTime: '14:00',
        waterReminderEnabled: false,
        healthSyncEnabled: false,
        version: 1,
        createdAtMs: 1,
        updatedAtMs: 1,
      );
      expect(UnitConverter.formatWeight(78.4, imperialPrefs), '172.8 lb');
      expect(UnitConverter.formatHeight(179, imperialPrefs), "5' 10\"");
      expect(UnitConverter.formatEnergy(2200, imperialPrefs), '9,205 kJ');
      expect(UnitConverter.formatWaterMl(1500, imperialPrefs), '50.7 fl oz');
    });
  });
}
