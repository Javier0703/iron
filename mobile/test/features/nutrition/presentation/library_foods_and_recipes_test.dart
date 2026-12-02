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
import 'package:iron_mobile/features/nutrition/presentation/foods/my_foods_screen.dart';
import 'package:iron_mobile/features/nutrition/presentation/foods/widgets/quick_create_food_sheet.dart';
import 'package:iron_mobile/features/nutrition/presentation/recipes/my_recipes_screen.dart';
import 'package:iron_mobile/features/nutrition/presentation/recipes/recipe_editor_screen.dart';
import 'package:iron_mobile/features/nutrition/presentation/recipes/widgets/recipe_detail_sheet.dart';
import 'package:iron_mobile/features/nutrition/presentation/settings/settings_screen.dart';
import 'package:iron_mobile/features/nutrition/presentation/shared/nutrition_route_args.dart';

import '../../../support/test_fakes.dart';

Future<AppDatabase> _seedLibraryDb(FakeIronClock clock) async {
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
          id: 'slot-desayuno',
          userId: userId,
          slotIndex: 0,
          name: 'Desayuno',
          createdAtMs: nowMs,
          updatedAtMs: nowMs,
        ),
      );
  await db.into(db.localFoods).insert(
        LocalFoodsCompanion.insert(
          id: 'food-oats',
          ownerUserId: const Value<String?>(userId),
          name: 'Avena Molida',
          brand: const Value<String?>('Hacendado'),
          source: 'user',
          baseAmountG: const Value<double>(100),
          defaultServingG: const Value<double>(100),
          kcal: 400,
          proteinG: 15,
          carbsG: 60,
          fatsG: 10,
          createdAtMs: nowMs,
          updatedAtMs: nowMs,
        ),
      );
  return db;
}

Future<void> _scrollAndTap(
  WidgetTester tester,
  Finder target, {
  double delta = 250,
}) async {
  await tester.scrollUntilVisible(
    target,
    delta,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<void> _flushDispose(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(Duration.zero);
  await tester.pump(Duration.zero);
}

void main() {
  testWidgets(
    'End-to-end Settings -> Mis alimentos (QuickCreateFoodSheet) & Mis recetas -> RecipeEditor live aggregation & RecipeDetailSheet logging',
    (WidgetTester tester) async {
      final clock = FakeIronClock(DateTime.utc(2026, 11, 30, 12, 0, 0));
      final db = await _seedLibraryDb(clock);
      addTearDown(db.close);

      final router = GoRouter(
        initialLocation: IronRoutes.nutritionSettings,
        routes: <RouteBase>[
          GoRoute(
            path: IronRoutes.nutritionSettings,
            builder: (_, _) => const SettingsScreen(),
            routes: <RouteBase>[
              GoRoute(
                path: 'foods',
                builder: (_, _) => const MyFoodsScreen(),
              ),
              GoRoute(
                path: 'recipes',
                builder: (_, _) => const MyRecipesScreen(),
                routes: <RouteBase>[
                  GoRoute(
                    path: 'editor',
                    builder: (_, GoRouterState state) => RecipeEditorScreen(
                      args: state.extra as RecipeEditorArgs? ??
                          const RecipeEditorArgs(),
                    ),
                  ),
                ],
              ),
            ],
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

      // 1) Navigate Settings -> Mis alimentos
      await tester.scrollUntilVisible(
        find.text('Mis alimentos'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Mis alimentos'));
      await tester.pumpAndSettle();
      expect(find.byType(MyFoodsScreen), findsOneWidget);

      // Open QuickCreateFoodSheet & add 'Proteína Whey' (100g => 400 kcal)
      await tester.tap(find.byKey(const Key('my_foods_add_btn')));
      await tester.pumpAndSettle();
      expect(find.byType(QuickCreateFoodSheet), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('nf_name_input')),
        'Proteína Whey',
      );
      await tester.enterText(find.byKey(const Key('nf_protein_input')), '80');
      await tester.enterText(find.byKey(const Key('nf_carbs_input')), '10');
      await tester.enterText(find.byKey(const Key('nf_fats_input')), '4.44');
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const Key('nf_save_btn')));
      await tester.tap(find.byKey(const Key('nf_save_btn')));
      await tester.pumpAndSettle();

      expect(find.text('Proteína Whey'), findsOneWidget);
      expect(find.text('2 alimentos guardados'), findsOneWidget);

      // Navigate back to Settings -> Mis recetas
      await tester.tap(find.byKey(const Key('subview_back_btn')));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Mis recetas'));
      await tester.pumpAndSettle();
      expect(find.byType(MyRecipesScreen), findsOneWidget);

      // 2) Open RecipeEditorScreen -> add 100g Avena Molida (400 kcal) + 100g Proteína Whey (400 kcal)
      await tester.tap(find.byKey(const Key('my_recipes_add_btn')));
      await tester.pumpAndSettle();
      expect(find.byType(RecipeEditorScreen), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('recipe_name_input')),
        'Porridge Anabólico',
      );

      // Set servings yield to 2 (tap + twice from 1.0 -> 2.0)
      await tester.tap(find.byKey(const Key('recipe_servings_plus_btn')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('recipe_servings_plus_btn')));
      await tester.pumpAndSettle();

      await _scrollAndTap(
        tester,
        find.byKey(const Key('avail_ing_add_food-oats')),
      );

      final wheyRows = await db.select(db.localFoods).get();
      final wheyId = wheyRows
          .firstWhere((LocalFood f) => f.name == 'Proteína Whey')
          .id;
      await _scrollAndTap(
        tester,
        find.byKey(Key('avail_ing_add_$wheyId')),
      );

      // Scroll back to top Hero to assert live total & per-serving kcal
      await tester.scrollUntilVisible(
        find.text('TOTAL DE LA RECETA'),
        -250,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('800 kcal'), findsOneWidget);
      expect(find.textContaining('Por ración (1/2):'), findsOneWidget);
      expect(find.textContaining('400 kcal · P 48 g'), findsOneWidget);

      // Save recipe (wait for floating toast dismissal so SnackBar does not cover button)
      await tester.pump(const Duration(seconds: 6));
      await tester.pumpAndSettle();
      await _scrollAndTap(
        tester,
        find.byKey(const Key('recipe_save_btn')),
      );

      expect(find.byType(MyRecipesScreen), findsOneWidget);
      expect(find.text('Porridge Anabólico'), findsOneWidget);

      // Tap recipe -> opens RecipeDetailSheet -> log 1 serving to Desayuno
      await tester.tap(find.text('Porridge Anabólico'));
      await tester.pumpAndSettle();
      expect(find.byType(RecipeDetailSheet), findsOneWidget);

      await tester.ensureVisible(find.byKey(const Key('recipe_detail_log_btn')));
      await tester.tap(find.byKey(const Key('recipe_detail_log_btn')));
      await tester.pumpAndSettle();

      final logged = await db.select(db.localDiaryEntries).get();
      expect(logged, hasLength(1));
      expect(logged.single.itemNameSnapshot, 'Porridge Anabólico');
      expect(logged.single.kcal, closeTo(400, 0.5));

      await _flushDispose(tester);
    },
  );
}
