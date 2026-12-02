import 'package:drift/drift.dart';
import 'package:iron_mobile/core/database/app_database.dart';
import 'package:iron_mobile/core/sync/outbox_manager.dart';
import 'package:iron_mobile/core/sync/sync_constants.dart';
import 'package:iron_mobile/core/time/iron_clock.dart';
import 'package:iron_mobile/features/nutrition/data/food_json_mapper.dart';
import 'package:iron_mobile/features/nutrition/data/recipes_repository.dart';
import 'package:iron_mobile/features/nutrition/domain/entities/nutrition_entities.dart';
import 'package:iron_mobile/features/nutrition/domain/usecases/food_scaling_engine.dart';
import 'package:iron_mobile/features/nutrition/domain/usecases/recipe_nutrition_aggregator.dart';
import 'package:iron_mobile/features/users/domain/entities/user_entities.dart';
import 'package:uuid/uuid.dart';

/// Input for logging a [Food] into a meal slot on a calendar date.
final class LogDiaryFoodInput {
  const LogDiaryFoodInput({
    this.id,
    required this.diaryDateIso,
    required this.mealSlotId,
    required this.foodId,
    required this.quantityG,
    this.servingsCount,
  });

  final String? id;
  final String diaryDateIso;
  final String mealSlotId;
  final String foodId;
  final double quantityG;
  final double? servingsCount;
}

/// Input for logging a [Recipe] into a meal slot on a calendar date.
final class LogDiaryRecipeInput {
  const LogDiaryRecipeInput({
    this.id,
    required this.diaryDateIso,
    required this.mealSlotId,
    required this.recipeId,
    this.quantityG,
    this.servingsCount,
  });

  final String? id;
  final String diaryDateIso;
  final String mealSlotId;
  final String recipeId;
  final double? quantityG;
  final double? servingsCount;
}

/// Input for updating an existing diary entry's quantity, servings, date, or meal slot.
final class UpdateDiaryEntryInput {
  const UpdateDiaryEntryInput({
    this.diaryDateIso,
    this.mealSlotId,
    this.quantityG,
    this.servingsCount,
    this.clearServingsCount = false,
  });

  final String? diaryDateIso;
  final String? mealSlotId;
  final double? quantityG;
  final double? servingsCount;
  final bool clearServingsCount;
}

/// Offline-first Drift repository for nutrition diary entries (`food` and `recipe`).
final class DiaryRepository {
  DiaryRepository({
    required AppDatabase db,
    required OutboxManager outbox,
    required RecipesRepository recipesRepository,
    required IronClock clock,
    Uuid uuid = const Uuid(),
  })  : _db = db,
        _outbox = outbox,
        _recipesRepository = recipesRepository,
        _clock = clock,
        _uuid = uuid;

  final AppDatabase _db;
  final OutboxManager _outbox;
  final RecipesRepository _recipesRepository;
  final IronClock _clock;
  final Uuid _uuid;

  /// Reactive Drift stream of active diary entries for [diaryDateIso] (optionally filtered by [mealSlotId]).
  Stream<List<DiaryEntry>> watchEntriesForDate(
    String userId,
    String diaryDateIso, {
    String? mealSlotId,
  }) {
    final normalizedDate = validateNutritionIsoDate(diaryDateIso, field: 'date');

    final queryStmt =
        _db.select(_db.localDiaryEntries).join(<Join<HasResultSet, dynamic>>[
      leftOuterJoin(
        _db.localFoods,
        _db.localFoods.id.equalsExp(_db.localDiaryEntries.foodId),
      ),
    ])
      ..where(
        _db.localDiaryEntries.userId.equals(userId) &
            _db.localDiaryEntries.diaryDateIso.equals(normalizedDate) &
            _db.localDiaryEntries.deletedAtMs.isNull() &
            (mealSlotId != null && mealSlotId.isNotEmpty
                ? _db.localDiaryEntries.mealSlotId.equals(mealSlotId)
                : const Constant<bool>(true)),
      )
      ..orderBy(<OrderingTerm>[
        OrderingTerm.asc(_db.localDiaryEntries.createdAtMs),
        OrderingTerm.asc(_db.localDiaryEntries.id),
      ]);

    return queryStmt.watch().map((List<TypedResult> rows) {
      return rows.map((TypedResult row) {
        final entryRow = row.readTable(_db.localDiaryEntries);
        final foodRow = row.readTableOrNull(_db.localFoods);
        var micros = const Micronutrients.empty();
        if (foodRow != null && foodRow.baseAmountG > 0) {
          final food = foodFromLocalRow(foodRow);
          micros = FoodScalingEngine.scaleMicronutrients(
            food.micronutrients,
            entryRow.quantityG / food.baseAmountG,
          );
        }
        return _mapRow(entryRow, micronutrients: micros);
      }).toList(growable: false);
    });
  }

  /// Logs a food entry atomically into Drift + `sync_outbox`.
  Future<DiaryEntry> logFoodEntry(
    String userId,
    LogDiaryFoodInput input,
  ) async {
    final normalizedDate = validateNutritionIsoDate(input.diaryDateIso);
    _validatePositiveQuantity(input.quantityG, 'quantity_g', max: 100000);
    final cleanServings = _validateOptionalServings(input.servingsCount);

    final entryId = (input.id != null && input.id!.trim().isNotEmpty)
        ? input.id!.trim()
        : _uuid.v7();
    final nowMs = _clock.nowUtcMs();

    return _db.transaction(() async {
      await _verifyMealSlotOwnership(userId, input.mealSlotId);

      final foodRow = await (_db.select(_db.localFoods)
            ..where(
              ($LocalFoodsTable t) =>
                  t.id.equals(input.foodId) & t.deletedAtMs.isNull(),
            ))
          .getSingleOrNull();
      if (foodRow == null) {
        throw const DomainValidationFailure(
          field: 'food_id',
          message: 'Referenced food was not found.',
        );
      }
      if (foodRow.ownerUserId != null && foodRow.ownerUserId != userId) {
        throw const DomainValidationFailure(
          field: 'food_id',
          message: 'Food belongs to another user.',
        );
      }

      final food = foodFromLocalRow(foodRow);
      final scaled = FoodScalingEngine.scaleByAmount(food, input.quantityG);
      final dependsOnId = food.ownerUserId == userId ? food.id : null;

      await _db.into(_db.localDiaryEntries).insert(
            LocalDiaryEntriesCompanion.insert(
              id: entryId,
              userId: userId,
              diaryDateIso: normalizedDate,
              mealSlotId: input.mealSlotId,
              foodId: Value<String?>(food.id),
              recipeId: const Value<String?>(null),
              itemNameSnapshot: food.name,
              quantityG: scaled.quantityG,
              servingsCount: Value<double?>(cleanServings),
              kcal: scaled.kcal,
              proteinG: scaled.proteinG,
              carbsG: scaled.carbsG,
              fatsG: scaled.fatsG,
              createdAtMs: nowMs,
              updatedAtMs: nowMs,
            ),
          );

      await _outbox.enqueueUpsert(
        entityType: SyncEntityTypes.diaryEntry,
        entityId: entryId,
        dependsOnEntityId: dependsOnId,
        payload: _buildSyncPayload(
          diaryDateIso: normalizedDate,
          mealSlotId: input.mealSlotId,
          foodId: food.id,
          recipeId: null,
          itemNameSnapshot: food.name,
          quantityG: scaled.quantityG,
          servingsCount: cleanServings,
          kcal: scaled.kcal,
          proteinG: scaled.proteinG,
          carbsG: scaled.carbsG,
          fatsG: scaled.fatsG,
          createdAtMs: nowMs,
        ),
        baseVersion: 0,
        clientUpdatedAtMs: nowMs,
      );

      final saved = await (_db.select(_db.localDiaryEntries)
            ..where(($LocalDiaryEntriesTable t) => t.id.equals(entryId)))
          .getSingle();
      return _mapRow(saved, micronutrients: scaled.micronutrients);
    });
  }

  /// Logs a composite recipe entry atomically into Drift + `sync_outbox`.
  Future<DiaryEntry> logRecipeEntry(
    String userId,
    LogDiaryRecipeInput input,
  ) async {
    final normalizedDate = validateNutritionIsoDate(input.diaryDateIso);
    final cleanServings = _validateOptionalServings(input.servingsCount);

    final recipe = await _recipesRepository.getRecipeById(userId, input.recipeId);
    if (recipe == null) {
      throw const DomainValidationFailure(
        field: 'recipe_id',
        message: 'Referenced recipe was not found.',
      );
    }

    final breakdown = RecipeNutritionAggregator.aggregate(recipe);
    final resolvedQtyG = input.quantityG ??
        ((cleanServings ?? 1.0) *
            (breakdown.weightPerServingG > 0
                ? breakdown.weightPerServingG
                : 100.0));
    _validatePositiveQuantity(resolvedQtyG, 'quantity_g', max: 100000);

    final factor = RecipeNutritionAggregator.resolveRecipeEntryFactor(
      breakdown,
      quantityG: resolvedQtyG,
      servingsCount: cleanServings,
    );
    final kcal = roundNutrition2(breakdown.perServing.kcal * factor);
    final proteinG = roundNutrition3(breakdown.perServing.proteinG * factor);
    final carbsG = roundNutrition3(breakdown.perServing.carbsG * factor);
    final fatsG = roundNutrition3(breakdown.perServing.fatsG * factor);
    final micros = FoodScalingEngine.scaleMicronutrients(
      breakdown.perServing.micronutrients,
      factor,
    );
    final qtyG = roundNutrition3(resolvedQtyG);

    final entryId = (input.id != null && input.id!.trim().isNotEmpty)
        ? input.id!.trim()
        : _uuid.v7();
    final nowMs = _clock.nowUtcMs();

    return _db.transaction(() async {
      await _verifyMealSlotOwnership(userId, input.mealSlotId);

      await _db.into(_db.localDiaryEntries).insert(
            LocalDiaryEntriesCompanion.insert(
              id: entryId,
              userId: userId,
              diaryDateIso: normalizedDate,
              mealSlotId: input.mealSlotId,
              foodId: const Value<String?>(null),
              recipeId: Value<String?>(recipe.id),
              itemNameSnapshot: recipe.name,
              quantityG: qtyG,
              servingsCount: Value<double?>(cleanServings),
              kcal: kcal,
              proteinG: proteinG,
              carbsG: carbsG,
              fatsG: fatsG,
              createdAtMs: nowMs,
              updatedAtMs: nowMs,
            ),
          );

      await _outbox.enqueueUpsert(
        entityType: SyncEntityTypes.diaryEntry,
        entityId: entryId,
        dependsOnEntityId: recipe.id,
        payload: _buildSyncPayload(
          diaryDateIso: normalizedDate,
          mealSlotId: input.mealSlotId,
          foodId: null,
          recipeId: recipe.id,
          itemNameSnapshot: recipe.name,
          quantityG: qtyG,
          servingsCount: cleanServings,
          kcal: kcal,
          proteinG: proteinG,
          carbsG: carbsG,
          fatsG: fatsG,
          createdAtMs: nowMs,
        ),
        baseVersion: 0,
        clientUpdatedAtMs: nowMs,
      );

      final saved = await (_db.select(_db.localDiaryEntries)
            ..where(($LocalDiaryEntriesTable t) => t.id.equals(entryId)))
          .getSingle();
      return _mapRow(saved, micronutrients: micros);
    });
  }

  /// Updates an owned diary entry, recomputing snapshot and macros deterministically.
  Future<DiaryEntry> updateEntry(
    String userId,
    String entryId,
    UpdateDiaryEntryInput input,
  ) async {
    final nowMs = _clock.nowUtcMs();

    final existing = await (_db.select(_db.localDiaryEntries)
          ..where(
            ($LocalDiaryEntriesTable t) =>
                t.id.equals(entryId) &
                t.userId.equals(userId) &
                t.deletedAtMs.isNull(),
          ))
        .getSingleOrNull();
    if (existing == null) {
      throw const DomainValidationFailure(
        field: 'entryId',
        message: 'Diary entry not found.',
      );
    }

    final nextDate = input.diaryDateIso != null
        ? validateNutritionIsoDate(input.diaryDateIso!)
        : existing.diaryDateIso;
    final nextSlotId = input.mealSlotId ?? existing.mealSlotId;
    final nextQty = input.quantityG ?? existing.quantityG;
    _validatePositiveQuantity(nextQty, 'quantity_g', max: 100000);

    final double? nextServings;
    if (input.clearServingsCount) {
      nextServings = null;
    } else if (input.servingsCount != null) {
      nextServings = _validateOptionalServings(input.servingsCount);
    } else {
      nextServings = existing.servingsCount;
    }

    String nextName = existing.itemNameSnapshot;
    double nextKcal = existing.kcal;
    double nextPro = existing.proteinG;
    double nextCarbs = existing.carbsG;
    double nextFats = existing.fatsG;
    var nextMicros = const Micronutrients.empty();
    String? dependsOnId;

    if (existing.foodId != null) {
      final foodRow = await (_db.select(_db.localFoods)
            ..where(($LocalFoodsTable t) => t.id.equals(existing.foodId!)))
          .getSingleOrNull();
      if (foodRow != null) {
        final food = foodFromLocalRow(foodRow);
        final scaled = FoodScalingEngine.scaleByAmount(food, nextQty);
        nextName = food.name;
        nextKcal = scaled.kcal;
        nextPro = scaled.proteinG;
        nextCarbs = scaled.carbsG;
        nextFats = scaled.fatsG;
        nextMicros = scaled.micronutrients;
        if (food.ownerUserId == userId) {
          dependsOnId = food.id;
        }
      } else if (existing.quantityG > 0) {
        final ratio = nextQty / existing.quantityG;
        nextKcal = roundNutrition2(existing.kcal * ratio);
        nextPro = roundNutrition3(existing.proteinG * ratio);
        nextCarbs = roundNutrition3(existing.carbsG * ratio);
        nextFats = roundNutrition3(existing.fatsG * ratio);
      }
    } else if (existing.recipeId != null) {
      dependsOnId = existing.recipeId;
      final recipe =
          await _recipesRepository.getRecipeById(userId, existing.recipeId!);
      if (recipe != null) {
        final breakdown = RecipeNutritionAggregator.aggregate(recipe);
        final factor = RecipeNutritionAggregator.resolveRecipeEntryFactor(
          breakdown,
          quantityG: nextQty,
          servingsCount: nextServings,
        );
        nextName = recipe.name;
        nextKcal = roundNutrition2(breakdown.perServing.kcal * factor);
        nextPro = roundNutrition3(breakdown.perServing.proteinG * factor);
        nextCarbs = roundNutrition3(breakdown.perServing.carbsG * factor);
        nextFats = roundNutrition3(breakdown.perServing.fatsG * factor);
        nextMicros = FoodScalingEngine.scaleMicronutrients(
          breakdown.perServing.micronutrients,
          factor,
        );
      } else if (existing.quantityG > 0) {
        final ratio = nextQty / existing.quantityG;
        nextKcal = roundNutrition2(existing.kcal * ratio);
        nextPro = roundNutrition3(existing.proteinG * ratio);
        nextCarbs = roundNutrition3(existing.carbsG * ratio);
        nextFats = roundNutrition3(existing.fatsG * ratio);
      }
    }

    final cleanQty = roundNutrition3(nextQty);

    return _db.transaction(() async {
      await _verifyMealSlotOwnership(userId, nextSlotId);

      await (_db.update(_db.localDiaryEntries)
            ..where(
              ($LocalDiaryEntriesTable t) =>
                  t.id.equals(entryId) & t.userId.equals(userId),
            ))
          .write(
        LocalDiaryEntriesCompanion(
          diaryDateIso: Value<String>(nextDate),
          mealSlotId: Value<String>(nextSlotId),
          itemNameSnapshot: Value<String>(nextName),
          quantityG: Value<double>(cleanQty),
          servingsCount: Value<double?>(nextServings),
          kcal: Value<double>(nextKcal),
          proteinG: Value<double>(nextPro),
          carbsG: Value<double>(nextCarbs),
          fatsG: Value<double>(nextFats),
          version: Value<int>(existing.version + 1),
          updatedAtMs: Value<int>(nowMs),
        ),
      );

      await _outbox.enqueueUpsert(
        entityType: SyncEntityTypes.diaryEntry,
        entityId: entryId,
        dependsOnEntityId: dependsOnId,
        payload: _buildSyncPayload(
          diaryDateIso: nextDate,
          mealSlotId: nextSlotId,
          foodId: existing.foodId,
          recipeId: existing.recipeId,
          itemNameSnapshot: nextName,
          quantityG: cleanQty,
          servingsCount: nextServings,
          kcal: nextKcal,
          proteinG: nextPro,
          carbsG: nextCarbs,
          fatsG: nextFats,
          createdAtMs: existing.createdAtMs,
        ),
        baseVersion: existing.version,
        clientUpdatedAtMs: nowMs,
      );

      final saved = await (_db.select(_db.localDiaryEntries)
            ..where(($LocalDiaryEntriesTable t) => t.id.equals(entryId)))
          .getSingle();
      return _mapRow(saved, micronutrients: nextMicros);
    });
  }

  /// Soft-deletes a diary entry atomically in Drift + `sync_outbox`.
  Future<void> deleteEntry(String userId, String entryId) async {
    final nowMs = _clock.nowUtcMs();

    await _db.transaction(() async {
      final existing = await (_db.select(_db.localDiaryEntries)
            ..where(
              ($LocalDiaryEntriesTable t) =>
                  t.id.equals(entryId) &
                  t.userId.equals(userId) &
                  t.deletedAtMs.isNull(),
            ))
          .getSingleOrNull();
      if (existing == null) {
        throw const DomainValidationFailure(
          field: 'entryId',
          message: 'Diary entry not found.',
        );
      }

      await (_db.update(_db.localDiaryEntries)
            ..where(
              ($LocalDiaryEntriesTable t) =>
                  t.id.equals(entryId) & t.userId.equals(userId),
            ))
          .write(
        LocalDiaryEntriesCompanion(
          deletedAtMs: Value<int?>(nowMs),
          updatedAtMs: Value<int>(nowMs),
          version: Value<int>(existing.version + 1),
        ),
      );

      await _outbox.enqueueDelete(
        entityType: SyncEntityTypes.diaryEntry,
        entityId: entryId,
        baseVersion: existing.version,
        clientUpdatedAtMs: nowMs,
      );
    });
  }

  Future<void> _verifyMealSlotOwnership(
    String userId,
    String mealSlotId,
  ) async {
    final slot = await (_db.select(_db.localUserMealSlots)
          ..where(
            ($LocalUserMealSlotsTable t) =>
                t.id.equals(mealSlotId) &
                t.userId.equals(userId) &
                t.deletedAtMs.isNull(),
          ))
        .getSingleOrNull();
    if (slot == null) {
      throw const DomainValidationFailure(
        field: 'meal_slot_id',
        message: 'Meal slot not found for active user.',
      );
    }
  }

  void _validatePositiveQuantity(
    double v,
    String field, {
    required double max,
  }) {
    if (v.isNaN || v.isInfinite || v <= 0 || v > max) {
      throw DomainValidationFailure(
        field: field,
        message: '$field must be > 0 and <= $max.',
      );
    }
  }

  double? _validateOptionalServings(double? servingsCount) {
    if (servingsCount == null) {
      return null;
    }
    _validatePositiveQuantity(servingsCount, 'servings_count', max: 1000);
    return roundNutrition2(servingsCount);
  }

  Map<String, Object?> _buildSyncPayload({
    required String diaryDateIso,
    required String mealSlotId,
    required String? foodId,
    required String? recipeId,
    required String itemNameSnapshot,
    required double quantityG,
    required double? servingsCount,
    required double kcal,
    required double proteinG,
    required double carbsG,
    required double fatsG,
    required int createdAtMs,
  }) {
    return <String, Object?>{
      'diary_date': diaryDateIso,
      'meal_slot_id': mealSlotId,
      'food_id': foodId,
      'recipe_id': recipeId,
      'item_name_snapshot': itemNameSnapshot,
      'quantity_g': quantityG,
      'servings_count': servingsCount,
      'kcal': kcal,
      'protein_g': proteinG,
      'carbs_g': carbsG,
      'fats_g': fatsG,
      'created_at_ms': createdAtMs,
    };
  }

  DiaryEntry _mapRow(
    LocalDiaryEntry row, {
    Micronutrients micronutrients = const Micronutrients.empty(),
  }) {
    return DiaryEntry(
      id: row.id,
      userId: row.userId,
      diaryDateIso: row.diaryDateIso,
      mealSlotId: row.mealSlotId,
      foodId: row.foodId,
      recipeId: row.recipeId,
      itemNameSnapshot: row.itemNameSnapshot,
      quantityG: row.quantityG,
      servingsCount: row.servingsCount,
      kcal: row.kcal,
      proteinG: row.proteinG,
      carbsG: row.carbsG,
      fatsG: row.fatsG,
      micronutrients: micronutrients,
      version: row.version,
      createdAtMs: row.createdAtMs,
      updatedAtMs: row.updatedAtMs,
      deletedAtMs: row.deletedAtMs,
    );
  }
}
