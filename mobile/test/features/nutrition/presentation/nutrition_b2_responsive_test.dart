import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:iron_mobile/core/database/app_database.dart';
import 'package:iron_mobile/core/design_system/design_system.dart';
import 'package:iron_mobile/core/providers/core_providers.dart';
import 'package:iron_mobile/features/nutrition/data/nutrition_providers.dart';
import 'package:iron_mobile/features/nutrition/domain/entities/nutrition_entities.dart';
import 'package:iron_mobile/features/nutrition/domain/ports/barcode_scanner_port.dart';
import 'package:iron_mobile/features/nutrition/presentation/diary/nutrition_diary_screen.dart';
import 'package:iron_mobile/features/nutrition/presentation/foods/barcode_scanner_screen.dart';
import 'package:iron_mobile/features/nutrition/presentation/foods/create_edit_food_screen.dart';
import 'package:iron_mobile/features/nutrition/presentation/foods/food_detail_screen.dart';
import 'package:iron_mobile/features/nutrition/presentation/foods/food_picker_screen.dart';
import 'package:iron_mobile/features/nutrition/presentation/foods/my_foods_screen.dart';
import 'package:iron_mobile/features/nutrition/presentation/foods/widgets/quick_create_food_sheet.dart';
import 'package:iron_mobile/features/nutrition/presentation/recipes/my_recipes_screen.dart';
import 'package:iron_mobile/features/nutrition/presentation/recipes/recipe_editor_screen.dart';
import 'package:iron_mobile/features/nutrition/presentation/recipes/widgets/recipe_detail_sheet.dart';
import 'package:iron_mobile/features/nutrition/presentation/shared/nutrition_route_args.dart';

import '../../../support/test_fakes.dart';

final class _NoopScannerPort implements BarcodeScannerPort {
  final StreamController<BarcodeDetection> _controller =
      StreamController<BarcodeDetection>.broadcast();

  @override
  Stream<BarcodeDetection> get detections => _controller.stream;

  @override
  bool get isTorchEnabled => false;

  @override
  Future<void> start() async {}

  @override
  Future<void> stop() async {}

  @override
  Future<void> toggleTorch() async {}

  @override
  Future<void> switchCamera() async {}

  @override
  Future<void> dispose() async {
    if (!_controller.isClosed) {
      await _controller.close();
    }
  }
}

Future<({AppDatabase db, Food food, Recipe recipe})> _seedImperialLongDb(
  FakeIronClock clock,
) async {
  final db = AppDatabase(NativeDatabase.memory());
  final nowMs = clock.nowUtcMs();
  const userId = '01937e50-0000-7000-8000-000000000001';

  await db.into(db.localUsers).insert(
        LocalUsersCompanion.insert(
          id: userId,
          email: 'alejandro.largo@iron.app',
          handle: 'atleta_iron_super_largo1',
          displayName: 'Alejandro Maximiliano',
          createdAtMs: nowMs,
          updatedAtMs: nowMs,
        ),
      );
  await db.into(db.localUserPreferences).insert(
        LocalUserPreferencesCompanion.insert(
          id: 'pref-imp',
          userId: userId,
          weightUnit: const Value<String>('lb'),
          heightUnit: const Value<String>('ft_in'),
          foodUnit: const Value<String>('oz'),
          energyUnit: const Value<String>('kj'),
          waterUnit: const Value<String>('fl_oz'),
          decimalSeparator: const Value<String>('dot'),
          createdAtMs: nowMs,
          updatedAtMs: nowMs,
        ),
      );
  await db.into(db.localNutritionGoals).insert(
        LocalNutritionGoalsCompanion.insert(
          id: 'goal-imp',
          userId: userId,
          targetKcal: 3150,
          maintenanceKcal: 3150,
          proteinPct: 30,
          carbsPct: 45,
          fatsPct: 25,
          waterGoalMl: const Value<int>(3500),
          createdAtMs: nowMs,
          updatedAtMs: nowMs,
        ),
      );
  await db.into(db.localUserMealSlots).insert(
        LocalUserMealSlotsCompanion.insert(
          id: 'slot-1',
          userId: userId,
          slotIndex: 0,
          name: 'Desayuno Energético Alto',
          createdAtMs: nowMs,
          updatedAtMs: nowMs,
        ),
      );
  await db.into(db.localUserMealSlots).insert(
        LocalUserMealSlotsCompanion.insert(
          id: 'slot-2',
          userId: userId,
          slotIndex: 1,
          name: 'Comida Post-Entreno',
          createdAtMs: nowMs,
          updatedAtMs: nowMs,
        ),
      );

  await db.into(db.localFoods).insert(
        LocalFoodsCompanion.insert(
          id: 'food-long',
          ownerUserId: const Value<String?>(userId),
          name: 'Salmón Noruego Salvaje Con Hierbas Aromáticas Especial',
          brand: const Value<String?>('Mercado Gourmet'),
          barcode: const Value<String?>('8412345678901'),
          source: 'user',
          baseAmountG: const Value<double>(100),
          defaultServingG: const Value<double>(220),
          kcal: 215,
          proteinG: 22.5,
          carbsG: 1.5,
          fatsG: 13.8,
          sugarsG: const Value<double?>(0.5),
          fiberG: const Value<double?>(0.2),
          saturatedFatG: const Value<double?>(3.2),
          sodiumMg: const Value<double?>(120),
          cholesterolMg: const Value<double?>(60),
          createdAtMs: nowMs,
          updatedAtMs: nowMs,
        ),
      );

  await db.into(db.localDiaryEntries).insert(
        LocalDiaryEntriesCompanion.insert(
          id: 'entry-1',
          userId: userId,
          diaryDateIso: '2026-11-30',
          mealSlotId: 'slot-1',
          foodId: const Value<String?>('food-long'),
          itemNameSnapshot:
              'Salmón Noruego Salvaje Con Hierbas Aromáticas Especial',
          quantityG: 350,
          kcal: 752.5,
          proteinG: 78.75,
          carbsG: 5.25,
          fatsG: 48.3,
          createdAtMs: nowMs,
          updatedAtMs: nowMs,
        ),
      );

  await db.into(db.localWaterLogs).insert(
        LocalWaterLogsCompanion.insert(
          id: 'water-1',
          userId: userId,
          diaryDateIso: '2026-11-30',
          amountMl: 1750,
          createdAtMs: nowMs,
          updatedAtMs: nowMs,
        ),
      );

  final food = Food(
    id: 'food-long',
    ownerUserId: userId,
    name: 'Salmón Noruego Salvaje Con Hierbas Aromáticas Especial',
    brand: 'Mercado Gourmet',
    barcode: '8412345678901',
    source: FoodSource.user,
    baseAmountG: 100,
    defaultServingG: 220,
    servingLabel: ServingLabel.g,
    kcal: 215,
    proteinG: 22.5,
    carbsG: 1.5,
    fatsG: 13.8,
    micronutrients: const Micronutrients(
      sugarsG: 0.5,
      fiberG: 0.2,
      saturatedFatG: 3.2,
      sodiumMg: 120,
      cholesterolMg: 60,
    ),
    version: 1,
    createdAtMs: nowMs,
    updatedAtMs: nowMs,
  );

  final recipe = Recipe(
    id: 'recipe-long',
    userId: userId,
    name: 'Bowl Hiperproteico Salmón Salvaje y Quinoa Real',
    servingsYield: 2,
    ingredients: <RecipeIngredient>[
      RecipeIngredient(
        id: 'ri-1',
        recipeId: 'recipe-long',
        foodId: 'food-long',
        foodName: food.name,
        amountG: 250,
        position: 0,
        food: food,
        version: 1,
        createdAtMs: nowMs,
        updatedAtMs: nowMs,
      ),
    ],
    version: 1,
    createdAtMs: nowMs,
    updatedAtMs: nowMs,
  );

  await db.into(db.localRecipes).insert(
        LocalRecipesCompanion.insert(
          id: 'recipe-long',
          userId: userId,
          name: recipe.name,
          servingsYield: const Value<double>(2),
          createdAtMs: nowMs,
          updatedAtMs: nowMs,
        ),
      );
  await db.into(db.localRecipeIngredients).insert(
        LocalRecipeIngredientsCompanion.insert(
          id: 'ri-1',
          recipeId: 'recipe-long',
          foodId: 'food-long',
          amountG: 250,
          createdAtMs: nowMs,
          updatedAtMs: nowMs,
        ),
      );

  return (db: db, food: food, recipe: recipe);
}

Future<void> _flushDispose(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(Duration.zero);
  await tester.pump(Duration.zero);
}

void main() {
  for (final viewport in const <Size>[Size(360, 780), Size(375, 812)]) {
    testWidgets(
      'All Nutrition B2 screens & sheets render with zero overflows at ${viewport.width.toInt()}x${viewport.height.toInt()} in Imperial + kJ units',
      (WidgetTester tester) async {
        tester.view.physicalSize = viewport;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final clock = FakeIronClock(DateTime.utc(2026, 11, 30, 12, 0, 0));
        final seeded = await _seedImperialLongDb(clock);
        addTearDown(seeded.db.close);

        Widget wrapScreen(Widget child) {
          final router = GoRouter(
            initialLocation: '/',
            routes: <RouteBase>[
              GoRoute(path: '/', builder: (_, _) => child),
            ],
          );
          return ProviderScope(
            overrides: <Override>[
              appDatabaseProvider.overrideWithValue(seeded.db),
              ironClockProvider.overrideWithValue(clock),
              barcodeScannerPortFactoryProvider
                  .overrideWithValue(() => _NoopScannerPort()),
            ],
            child: MaterialApp.router(
              theme: IronTheme.light,
              routerConfig: router,
            ),
          );
        }

        // 1. NutritionDiaryScreen (Imperial fl oz + oz + kJ)
        await tester.pumpWidget(wrapScreen(const NutritionDiaryScreen()));
        await tester.pumpAndSettle();
        expect(find.textContaining('kJ'), findsWidgets);
        expect(find.textContaining('fl oz'), findsWidgets);
        expect(tester.takeException(), isNull);

        // 2. FoodPickerScreen
        await tester.pumpWidget(
          wrapScreen(
            const FoodPickerScreen(
              args: FoodPickerArgs(
                diaryDateIso: '2026-11-30',
                mealSlotId: 'slot-1',
                mealSlotName: 'Desayuno Energético Alto',
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        // 3. BarcodeScannerScreen
        await tester.pumpWidget(wrapScreen(const BarcodeScannerScreen()));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        // 4. FoodDetailScreen
        await tester.pumpWidget(
          wrapScreen(
            FoodDetailScreen(
              args: FoodDetailArgs.addFood(
                food: seeded.food,
                diaryDateIso: '2026-11-30',
                mealSlotId: 'slot-1',
                mealSlotName: 'Desayuno Energético Alto',
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.textContaining('kJ'), findsWidgets);
        expect(find.textContaining('oz'), findsWidgets);
        expect(tester.takeException(), isNull);

        // 5. CreateEditFoodScreen
        await tester.pumpWidget(
          wrapScreen(
            const CreateEditFoodScreen(
              args: CreateEditFoodArgs(initialBarcode: '8412345678901'),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        // 6. MyFoodsScreen + QuickCreateFoodSheet
        await tester.pumpWidget(wrapScreen(const MyFoodsScreen()));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        await tester.tap(find.byKey(const Key('my_foods_add_btn')));
        await tester.pumpAndSettle();
        expect(find.byType(QuickCreateFoodSheet), findsOneWidget);
        expect(tester.takeException(), isNull);
        Navigator.of(tester.element(find.byType(QuickCreateFoodSheet))).pop();
        await tester.pumpAndSettle();

        // 7. MyRecipesScreen + RecipeDetailSheet
        await tester.pumpWidget(wrapScreen(const MyRecipesScreen()));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        await tester.tap(find.textContaining('Bowl Hiperproteico'));
        await tester.pumpAndSettle();
        expect(find.byType(RecipeDetailSheet), findsOneWidget);
        expect(tester.takeException(), isNull);
        Navigator.of(tester.element(find.byType(RecipeDetailSheet))).pop();
        await tester.pumpAndSettle();

        // 8. RecipeEditorScreen
        await tester.pumpWidget(
          wrapScreen(
            RecipeEditorScreen(
              args: RecipeEditorArgs(existingRecipe: seeded.recipe),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        await _flushDispose(tester);
      },
    );
  }
}
