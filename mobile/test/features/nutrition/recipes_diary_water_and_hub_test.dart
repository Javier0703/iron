import 'package:dio/dio.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iron_mobile/core/database/app_database.dart';
import 'package:iron_mobile/core/network/dio_client.dart';
import 'package:iron_mobile/core/providers/core_providers.dart';
import 'package:iron_mobile/core/sync/connectivity_monitor.dart';
import 'package:iron_mobile/core/sync/outbox_manager.dart';
import 'package:iron_mobile/core/sync/sync_constants.dart';
import 'package:iron_mobile/core/sync/sync_entity_applier.dart';
import 'package:iron_mobile/core/sync/sync_models.dart';
import 'package:iron_mobile/features/hub/data/hub_overview_provider.dart';
import 'package:iron_mobile/features/nutrition/data/diary_repository.dart';
import 'package:iron_mobile/features/nutrition/data/foods_repository.dart';
import 'package:iron_mobile/features/nutrition/data/nutrition_providers.dart';
import 'package:iron_mobile/features/nutrition/data/recipes_repository.dart';
import 'package:iron_mobile/features/nutrition/domain/entities/nutrition_entities.dart';
import 'package:iron_mobile/features/users/domain/entities/user_entities.dart';

import '../../support/test_fakes.dart';

void main() {
  const userId = '01937e50-0000-7000-8000-000000000001';
  const slotId = '01937e50-0000-7000-8000-000000000011';
  const dateIso = '2026-12-02';

  test(
    'RecipesRepository, DiaryRepository, WaterLogsRepository write Drift + outbox in valid FK order and reflect live in hubOverviewStreamProvider',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final clock = FakeIronClock(DateTime.utc(2026, 12, 2, 12, 0, 0, 0));
      final connectivity = NetworkConnectivityMonitor(initialOnline: false);
      addTearDown(connectivity.dispose);
      final dio = createIronDioClient(
        httpClientAdapter: FakeHttpAdapter(
          (RequestOptions _, int _) async => emptyResponseBody(statusCode: 204),
        ),
      );
      addTearDown(dio.close);

      final nowMs = clock.nowUtcMs();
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
              id: slotId,
              userId: userId,
              slotIndex: 0,
              name: 'Desayuno',
              createdAtMs: nowMs,
              updatedAtMs: nowMs,
            ),
          );
      await db.into(db.localNutritionGoals).insert(
            LocalNutritionGoalsCompanion.insert(
              id: 'goal-1',
              userId: userId,
              targetKcal: 2100,
              maintenanceKcal: 2300,
              proteinPct: 30,
              carbsPct: 40,
              fatsPct: 30,
              waterGoalMl: const Value<int>(2500),
              createdAtMs: nowMs,
              updatedAtMs: nowMs,
            ),
          );

      final container = ProviderContainer(
        overrides: <Override>[
          appDatabaseProvider.overrideWithValue(db),
          ironClockProvider.overrideWithValue(clock),
          connectivityMonitorProvider.overrideWithValue(connectivity),
          authenticatedDioProvider.overrideWithValue(dio),
        ],
      );
      addTearDown(container.dispose);

      final foodsRepo = container.read(foodsRepositoryProvider);
      final recipesRepo = container.read(recipesRepositoryProvider);
      final diaryRepo = container.read(diaryRepositoryProvider);
      final waterRepo = container.read(waterLogsRepositoryProvider);
      final outbox = container.read(outboxManagerProvider);

      // Seed custom foods
      final oats = await foodsRepo.createFood(
        userId,
        const UpsertFoodInput(
          name: 'Avena',
          baseAmountG: 100,
          proteinG: 14,
          carbsG: 60,
          fatsG: 7,
          kcal: 360,
          micronutrients: Micronutrients(fiberG: 10),
        ),
      );
      final whey = await foodsRepo.createFood(
        userId,
        const UpsertFoodInput(
          name: 'Whey Isolate',
          baseAmountG: 100,
          proteinG: 86,
          carbsG: 4,
          fatsG: 2,
          kcal: 380,
        ),
      );

      // Create recipe (2 servings)
      final recipe = await recipesRepo.createRecipe(
        userId,
        UpsertRecipeInput(
          name: 'Bowl Proteico',
          servingsYield: 2,
          ingredients: <RecipeIngredientDraft>[
            RecipeIngredientDraft(foodId: oats.id, amountG: 100, position: 0),
            RecipeIngredientDraft(foodId: whey.id, amountG: 50, position: 1),
          ],
        ),
      );
      expect(recipe.ingredients, hasLength(2));

      // Update recipe removing whey and keeping oats -> removed ingredient is soft-deleted (0 physical DELETE)
      clock.advance(const Duration(seconds: 1));
      final updatedRecipe = await recipesRepo.updateRecipe(
        userId,
        recipe.id,
        UpsertRecipeInput(
          name: 'Bowl Avena',
          servingsYield: 1,
          ingredients: <RecipeIngredientDraft>[
            RecipeIngredientDraft(
              id: recipe.ingredients.first.id,
              foodId: oats.id,
              amountG: 80,
              position: 0,
            ),
          ],
        ),
      );
      expect(updatedRecipe.ingredients, hasLength(1));
      final allIngRows = await db.select(db.localRecipeIngredients).get();
      expect(allIngRows, hasLength(2));
      expect(
        allIngRows.where((LocalRecipeIngredient r) => r.deletedAtMs != null),
        hasLength(1),
      );

      // Log food + recipe into diary
      final foodEntry = await diaryRepo.logFoodEntry(
        userId,
        LogDiaryFoodInput(
          diaryDateIso: dateIso,
          mealSlotId: slotId,
          foodId: whey.id,
          quantityG: 30,
        ),
      );
      expect(foodEntry.kcal, 114.0);
      expect(foodEntry.proteinG, 25.8);

      final recipeEntry = await diaryRepo.logRecipeEntry(
        userId,
        LogDiaryRecipeInput(
          diaryDateIso: dateIso,
          mealSlotId: slotId,
          recipeId: updatedRecipe.id,
          servingsCount: 1,
        ),
      );
      expect(recipeEntry.kcal, 288.0);
      expect(recipeEntry.micronutrients.fiberG, 8.0);

      // Verify outbox topological FK order: food_item -> recipe -> diary_entry
      final orderedBatch = await outbox.selectOrderedPendingBatch();
      final idxFood = orderedBatch.indexWhere(
        (SyncOutboxData r) => r.entityType == SyncEntityTypes.foodItem,
      );
      final idxRecipe = orderedBatch.indexWhere(
        (SyncOutboxData r) => r.entityType == SyncEntityTypes.recipe,
      );
      final idxDiary = orderedBatch.indexWhere(
        (SyncOutboxData r) => r.entityType == SyncEntityTypes.diaryEntry,
      );
      expect(idxFood, lessThan(idxRecipe));
      expect(idxRecipe, lessThan(idxDiary));

      // Water logs: quick step, custom, safe subtraction without negatives
      await waterRepo.addQuickStep(
        userId: userId,
        diaryDateIso: dateIso,
        stepMl: 250,
      );
      await waterRepo.addCustomWater(
        userId: userId,
        diaryDateIso: dateIso,
        amountMl: 100,
      );
      final sub = await waterRepo.subtractQuickStep(
        userId: userId,
        diaryDateIso: dateIso,
        stepMl: 500,
      );
      // Clamped to -350 ml so daily total becomes 0 (never negative)
      expect(sub?.amountMl, -350);
      expect(await waterRepo.watchDailyTotalMl(userId, dateIso).first, 0);

      // Subtracting when already 0 returns null
      expect(
        await waterRepo.subtractQuickStep(
          userId: userId,
          diaryDateIso: dateIso,
          stepMl: 250,
        ),
        isNull,
      );

      // Add water again and verify live reflection in hubOverviewStreamProvider
      await waterRepo.addQuickStep(
        userId: userId,
        diaryDateIso: dateIso,
        stepMl: 500,
      );

      // Wait for primaryUserStreamProvider + hubOverviewStreamProvider
      final subHub = container.listen(
        hubOverviewStreamProvider,
        (AsyncValue<HubOverviewData?>? _, AsyncValue<HubOverviewData?> _) {},
      );
      addTearDown(subHub.close);

      HubOverviewData? overview;
      for (var i = 0; i < 20; i++) {
        overview = container.read(hubOverviewStreamProvider).valueOrNull;
        if (overview != null && overview.consumedKcal > 0) {
          break;
        }
        await Future<void>.delayed(const Duration(milliseconds: 15));
      }

      expect(overview, isNotNull);
      expect(overview!.consumedKcal, 402);
      expect(overview.consumedProteinG, closeTo(37.0, 0.01));
      expect(overview.waterMl, 500);

      // Update diary entry quantity -> updates Hub live
      await diaryRepo.updateEntry(
        userId,
        foodEntry.id,
        const UpdateDiaryEntryInput(quantityG: 60),
      );
      for (var i = 0; i < 20; i++) {
        overview = container.read(hubOverviewStreamProvider).valueOrNull;
        if (overview != null && overview.consumedKcal == 516) {
          break;
        }
        await Future<void>.delayed(const Duration(milliseconds: 15));
      }
      expect(overview!.consumedKcal, 516);

      // Validation errors
      await expectLater(
        waterRepo.addQuickStep(
          userId: userId,
          diaryDateIso: dateIso,
          stepMl: 50,
        ),
        throwsA(isA<DomainValidationFailure>()),
      );
      await expectLater(
        waterRepo.addCustomWater(
          userId: userId,
          diaryDateIso: dateIso,
          amountMl: 2500,
        ),
        throwsA(isA<DomainValidationFailure>()),
      );

      // Delete recipe soft-deletes parent + child ingredients
      await recipesRepo.deleteRecipe(userId, updatedRecipe.id);
      expect(await recipesRepo.watchRecipes(userId).first, isEmpty);
    },
  );

  test(
    'SyncEntityApplier syncs recipe ingredient soft-deletes, diary_entry, and water_log tombstones accurately',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final outbox = OutboxManager(db);
      final applier = SyncEntityApplier(db, outbox);
      final ts = DateTime.utc(2026, 12, 2, 15, 0, 0, 0).millisecondsSinceEpoch;

      const foodId = '01937e50-0000-7000-8000-000000004001';
      const recipeId = '01937e50-0000-7000-8000-000000004002';
      const ing1 = '01937e50-0000-7000-8000-000000004003';
      const ing2 = '01937e50-0000-7000-8000-000000004004';
      const diaryId = '01937e50-0000-7000-8000-000000004005';
      const waterId = '01937e50-0000-7000-8000-000000004006';

      await db.into(db.localFoods).insert(
            LocalFoodsCompanion.insert(
              id: foodId,
              name: 'Huevo',
              source: 'system',
              kcal: 155,
              proteinG: 13,
              carbsG: 1.1,
              fatsG: 11,
              createdAtMs: ts,
              updatedAtMs: ts,
            ),
          );

      // Apply pulled recipe with 2 ingredients
      await applier.applyPulledChange(
        SyncChangeRecordDto(
          entityType: SyncEntityTypes.recipe,
          entityId: recipeId,
          version: 1,
          updatedAt: '2026-12-02T15:00:00.000Z',
          updatedAtMs: ts,
          deletedAtMs: null,
          isDeleted: false,
          data: <String, Object?>{
            'id': recipeId,
            'name': 'Tortilla',
            'servings_yield': 1.0,
            'ingredients': <Map<String, Object?>>[
              <String, Object?>{
                'id': ing1,
                'food_id': foodId,
                'amount_g': 120.0,
                'position': 0,
              },
              <String, Object?>{
                'id': ing2,
                'food_id': foodId,
                'amount_g': 60.0,
                'position': 1,
              },
            ],
          },
        ),
        userId: userId,
      );

      // Update pulled recipe removing ing2 -> ing2 soft-deleted, NOT physically deleted
      await applier.applyPulledChange(
        SyncChangeRecordDto(
          entityType: SyncEntityTypes.recipe,
          entityId: recipeId,
          version: 2,
          updatedAt: '2026-12-02T15:00:05.000Z',
          updatedAtMs: ts + 5000,
          deletedAtMs: null,
          isDeleted: false,
          data: <String, Object?>{
            'id': recipeId,
            'name': 'Tortilla light',
            'servings_yield': 1.0,
            'ingredients': <Map<String, Object?>>[
              <String, Object?>{
                'id': ing1,
                'food_id': foodId,
                'amount_g': 120.0,
                'position': 0,
              },
            ],
          },
        ),
        userId: userId,
      );

      final ings = await db.select(db.localRecipeIngredients).get();
      expect(ings, hasLength(2));
      expect(
        ings.firstWhere((LocalRecipeIngredient r) => r.id == ing2).deletedAtMs,
        ts + 5000,
      );
      expect(
        ings.firstWhere((LocalRecipeIngredient r) => r.id == ing1).deletedAtMs,
        isNull,
      );

      // Tombstone on recipe cascades soft-delete to remaining active ingredients
      await applier.applyPulledChange(
        SyncChangeRecordDto(
          entityType: SyncEntityTypes.recipe,
          entityId: recipeId,
          version: 3,
          updatedAt: '2026-12-02T15:00:10.000Z',
          updatedAtMs: ts + 10000,
          deletedAtMs: ts + 10000,
          isDeleted: true,
        ),
        userId: userId,
      );
      final activeIngs = await (db.select(db.localRecipeIngredients)
            ..where(($LocalRecipeIngredientsTable t) => t.deletedAtMs.isNull()))
          .get();
      expect(activeIngs, isEmpty);

      // Pull diary_entry & water_log
      await applier.applyPulledChange(
        SyncChangeRecordDto(
          entityType: SyncEntityTypes.diaryEntry,
          entityId: diaryId,
          version: 1,
          updatedAt: '2026-12-02T15:00:10.000Z',
          updatedAtMs: ts + 10000,
          deletedAtMs: null,
          isDeleted: false,
          data: <String, Object?>{
            'diary_date': dateIso,
            'meal_slot_id': slotId,
            'food_id': foodId,
            'item_name_snapshot': 'Huevo',
            'quantity_g': 120.0,
            'kcal': 186.0,
            'protein_g': 15.6,
            'carbs_g': 1.32,
            'fats_g': 13.2,
          },
        ),
        userId: userId,
      );
      await applier.applyPulledChange(
        SyncChangeRecordDto(
          entityType: SyncEntityTypes.waterLog,
          entityId: waterId,
          version: 1,
          updatedAt: '2026-12-02T15:00:10.000Z',
          updatedAtMs: ts + 10000,
          deletedAtMs: null,
          isDeleted: false,
          data: <String, Object?>{
            'diary_date': dateIso,
            'amount_ml': 330,
            'step_used_ml': 330,
          },
        ),
        userId: userId,
      );

      expect(await db.select(db.localDiaryEntries).get(), hasLength(1));
      expect(await db.select(db.localWaterLogs).get(), hasLength(1));
    },
  );
}
