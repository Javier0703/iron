import 'package:drift/drift.dart';
import 'package:iron_mobile/core/database/app_database.dart';
import 'package:iron_mobile/core/sync/outbox_manager.dart';
import 'package:iron_mobile/core/sync/sync_constants.dart';
import 'package:iron_mobile/core/time/iron_clock.dart';
import 'package:iron_mobile/features/nutrition/data/food_json_mapper.dart';
import 'package:iron_mobile/features/nutrition/domain/entities/nutrition_entities.dart';
import 'package:iron_mobile/features/users/domain/entities/user_entities.dart';
import 'package:uuid/uuid.dart';

/// Draft ingredient item for creating or replacing a composite recipe.
final class RecipeIngredientDraft {
  const RecipeIngredientDraft({
    this.id,
    required this.foodId,
    required this.amountG,
    this.position,
  });

  final String? id;
  final String foodId;
  final double amountG;
  final int? position;
}

/// Input for creating or replacing a composite recipe with ingredients in SI grams.
final class UpsertRecipeInput {
  const UpsertRecipeInput({
    this.id,
    required this.name,
    this.servingsYield = 1.0,
    required this.ingredients,
  });

  final String? id;
  final String name;
  final double servingsYield;
  final List<RecipeIngredientDraft> ingredients;
}

/// Offline-first transactional Drift repository for composite recipes and their ingredients.
final class RecipesRepository {
  RecipesRepository({
    required AppDatabase db,
    required OutboxManager outbox,
    required IronClock clock,
    Uuid uuid = const Uuid(),
  })  : _db = db,
        _outbox = outbox,
        _clock = clock,
        _uuid = uuid;

  final AppDatabase _db;
  final OutboxManager _outbox;
  final IronClock _clock;
  final Uuid _uuid;

  /// Reactive Drift stream of active recipes owned by [userId] joined with active ingredients and foods.
  Stream<List<Recipe>> watchRecipes(String userId, {String? query}) {
    final normalizedQuery = normalizeNutritionSearchText(query ?? '');

    final queryStmt =
        _db.select(_db.localRecipes).join(<Join<HasResultSet, dynamic>>[
      leftOuterJoin(
        _db.localRecipeIngredients,
        _db.localRecipeIngredients.recipeId.equalsExp(_db.localRecipes.id) &
            _db.localRecipeIngredients.deletedAtMs.isNull(),
      ),
      leftOuterJoin(
        _db.localFoods,
        _db.localFoods.id.equalsExp(_db.localRecipeIngredients.foodId),
      ),
    ])
      ..where(
        _db.localRecipes.userId.equals(userId) &
            _db.localRecipes.deletedAtMs.isNull(),
      )
      ..orderBy(<OrderingTerm>[
        OrderingTerm.desc(_db.localRecipes.updatedAtMs),
        OrderingTerm.asc(_db.localRecipeIngredients.position),
      ]);

    return queryStmt.watch().map((List<TypedResult> rows) {
      final grouped = _assembleRecipes(rows);
      if (normalizedQuery.isEmpty) {
        return grouped;
      }
      return grouped.where((Recipe recipe) {
        if (normalizeNutritionSearchText(recipe.name).contains(normalizedQuery)) {
          return true;
        }
        return recipe.ingredients.any(
          (RecipeIngredient ing) =>
              normalizeNutritionSearchText(ing.foodName)
                  .contains(normalizedQuery),
        );
      }).toList(growable: false);
    });
  }

  JoinedSelectStatement<HasResultSet, dynamic> _recipeByIdQuery(
    String userId,
    String recipeId,
  ) {
    return _db.select(_db.localRecipes).join(<Join<HasResultSet, dynamic>>[
      leftOuterJoin(
        _db.localRecipeIngredients,
        _db.localRecipeIngredients.recipeId.equalsExp(_db.localRecipes.id) &
            _db.localRecipeIngredients.deletedAtMs.isNull(),
      ),
      leftOuterJoin(
        _db.localFoods,
        _db.localFoods.id.equalsExp(_db.localRecipeIngredients.foodId),
      ),
    ])
      ..where(
        _db.localRecipes.id.equals(recipeId) &
            _db.localRecipes.userId.equals(userId) &
            _db.localRecipes.deletedAtMs.isNull(),
      )
      ..orderBy(<OrderingTerm>[
        OrderingTerm.asc(_db.localRecipeIngredients.position),
      ]);
  }

  /// Reactive Drift stream of a single active recipe owned by [userId].
  Stream<Recipe?> watchRecipeById(String userId, String recipeId) {
    return _recipeByIdQuery(userId, recipeId)
        .watch()
        .map((List<TypedResult> rows) {
      final recipes = _assembleRecipes(rows);
      return recipes.isEmpty ? null : recipes.first;
    });
  }

  /// One-shot Drift read of an active recipe owned by [userId].
  Future<Recipe?> getRecipeById(String userId, String recipeId) async {
    final rows = await _recipeByIdQuery(userId, recipeId).get();
    final recipes = _assembleRecipes(rows);
    return recipes.isEmpty ? null : recipes.first;
  }

  /// Atomically creates a recipe and its child ingredients in Drift + `sync_outbox`
  /// respecting parent -> child FK ordering.
  Future<Recipe> createRecipe(String userId, UpsertRecipeInput input) async {
    final cleaned = _validateInput(input);
    final recipeId = (input.id != null && input.id!.trim().isNotEmpty)
        ? input.id!.trim()
        : _uuid.v7();
    final nowMs = _clock.nowUtcMs();

    await _db.transaction(() async {
      final dependsOnFoodId = await _verifyFoodsAndResolveDependency(
        userId: userId,
        ingredients: cleaned.ingredients,
      );

      await _db.into(_db.localRecipes).insert(
            LocalRecipesCompanion.insert(
              id: recipeId,
              userId: userId,
              name: cleaned.name,
              servingsYield: Value<double>(cleaned.servingsYield),
              createdAtMs: nowMs,
              updatedAtMs: nowMs,
            ),
          );

      for (final ing in cleaned.ingredients) {
        await _db.into(_db.localRecipeIngredients).insert(
              LocalRecipeIngredientsCompanion.insert(
                id: ing.id,
                recipeId: recipeId,
                foodId: ing.foodId,
                amountG: ing.amountG,
                position: Value<int>(ing.position),
                createdAtMs: nowMs,
                updatedAtMs: nowMs,
              ),
            );
      }

      await _outbox.enqueueUpsert(
        entityType: SyncEntityTypes.recipe,
        entityId: recipeId,
        dependsOnEntityId: dependsOnFoodId,
        payload: _buildSyncPayload(cleaned, createdAtMs: nowMs),
        baseVersion: 0,
        clientUpdatedAtMs: nowMs,
      );
    });

    final saved = await getRecipeById(userId, recipeId);
    if (saved == null) {
      throw StateError('Failed to reload newly created recipe $recipeId.');
    }
    return saved;
  }

  /// Atomically updates recipe metadata and replaces active ingredients using soft-delete
  /// for removed ingredients (zero physical DELETEs on business tables).
  Future<Recipe> updateRecipe(
    String userId,
    String recipeId,
    UpsertRecipeInput input,
  ) async {
    final cleaned = _validateInput(input);
    final nowMs = _clock.nowUtcMs();

    await _db.transaction(() async {
      final existing = await (_db.select(_db.localRecipes)
            ..where(
              ($LocalRecipesTable t) =>
                  t.id.equals(recipeId) &
                  t.userId.equals(userId) &
                  t.deletedAtMs.isNull(),
            ))
          .getSingleOrNull();
      if (existing == null) {
        throw const DomainValidationFailure(
          field: 'recipeId',
          message: 'Recipe not found.',
        );
      }

      final dependsOnFoodId = await _verifyFoodsAndResolveDependency(
        userId: userId,
        ingredients: cleaned.ingredients,
      );

      final nextVersion = existing.version + 1;
      await (_db.update(_db.localRecipes)
            ..where(
              ($LocalRecipesTable t) =>
                  t.id.equals(recipeId) & t.userId.equals(userId),
            ))
          .write(
        LocalRecipesCompanion(
          name: Value<String>(cleaned.name),
          servingsYield: Value<double>(cleaned.servingsYield),
          version: Value<int>(nextVersion),
          updatedAtMs: Value<int>(nowMs),
        ),
      );

      final incomingIds = cleaned.ingredients
          .map((_NormalizedRecipeIngredient e) => e.id)
          .toSet();

      // Soft-delete removed ingredients cleanly (never physical DELETE).
      await (_db.update(_db.localRecipeIngredients)
            ..where(
              ($LocalRecipeIngredientsTable t) =>
                  t.recipeId.equals(recipeId) &
                  t.deletedAtMs.isNull() &
                  t.id.isNotIn(incomingIds),
            ))
          .write(
        LocalRecipeIngredientsCompanion(
          deletedAtMs: Value<int?>(nowMs),
          updatedAtMs: Value<int>(nowMs),
          version: Value<int>(nextVersion),
        ),
      );

      final existingIngredients = await (_db.select(_db.localRecipeIngredients)
            ..where(
              ($LocalRecipeIngredientsTable t) => t.recipeId.equals(recipeId),
            ))
          .get();
      final existingIngById = <String, LocalRecipeIngredient>{
        for (final row in existingIngredients) row.id: row,
      };

      for (final ing in cleaned.ingredients) {
        final prev = existingIngById[ing.id];
        await _db.into(_db.localRecipeIngredients).insertOnConflictUpdate(
              LocalRecipeIngredientsCompanion(
                id: Value<String>(ing.id),
                recipeId: Value<String>(recipeId),
                foodId: Value<String>(ing.foodId),
                amountG: Value<double>(ing.amountG),
                position: Value<int>(ing.position),
                version: Value<int>(prev != null ? prev.version + 1 : 1),
                createdAtMs: Value<int>(prev?.createdAtMs ?? nowMs),
                updatedAtMs: Value<int>(nowMs),
                deletedAtMs: const Value<int?>(null),
              ),
            );
      }

      await _outbox.enqueueUpsert(
        entityType: SyncEntityTypes.recipe,
        entityId: recipeId,
        dependsOnEntityId: dependsOnFoodId,
        payload: _buildSyncPayload(cleaned, createdAtMs: existing.createdAtMs),
        baseVersion: existing.version,
        clientUpdatedAtMs: nowMs,
      );
    });

    final saved = await getRecipeById(userId, recipeId);
    if (saved == null) {
      throw StateError('Failed to reload updated recipe $recipeId.');
    }
    return saved;
  }

  /// Soft-deletes a recipe and its active ingredients atomically in Drift + `sync_outbox`.
  Future<void> deleteRecipe(String userId, String recipeId) async {
    final nowMs = _clock.nowUtcMs();

    await _db.transaction(() async {
      final existing = await (_db.select(_db.localRecipes)
            ..where(
              ($LocalRecipesTable t) =>
                  t.id.equals(recipeId) &
                  t.userId.equals(userId) &
                  t.deletedAtMs.isNull(),
            ))
          .getSingleOrNull();
      if (existing == null) {
        throw const DomainValidationFailure(
          field: 'recipeId',
          message: 'Recipe not found.',
        );
      }

      final nextVersion = existing.version + 1;
      await (_db.update(_db.localRecipes)
            ..where(
              ($LocalRecipesTable t) =>
                  t.id.equals(recipeId) & t.userId.equals(userId),
            ))
          .write(
        LocalRecipesCompanion(
          deletedAtMs: Value<int?>(nowMs),
          updatedAtMs: Value<int>(nowMs),
          version: Value<int>(nextVersion),
        ),
      );

      await (_db.update(_db.localRecipeIngredients)
            ..where(
              ($LocalRecipeIngredientsTable t) =>
                  t.recipeId.equals(recipeId) & t.deletedAtMs.isNull(),
            ))
          .write(
        LocalRecipeIngredientsCompanion(
          deletedAtMs: Value<int?>(nowMs),
          updatedAtMs: Value<int>(nowMs),
          version: Value<int>(nextVersion),
        ),
      );

      await _outbox.enqueueDelete(
        entityType: SyncEntityTypes.recipe,
        entityId: recipeId,
        baseVersion: existing.version,
        clientUpdatedAtMs: nowMs,
      );
    });
  }

  Future<String?> _verifyFoodsAndResolveDependency({
    required String userId,
    required List<_NormalizedRecipeIngredient> ingredients,
  }) async {
    final foodIds = ingredients
        .map((_NormalizedRecipeIngredient e) => e.foodId)
        .toSet()
        .toList(growable: false);

    final rows = await (_db.select(_db.localFoods)
          ..where(
            ($LocalFoodsTable t) =>
                t.id.isIn(foodIds) & t.deletedAtMs.isNull(),
          ))
        .get();
    final byId = <String, LocalFood>{for (final row in rows) row.id: row};

    String? ownedDepId;
    for (final foodId in foodIds) {
      final food = byId[foodId];
      if (food == null) {
        throw DomainValidationFailure(
          field: 'food_id',
          message: 'Referenced food $foodId was not found.',
        );
      }
      if (food.ownerUserId != null && food.ownerUserId != userId) {
        throw DomainValidationFailure(
          field: 'food_id',
          message: 'Food $foodId belongs to another user.',
        );
      }
      if (food.ownerUserId == userId && ownedDepId == null) {
        ownedDepId = food.id;
      }
    }
    return ownedDepId;
  }

  _NormalizedRecipeInput _validateInput(UpsertRecipeInput input) {
    final name = input.name.trim();
    if (name.isEmpty || name.length > 140) {
      throw const DomainValidationFailure(
        field: 'name',
        message: 'Recipe name must be between 1 and 140 characters.',
      );
    }
    if (input.servingsYield.isNaN ||
        input.servingsYield.isInfinite ||
        input.servingsYield <= 0 ||
        input.servingsYield > 1000) {
      throw const DomainValidationFailure(
        field: 'servings_yield',
        message: 'servings_yield must be > 0 and <= 1000.',
      );
    }
    if (input.ingredients.isEmpty || input.ingredients.length > 100) {
      throw const DomainValidationFailure(
        field: 'ingredients',
        message: 'Recipe must have between 1 and 100 ingredients.',
      );
    }

    final seenIds = <String>{};
    final cleaned = <_NormalizedRecipeIngredient>[];
    for (var i = 0; i < input.ingredients.length; i++) {
      final ing = input.ingredients[i];
      final foodId = ing.foodId.trim();
      if (foodId.isEmpty) {
        throw const DomainValidationFailure(
          field: 'food_id',
          message: 'Ingredient food_id is required.',
        );
      }
      if (ing.amountG.isNaN ||
          ing.amountG.isInfinite ||
          ing.amountG <= 0 ||
          ing.amountG > 100000) {
        throw const DomainValidationFailure(
          field: 'amount_g',
          message: 'Ingredient amount_g must be > 0 and <= 100000.',
        );
      }
      final position = ing.position ?? i;
      if (position < 0 || position > 32767) {
        throw const DomainValidationFailure(
          field: 'position',
          message: 'Ingredient position out of range.',
        );
      }
      final ingId = (ing.id != null && ing.id!.trim().isNotEmpty)
          ? ing.id!.trim()
          : _uuid.v7();
      if (!seenIds.add(ingId)) {
        throw const DomainValidationFailure(
          field: 'ingredients',
          message: 'Duplicate ingredient id in recipe.',
        );
      }

      cleaned.add(
        _NormalizedRecipeIngredient(
          id: ingId,
          foodId: foodId,
          amountG: roundNutrition3(ing.amountG),
          position: position,
        ),
      );
    }

    return _NormalizedRecipeInput(
      name: name,
      servingsYield: roundNutrition2(input.servingsYield),
      ingredients: cleaned,
    );
  }

  Map<String, Object?> _buildSyncPayload(
    _NormalizedRecipeInput cleaned, {
    required int createdAtMs,
  }) {
    return <String, Object?>{
      'name': cleaned.name,
      'servings_yield': cleaned.servingsYield,
      'ingredients': cleaned.ingredients
          .map(
            (_NormalizedRecipeIngredient ing) => <String, Object?>{
              'id': ing.id,
              'food_id': ing.foodId,
              'amount_g': ing.amountG,
              'position': ing.position,
            },
          )
          .toList(growable: false),
      'created_at_ms': createdAtMs,
    };
  }

  List<Recipe> _assembleRecipes(List<TypedResult> rows) {
    final recipeMap = <String, LocalRecipe>{};
    final ingredientsMap = <String, List<RecipeIngredient>>{};

    for (final row in rows) {
      final recipeRow = row.readTable(_db.localRecipes);
      recipeMap.putIfAbsent(recipeRow.id, () => recipeRow);
      final list =
          ingredientsMap.putIfAbsent(recipeRow.id, () => <RecipeIngredient>[]);

      final ingRow = row.readTableOrNull(_db.localRecipeIngredients);
      if (ingRow == null) {
        continue;
      }
      final foodRow = row.readTableOrNull(_db.localFoods);
      final food = foodRow == null ? null : foodFromLocalRow(foodRow);
      list.add(
        RecipeIngredient(
          id: ingRow.id,
          recipeId: ingRow.recipeId,
          foodId: ingRow.foodId,
          foodName: food?.name ?? '',
          amountG: ingRow.amountG,
          position: ingRow.position,
          food: food,
          version: ingRow.version,
          createdAtMs: ingRow.createdAtMs,
          updatedAtMs: ingRow.updatedAtMs,
        ),
      );
    }

    return recipeMap.values.map((LocalRecipe r) {
      final ings = List<RecipeIngredient>.from(
        ingredientsMap[r.id] ?? const <RecipeIngredient>[],
      )..sort(
          (RecipeIngredient a, RecipeIngredient b) =>
              a.position.compareTo(b.position),
        );
      return Recipe(
        id: r.id,
        userId: r.userId,
        name: r.name,
        servingsYield: r.servingsYield,
        ingredients: ings,
        version: r.version,
        createdAtMs: r.createdAtMs,
        updatedAtMs: r.updatedAtMs,
        deletedAtMs: r.deletedAtMs,
      );
    }).toList(growable: false);
  }
}

final class _NormalizedRecipeIngredient {
  const _NormalizedRecipeIngredient({
    required this.id,
    required this.foodId,
    required this.amountG,
    required this.position,
  });

  final String id;
  final String foodId;
  final double amountG;
  final int position;
}

final class _NormalizedRecipeInput {
  const _NormalizedRecipeInput({
    required this.name,
    required this.servingsYield,
    required this.ingredients,
  });

  final String name;
  final double servingsYield;
  final List<_NormalizedRecipeIngredient> ingredients;
}
