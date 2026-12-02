import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:iron_mobile/core/database/app_database.dart';
import 'package:iron_mobile/core/providers/core_providers.dart';
import 'package:iron_mobile/core/router/iron_routes.dart';
import 'package:iron_mobile/core/theme/iron_theme.dart';
import 'package:iron_mobile/features/nutrition/presentation/diary/nutrition_diary_screen.dart';
import 'package:iron_mobile/features/nutrition/presentation/diary/widgets/segmented_calorie_ring.dart';
import 'package:iron_mobile/features/nutrition/presentation/foods/food_detail_screen.dart';
import 'package:iron_mobile/features/nutrition/presentation/foods/food_picker_screen.dart';
import 'package:iron_mobile/features/nutrition/presentation/shared/nutrition_route_args.dart';

import '../../../support/test_fakes.dart';

Future<AppDatabase> _seedDiaryDb(FakeIronClock clock) async {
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
  await db.into(db.localNutritionGoals).insert(
        LocalNutritionGoalsCompanion.insert(
          id: '01937e50-0000-7000-8000-000000000010',
          userId: userId,
          targetKcal: 2000,
          maintenanceKcal: 2200,
          proteinPct: 30,
          carbsPct: 40,
          fatsPct: 30,
          waterGoalMl: const Value<int>(2000),
          createdAtMs: nowMs,
          updatedAtMs: nowMs,
        ),
      );
  await db.into(db.localFoods).insert(
        LocalFoodsCompanion.insert(
          id: 'food-oats',
          ownerUserId: const Value<String?>(userId),
          name: 'Avena molida',
          brand: const Value<String?>('Hacendado'),
          source: 'user',
          baseAmountG: const Value<double>(100),
          defaultServingG: const Value<double>(60),
          servingLabel: const Value<String>('g'),
          kcal: 380,
          proteinG: 14,
          carbsG: 60,
          fatsG: 7,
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
    'NutritionDiaryScreen renders segmented ring, auto-seeds 4 slots, adds/edits/deletes food, shifts dates, and validates hydration quick + custom drawer',
    (WidgetTester tester) async {
      final clock = FakeIronClock(DateTime.utc(2026, 11, 30, 12, 0, 0));
      final db = await _seedDiaryDb(clock);
      addTearDown(db.close);

      final router = GoRouter(
        initialLocation: IronRoutes.nutritionDiary,
        routes: <RouteBase>[
          GoRoute(
            path: IronRoutes.nutritionDiary,
            builder: (_, _) => const NutritionDiaryScreen(),
          ),
          GoRoute(
            path: IronRoutes.nutritionFoodPicker,
            builder: (_, GoRouterState state) => FoodPickerScreen(
              args: state.extra! as FoodPickerArgs,
            ),
          ),
          GoRoute(
            path: IronRoutes.nutritionFoodDetail,
            builder: (_, GoRouterState state) => FoodDetailScreen(
              args: state.extra! as FoodDetailArgs,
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

      // Default 4 slots seeded automatically + Hero ring visible
      expect(find.byType(SegmentedCalorieRing), findsOneWidget);
      expect(find.text('Tu nutrición'), findsOneWidget);
      expect(find.text('Hoy, 30 nov'), findsOneWidget);
      expect(find.text('Desayuno'), findsOneWidget);
      expect(find.text('Comida'), findsOneWidget);

      final slots = await db.select(db.localUserMealSlots).get();
      expect(slots.length, 4);
      final breakfastId = slots
          .firstWhere((LocalUserMealSlot s) => s.name == 'Desayuno')
          .id;

      // Tap '+' on Desayuno -> Pick Avena molida -> Detail -> Add (60g => 228 kcal)
      await tester.scrollUntilVisible(
        find.byKey(Key('meal_add_$breakfastId')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.byKey(Key('meal_add_$breakfastId')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(Key('meal_add_$breakfastId')));
      await tester.pumpAndSettle();

      expect(find.byType(FoodPickerScreen), findsOneWidget);
      expect(find.text('Avena molida'), findsOneWidget);
      await tester.tap(find.text('Avena molida'));
      await tester.pumpAndSettle();

      expect(find.byType(FoodDetailScreen), findsOneWidget);
      expect(find.text('228'), findsOneWidget); // 380 * 0.6 = 228 kcal
      await tester.scrollUntilVisible(
        find.byKey(const Key('detail_confirm_btn')),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.byKey(const Key('detail_confirm_btn')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('detail_confirm_btn')));
      await tester.pumpAndSettle();

      // Back on Diary: hero shows 228 kcal and Te quedan 1.772 kcal
      expect(find.byType(NutritionDiaryScreen), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Te quedan 1.772 kcal'),
        -250,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('228'), findsWidgets);
      expect(find.text('Te quedan 1.772 kcal'), findsOneWidget);

      // Expand Desayuno -> tap Avena molida entry to edit to 100g (380 kcal)
      await tester.scrollUntilVisible(
        find.text('Desayuno'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.text('Desayuno'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Desayuno'));
      await tester.pumpAndSettle();
      expect(find.text('Avena molida'), findsOneWidget);

      await tester.tap(find.text('Avena molida'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('detail_qty_input')), '100');
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.byKey(const Key('detail_confirm_btn')),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.byKey(const Key('detail_confirm_btn')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('detail_confirm_btn')));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Te quedan 1.620 kcal'),
        -250,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Te quedan 1.620 kcal'), findsOneWidget);

      // Delete entry directly from expanded slot
      final entries = await db.select(db.localDiaryEntries).get();
      final entryId = entries.single.id;
      await tester.scrollUntilVisible(
        find.byKey(Key('entry_delete_$entryId')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.byKey(Key('entry_delete_$entryId')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(Key('entry_delete_$entryId')));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Te quedan 2.000 kcal'),
        -250,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Te quedan 2.000 kcal'), findsOneWidget);

      // Hydration card: quick chip 500 ml, add twice -> 1000 ml, subtract -> 500 ml
      await tester.scrollUntilVisible(
        find.byKey(const Key('water_chip_500')),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.byKey(const Key('water_chip_500')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('water_chip_500')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('water_add_btn')));
      await tester.tap(find.byKey(const Key('water_add_btn')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('water_add_btn')));
      await tester.pumpAndSettle();
      expect(find.text('1.000'), findsOneWidget);

      await tester.tap(find.byKey(const Key('water_sub_btn')));
      await tester.pumpAndSettle();
      expect(find.text('500'), findsOneWidget);

      // Open 'Otra' custom drawer -> test invalid '5' -> valid '350' -> add => 850 ml
      await tester.tap(find.byKey(const Key('water_chip_other')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('water_custom_apply')));
      await tester.enterText(find.byKey(const Key('water_custom_input')), '5');
      await tester.tap(find.byKey(const Key('water_custom_apply')));
      await tester.pumpAndSettle();
      expect(
        find.text('Introduce una medida entre 10 ml y 2.000 ml.'),
        findsOneWidget,
      );

      await tester.enterText(
        find.byKey(const Key('water_custom_input')),
        '350',
      );
      await tester.tap(find.byKey(const Key('water_custom_apply')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('water_add_btn')));
      await tester.tap(find.byKey(const Key('water_add_btn')));
      await tester.pumpAndSettle();
      expect(find.text('850'), findsOneWidget);

      // Switch to previous day -> shows 0 ml & empty diary for 29 nov
      await tester.scrollUntilVisible(
        find.byKey(const Key('diary_prev_day')),
        -250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.byKey(const Key('diary_prev_day')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('diary_prev_day')));
      await tester.pumpAndSettle();
      expect(find.text('Ayer, 29 nov'), findsOneWidget);
      expect(find.text('Diario de ayer'), findsOneWidget);

      await _flushDispose(tester);
    },
  );
}
