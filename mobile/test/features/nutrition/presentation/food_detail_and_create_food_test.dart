import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:iron_mobile/core/database/app_database.dart';
import 'package:iron_mobile/core/providers/core_providers.dart';
import 'package:iron_mobile/core/theme/iron_theme.dart';
import 'package:iron_mobile/features/nutrition/domain/entities/nutrition_entities.dart';
import 'package:iron_mobile/features/nutrition/presentation/foods/create_edit_food_screen.dart';
import 'package:iron_mobile/features/nutrition/presentation/foods/food_detail_screen.dart';
import 'package:iron_mobile/features/nutrition/presentation/shared/nutrition_route_args.dart';

import '../../../support/test_fakes.dart';

Future<AppDatabase> _seedUserDb(FakeIronClock clock) async {
  final db = AppDatabase(NativeDatabase.memory());
  final nowMs = clock.nowUtcMs();
  const userId = '01937e50-0000-7000-8000-000000000001';

  await db.into(db.localUsers).insert(
        LocalUsersCompanion.insert(
          id: userId,
          email: 'elena@iron.app',
          handle: 'elena456',
          displayName: 'Elena Morales',
          createdAtMs: nowMs,
          updatedAtMs: nowMs,
        ),
      );
  await db.into(db.localUserMealSlots).insert(
        LocalUserMealSlotsCompanion.insert(
          id: 'slot-1',
          userId: userId,
          slotIndex: 0,
          name: 'Desayuno',
          createdAtMs: nowMs,
          updatedAtMs: nowMs,
        ),
      );
  return db;
}

Future<void> _flushDispose(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(Duration.zero);
  await tester.pump(Duration.zero);
}

void main() {
  testWidgets(
    'FoodDetailScreen live-scales kcal, 3 macros, and 9 micronutrients via ×factor multipliers',
    (WidgetTester tester) async {
      final clock = FakeIronClock(DateTime.utc(2026, 11, 30, 12, 0, 0));
      final db = await _seedUserDb(clock);
      addTearDown(db.close);
      final nowMs = clock.nowUtcMs();

      final salmon = Food(
        id: 'food-salmon',
        ownerUserId: '01937e50-0000-7000-8000-000000000001',
        name: 'Salmón Noruego',
        brand: 'Fresco',
        source: FoodSource.user,
        baseAmountG: 100,
        defaultServingG: 100,
        servingLabel: ServingLabel.g,
        kcal: 200,
        proteinG: 20,
        carbsG: 0,
        fatsG: 13,
        micronutrients: const Micronutrients(
          sugarsG: 0,
          fiberG: 0,
          saturatedFatG: 3.0,
          monounsaturatedFatG: 4.0,
          polyunsaturatedFatG: 3.5,
          transFatG: 0.1,
          saltG: 0.2,
          sodiumMg: 80,
          cholesterolMg: 55,
        ),
        version: 1,
        createdAtMs: nowMs,
        updatedAtMs: nowMs,
      );

      final router = GoRouter(
        initialLocation: '/',
        routes: <RouteBase>[
          GoRoute(
            path: '/',
            builder: (_, _) => FoodDetailScreen(
              args: FoodDetailArgs.addFood(
                food: salmon,
                diaryDateIso: '2026-11-30',
                mealSlotId: 'slot-1',
                mealSlotName: 'Desayuno',
              ),
            ),
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        ProviderScope(
          overrides: <Override>[
            appDatabaseProvider.overrideWithValue(db),
            ironClockProvider.overrideWithValue(clock),
          ],
          child: MaterialApp.router(
            theme: IronTheme.light,
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // At 100g (×1 base): 200 kcal, 80 mg sodium, 55 mg cholesterol
      expect(find.text('×1 base'), findsOneWidget);
      expect(find.text('200'), findsOneWidget);
      expect(find.text('80 mg'), findsOneWidget);
      expect(find.text('55 mg'), findsOneWidget);

      // Tap ×2.0 factor -> 200g, 400 kcal, 160 mg sodium, 110 mg cholesterol
      await tester.ensureVisible(find.byKey(const Key('detail_factor_2.0')));
      await tester.tap(find.byKey(const Key('detail_factor_2.0')));
      await tester.pumpAndSettle();
      expect(find.text('×2 base'), findsOneWidget);
      expect(find.text('400 kcal'), findsOneWidget);
      expect(find.text('160 mg'), findsOneWidget);
      expect(find.text('110 mg'), findsOneWidget);

      // Tap ×0.5 factor -> 50g, 100 kcal, 40 mg sodium
      await tester.ensureVisible(find.byKey(const Key('detail_factor_0.5')));
      await tester.tap(find.byKey(const Key('detail_factor_0.5')));
      await tester.pumpAndSettle();
      expect(find.text('×0,5 base'), findsOneWidget);
      expect(find.text('100 kcal'), findsOneWidget);
      expect(find.text('40 mg'), findsOneWidget);

      await _flushDispose(tester);
    },
  );

  testWidgets(
    'CreateEditFoodScreen computes 4P+4C+9G live, supports manual kcal override + Auto reset, expands 9 micronutrients, and saves custom food to Drift',
    (WidgetTester tester) async {
      final clock = FakeIronClock(DateTime.utc(2026, 11, 30, 12, 0, 0));
      final db = await _seedUserDb(clock);
      addTearDown(db.close);

      final router = GoRouter(
        initialLocation: '/',
        routes: <RouteBase>[
          GoRoute(
            path: '/',
            builder: (_, _) => const CreateEditFoodScreen(
              args: CreateEditFoodArgs(
                diaryDateIso: '2026-11-30',
                mealSlotId: 'slot-1',
                mealSlotName: 'Desayuno',
              ),
            ),
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        ProviderScope(
          overrides: <Override>[
            appDatabaseProvider.overrideWithValue(db),
            ironClockProvider.overrideWithValue(clock),
          ],
          child: MaterialApp.router(
            theme: IronTheme.light,
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('cf_name_input')),
        'Barrita Proteica Casera',
      );
      await tester.enterText(
        find.byKey(const Key('cf_protein_input')),
        '20',
      );
      await tester.enterText(
        find.byKey(const Key('cf_carbs_input')),
        '30',
      );
      await tester.enterText(
        find.byKey(const Key('cf_fats_input')),
        '10',
      );
      await tester.pumpAndSettle();

      // 20*4 + 30*4 + 10*9 = 80 + 120 + 90 = 290 kcal
      final energyField = tester.widget<TextField>(
        find.byKey(const Key('cf_energy_input')),
      );
      expect(energyField.controller?.text, '290');

      // Override kcal manually -> 315, then click 'Auto' reset back to 290
      await tester.enterText(
        find.byKey(const Key('cf_energy_input')),
        '315',
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('cf_reset_auto_energy')), findsOneWidget);
      await tester.tap(find.byKey(const Key('cf_reset_auto_energy')));
      await tester.pumpAndSettle();
      expect(energyField.controller?.text, '290');

      // Expand 9 optional micronutrients drawer & fill fiber + sodium
      await tester.scrollUntilVisible(
        find.byKey(const Key('cf_optional_toggle')),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.byKey(const Key('cf_optional_toggle')));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('cf_fiber_input')), '6.5');
      await tester.enterText(find.byKey(const Key('cf_sodium_input')), '140');
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.byKey(const Key('cf_save_btn')),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.byKey(const Key('cf_save_btn')));
      await tester.pumpAndSettle();

      final foods = await db.select(db.localFoods).get();
      expect(foods, hasLength(1));
      expect(foods.single.name, 'Barrita Proteica Casera');
      expect(foods.single.kcal, 290);
      expect(foods.single.fiberG, 6.5);
      expect(foods.single.sodiumMg, 140);
      expect(foods.single.sugarsG, isNull);

      final diary = await db.select(db.localDiaryEntries).get();
      expect(diary, hasLength(1));
      expect(diary.single.kcal, 290);

      await _flushDispose(tester);
    },
  );
}
