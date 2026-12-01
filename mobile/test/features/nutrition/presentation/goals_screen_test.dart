import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:iron_mobile/core/database/app_database.dart';
import 'package:iron_mobile/core/design_system/design_system.dart';
import 'package:iron_mobile/core/providers/core_providers.dart';
import 'package:iron_mobile/features/nutrition/presentation/goals/goals_screen.dart';
import 'package:iron_mobile/features/nutrition/presentation/goals/widgets/calorie_calculator_sheet.dart';

import '../../../support/test_fakes.dart';

Future<AppDatabase> _seedUserDb(FakeIronClock clock) async {
  final db = AppDatabase(NativeDatabase.memory());
  final nowMs = clock.nowUtcMs();
  const userId = '01937e50-0000-7000-8000-000000000001';

  await db.into(db.localUsers).insert(
        LocalUsersCompanion.insert(
          id: userId,
          email: 'carlos@iron.app',
          handle: 'carlos_fit',
          displayName: 'Carlos Vega',
          birthDateIso: const Value<String?>('1996-05-10'),
          biologicalSex: const Value<String?>('male'),
          heightCm: const Value<double?>(180.0),
          startWeightKg: const Value<double?>(80.0),
          goalWeightKg: const Value<double?>(76.0),
          createdAtMs: nowMs,
          updatedAtMs: nowMs,
        ),
      );
  return db;
}

void main() {
  testWidgets(
    'GoalsScreen adjusts ±50 kcal, locks Protein at 100% macro invariant, calculates Mifflin-St Jeor, and saves to Drift',
    (WidgetTester tester) async {
      final clock = FakeIronClock(DateTime.utc(2026, 11, 30, 12, 0, 0));
      final db = await _seedUserDb(clock);
      addTearDown(db.close);

      await tester.pumpWidget(
        ProviderScope(
          overrides: <Override>[
            appDatabaseProvider.overrideWithValue(db),
            ironClockProvider.overrideWithValue(clock),
          ],
          child: MaterialApp(
            theme: IronTheme.light,
            home: const GoalsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Objetivos'), findsOneWidget);
      expect(find.text('2.200 kcal'), findsOneWidget);
      expect(find.text('Total: 100%'), findsOneWidget);

      // Step +50 kcal
      await tester.tap(find.text('+50'));
      await tester.pumpAndSettle();
      expect(find.text('2.250 kcal'), findsOneWidget);

      // Select High Protein preset (35 / 40 / 25)
      await tester.scrollUntilVisible(
        find.text('Alta en proteína'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.text('Alta en proteína'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Alta en proteína'));
      await tester.pumpAndSettle();
      expect(find.text('35%'), findsOneWidget);
      expect(find.text('40%'), findsOneWidget);
      expect(find.text('25%'), findsOneWidget);

      // Lock Protein (first lock button), drag Carbs slider -> total remains strictly 100% and Protein remains 35%
      final lockProteinBtn = find.byTooltip('Bloquear Proteínas');
      await tester.scrollUntilVisible(
        lockProteinBtn,
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(lockProteinBtn);
      await tester.pumpAndSettle();
      await tester.tap(lockProteinBtn);
      await tester.pumpAndSettle();

      final carbsSlider = find.byType(Slider).at(1);
      await tester.scrollUntilVisible(
        carbsSlider,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(carbsSlider);
      await tester.pumpAndSettle();
      await tester.drag(carbsSlider, const Offset(80, 0));
      await tester.pumpAndSettle();

      expect(find.text('Total: 100%'), findsOneWidget);
      expect(find.text('35%'), findsWidgets);

      // Open Mifflin-St Jeor Calorie Calculator sheet (scroll back up to Hero card)
      await tester.scrollUntilVisible(
        find.text('Calcular objetivo calórico'),
        -250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.text('Calcular objetivo calórico'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Calcular objetivo calórico'));
      await tester.pumpAndSettle();

      expect(find.byType(CalorieCalculatorSheet), findsOneWidget);
      expect(find.text('Calculadora calórica'), findsOneWidget);

      // Select 5 training days & −15% deficit chip -> verify kg/sem pace preview
      await tester.tap(find.text('5'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Perder −15%'));
      await tester.pumpAndSettle();

      expect(find.textContaining('kg/sem'), findsOneWidget);

      // Apply calculated target
      await tester.ensureVisible(find.textContaining('Aplicar '));
      await tester.tap(find.textContaining('Aplicar '));
      await tester.pumpAndSettle();
      // Let toast auto-dismiss so it never obscures the bottom Save button
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();

      // Adjust water goal +250 ml and Save to Drift + sync_outbox
      await tester.scrollUntilVisible(
        find.byTooltip('Sumar 250 ml'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.byTooltip('Sumar 250 ml'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Sumar 250 ml'));
      await tester.pumpAndSettle();
      expect(find.text('2.750 ml'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Guardar objetivos'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.text('Guardar objetivos'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Guardar objetivos'));
      await tester.pumpAndSettle();

      final savedGoals = await db.select(db.localNutritionGoals).getSingle();
      expect(savedGoals.proteinPct, 35);
      expect(savedGoals.proteinPct + savedGoals.carbsPct + savedGoals.fatsPct, 100);
      expect(savedGoals.lockedMacro, 'protein');
      expect(savedGoals.waterGoalMl, 2750);
      expect(savedGoals.exerciseDaysPerWeek, 5);
      expect(savedGoals.bmrKcal, isNotNull);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(Duration.zero);
      await tester.pump(Duration.zero);
    },
  );
}
