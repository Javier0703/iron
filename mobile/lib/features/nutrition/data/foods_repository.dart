import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:iron_mobile/core/database/app_database.dart';
import 'package:iron_mobile/core/network/dio_client.dart';
import 'package:iron_mobile/core/sync/connectivity_monitor.dart';
import 'package:iron_mobile/core/sync/outbox_manager.dart';
import 'package:iron_mobile/core/sync/sync_constants.dart';
import 'package:iron_mobile/core/time/iron_clock.dart';
import 'package:iron_mobile/features/nutrition/data/food_json_mapper.dart';
import 'package:iron_mobile/features/nutrition/domain/entities/nutrition_entities.dart';
import 'package:iron_mobile/features/nutrition/domain/usecases/energy_auto_calculator.dart';
import 'package:iron_mobile/features/users/domain/entities/user_entities.dart';
import 'package:uuid/uuid.dart';

/// Input for creating or updating a custom (or community-contributed) food in SI units.
final class UpsertFoodInput {
  const UpsertFoodInput({
    this.id,
    required this.name,
    this.brand,
    this.barcode,
    this.baseAmountG = 100.0,
    double? defaultServingG,
    this.servingLabel = ServingLabel.g,
    this.kcal,
    required this.proteinG,
    required this.carbsG,
    required this.fatsG,
    this.micronutrients = const Micronutrients.empty(),
    this.contributeToCommunity = false,
  }) : defaultServingG = defaultServingG ?? baseAmountG;

  final String? id;
  final String name;
  final String? brand;
  final String? barcode;
  final double baseAmountG;
  final double defaultServingG;
  final ServingLabel servingLabel;
  final double? kcal;
  final double proteinG;
  final double carbsG;
  final double fatsG;
  final Micronutrients micronutrients;
  final bool contributeToCommunity;
}

/// Offline-first repository for foods, hybrid 3-tier barcode resolution, and custom CRUD.
final class FoodsRepository {
  FoodsRepository({
    required AppDatabase db,
    required OutboxManager outbox,
    required Dio dio,
    required ConnectivityMonitor connectivity,
    required IronClock clock,
    Uuid uuid = const Uuid(),
  })  : _db = db,
        _outbox = outbox,
        _dio = dio,
        _connectivity = connectivity,
        _clock = clock,
        _uuid = uuid;

  final AppDatabase _db;
  final OutboxManager _outbox;
  final Dio _dio;
  final ConnectivityMonitor _connectivity;
  final IronClock _clock;
  final Uuid _uuid;

  /// Reactive Drift stream of custom foods owned by [userId] (`deleted_at_ms IS NULL`).
  Stream<List<Food>> watchMyFoods(String userId, {String? query}) {
    final normalizedQuery = normalizeNutritionSearchText(query ?? '');
    return (_db.select(_db.localFoods)
          ..where(
            ($LocalFoodsTable t) =>
                t.ownerUserId.equals(userId) & t.deletedAtMs.isNull(),
          )
          ..orderBy(<OrderingTerm Function($LocalFoodsTable)>[
            ($LocalFoodsTable t) => OrderingTerm.asc(t.name),
          ]))
        .watch()
        .map((List<LocalFood> rows) {
      final entities = rows.map(foodFromLocalRow).toList(growable: false);
      return _filterFoods(entities, normalizedQuery);
    });
  }

  /// Reactive Drift stream of the public offline food library (`owner_user_id IS NULL`).
  Stream<List<Food>> watchLibraryFoods({
    String? query,
    FoodSource? source,
  }) {
    final normalizedQuery = normalizeNutritionSearchText(query ?? '');
    return (_db.select(_db.localFoods)
          ..where(($LocalFoodsTable t) {
            var predicate = t.ownerUserId.isNull() & t.deletedAtMs.isNull();
            if (source != null) {
              predicate = predicate & t.source.equals(source.wireValue);
            }
            return predicate;
          })
          ..orderBy(<OrderingTerm Function($LocalFoodsTable)>[
            ($LocalFoodsTable t) => OrderingTerm.asc(t.name),
          ]))
        .watch()
        .map((List<LocalFood> rows) {
      final entities = rows.map(foodFromLocalRow).toList(growable: false);
      return _filterFoods(entities, normalizedQuery);
    });
  }

  /// Reactive Drift offline search across both [userId]'s foods and the public catalog.
  /// Prioritizes exact barcode matches and user-owned items.
  Stream<List<Food>> watchSearchLocalFoods(String userId, {String? query}) {
    final rawQuery = (query ?? '').trim();
    final normalizedQuery = normalizeNutritionSearchText(rawQuery);
    return (_db.select(_db.localFoods)
          ..where(
            ($LocalFoodsTable t) =>
                (t.ownerUserId.equals(userId) | t.ownerUserId.isNull()) &
                t.deletedAtMs.isNull(),
          )
          ..orderBy(<OrderingTerm Function($LocalFoodsTable)>[
            ($LocalFoodsTable t) => OrderingTerm.asc(t.name),
          ]))
        .watch()
        .map((List<LocalFood> rows) {
      final entities = rows.map(foodFromLocalRow).toList(growable: false);
      final filtered = _filterFoods(entities, normalizedQuery);
      if (filtered.length <= 1) {
        return filtered;
      }
      final sorted = List<Food>.from(filtered)
        ..sort((Food a, Food b) {
          final aExactCode = rawQuery.isNotEmpty && a.barcode == rawQuery;
          final bExactCode = rawQuery.isNotEmpty && b.barcode == rawQuery;
          if (aExactCode != bExactCode) {
            return aExactCode ? -1 : 1;
          }
          final aOwned = a.ownerUserId == userId;
          final bOwned = b.ownerUserId == userId;
          if (aOwned != bOwned) {
            return aOwned ? -1 : 1;
          }
          return a.name.toLowerCase().compareTo(b.name.toLowerCase());
        });
      return sorted;
    });
  }

  /// Reactive stream of a single visible food (owned by [userId] or public).
  Stream<Food?> watchFoodById(String userId, String foodId) {
    return (_db.select(_db.localFoods)
          ..where(
            ($LocalFoodsTable t) =>
                t.id.equals(foodId) &
                (t.ownerUserId.equals(userId) | t.ownerUserId.isNull()) &
                t.deletedAtMs.isNull(),
          )
          ..limit(1))
        .watchSingleOrNull()
        .map((LocalFood? row) => row == null ? null : foodFromLocalRow(row));
  }

  /// One-shot Drift lookup for a single visible food.
  Future<Food?> getFoodById(String userId, String foodId) async {
    final row = await (_db.select(_db.localFoods)
          ..where(
            ($LocalFoodsTable t) =>
                t.id.equals(foodId) &
                (t.ownerUserId.equals(userId) | t.ownerUserId.isNull()) &
                t.deletedAtMs.isNull(),
          )
          ..limit(1))
        .getSingleOrNull();
    return row == null ? null : foodFromLocalRow(row);
  }

  /// Hybrid 3-tier barcode lookup:
  /// 1) Drift instant offline lookup (user food first, then public catalog)
  /// 2) Backend `GET /nutrition/foods/barcode/{barcode}` (DB -> OpenFoodFacts v2) cached in Drift
  /// 3) `BarcodeLookupResult.notFound` or `BarcodeLookupResult.offlineMiss` for manual Tier-3 creation.
  Future<BarcodeLookupResult> lookupByBarcode(
    String userId,
    String rawBarcode,
  ) async {
    final barcode = rawBarcode.trim();
    if (!foodBarcodePattern.hasMatch(barcode)) {
      throw const DomainValidationFailure(
        field: 'barcode',
        message: 'Invalid barcode format.',
      );
    }

    final localMatches = await (_db.select(_db.localFoods)
          ..where(
            ($LocalFoodsTable t) =>
                t.barcode.equals(barcode) &
                (t.ownerUserId.equals(userId) | t.ownerUserId.isNull()) &
                t.deletedAtMs.isNull(),
          ))
        .get();

    if (localMatches.isNotEmpty) {
      localMatches.sort((LocalFood a, LocalFood b) {
        final aOwn = a.ownerUserId == userId ? 0 : 1;
        final bOwn = b.ownerUserId == userId ? 0 : 1;
        if (aOwn != bOwn) {
          return aOwn.compareTo(bOwn);
        }
        return b.updatedAtMs.compareTo(a.updatedAtMs);
      });
      return BarcodeLookupResult.foundLocal(
        barcode: barcode,
        food: foodFromLocalRow(localMatches.first),
      );
    }

    final isOnline = await _connectivity.checkOnline();
    if (!isOnline) {
      return BarcodeLookupResult.offlineMiss(barcode: barcode);
    }

    Response<Map<String, Object?>> response;
    try {
      response = await _dio.get<Map<String, Object?>>(
        '/nutrition/foods/barcode/$barcode',
        options: Options(
          validateStatus: (int? status) =>
              status != null &&
              ((status >= 200 && status < 300) ||
                  status == 404 ||
                  status == 503),
        ),
      );
    } on DioException catch (err) {
      final failure = ApiFailure.fromDioException(err);
      if (failure.isNetworkError || failure.statusCode == 503) {
        return BarcodeLookupResult.offlineMiss(
          barcode: barcode,
          errorMessage: failure.message,
        );
      }
      throw failure;
    }

    if (response.statusCode == 404) {
      return BarcodeLookupResult.notFound(barcode: barcode);
    }
    if (response.statusCode == 503) {
      return BarcodeLookupResult.offlineMiss(
        barcode: barcode,
        errorMessage: 'OpenFoodFacts no disponible temporalmente.',
      );
    }

    final data = response.data;
    if (data == null) {
      throw const ApiFailure(
        code: 'INVALID_RESPONSE',
        message: 'Empty /nutrition/foods/barcode response body.',
      );
    }

    final nowMs = _clock.nowUtcMs();
    final companion = foodCompanionFromApiJson(
      data,
      fallbackNowMs: nowMs,
    );
    final savedId = companion.id.value;

    await _db.transaction(() async {
      await _db.into(_db.localFoods).insertOnConflictUpdate(companion);
    });

    final cachedRow = await (_db.select(_db.localFoods)
          ..where(($LocalFoodsTable t) => t.id.equals(savedId)))
        .getSingle();

    return BarcodeLookupResult.foundRemoteCached(
      barcode: barcode,
      food: foodFromLocalRow(cachedRow),
    );
  }

  /// Creates a custom food locally in Drift + `sync_outbox` (or contributes directly
  /// to the public community catalog when online and [UpsertFoodInput.contributeToCommunity] is true).
  Future<Food> createFood(String userId, UpsertFoodInput input) async {
    final cleaned = _validateAndNormalizeInput(input);
    final foodId = (input.id != null && input.id!.trim().isNotEmpty)
        ? input.id!.trim()
        : _uuid.v7();

    if (cleaned.contributeToCommunity) {
      if (cleaned.barcode == null) {
        throw const DomainValidationFailure(
          field: 'barcode',
          message: 'Barcode is required to contribute a community food.',
        );
      }
      final isOnline = await _connectivity.checkOnline();
      if (isOnline) {
        try {
          final response = await _dio.post<Map<String, Object?>>(
            '/nutrition/foods',
            data: _buildApiCreatePayload(foodId, cleaned),
          );
          final body = response.data;
          if (body == null) {
            throw const ApiFailure(
              code: 'INVALID_RESPONSE',
              message: 'Empty POST /nutrition/foods response body.',
            );
          }
          final companion = foodCompanionFromApiJson(
            body,
            fallbackNowMs: _clock.nowUtcMs(),
            forcePublicOwner: true,
          );
          await _db.into(_db.localFoods).insertOnConflictUpdate(companion);
          final row = await (_db.select(_db.localFoods)
                ..where(($LocalFoodsTable t) => t.id.equals(companion.id.value)))
              .getSingle();
          return foodFromLocalRow(row);
        } on DioException catch (err) {
          final failure = ApiFailure.fromDioException(err);
          if (!failure.isNetworkError && failure.statusCode != 503) {
            throw failure;
          }
          // Network failure: fall back to offline user-owned creation so zero data is lost.
        }
      }
    }

    final nowMs = _clock.nowUtcMs();
    return _db.transaction(() async {
      await _db.into(_db.localFoods).insert(
            LocalFoodsCompanion.insert(
              id: foodId,
              ownerUserId: Value<String?>(userId),
              name: cleaned.name,
              brand: Value<String?>(cleaned.brand),
              barcode: Value<String?>(cleaned.barcode),
              source: FoodSource.user.wireValue,
              baseAmountG: Value<double>(cleaned.baseAmountG),
              defaultServingG: Value<double>(cleaned.defaultServingG),
              servingLabel: Value<String>(cleaned.servingLabel.wireValue),
              kcal: cleaned.kcal,
              proteinG: cleaned.proteinG,
              carbsG: cleaned.carbsG,
              fatsG: cleaned.fatsG,
              sugarsG: Value<double?>(cleaned.micronutrients.sugarsG),
              fiberG: Value<double?>(cleaned.micronutrients.fiberG),
              saturatedFatG:
                  Value<double?>(cleaned.micronutrients.saturatedFatG),
              monounsaturatedFatG:
                  Value<double?>(cleaned.micronutrients.monounsaturatedFatG),
              polyunsaturatedFatG:
                  Value<double?>(cleaned.micronutrients.polyunsaturatedFatG),
              transFatG: Value<double?>(cleaned.micronutrients.transFatG),
              saltG: Value<double?>(cleaned.micronutrients.saltG),
              sodiumMg: Value<double?>(cleaned.micronutrients.sodiumMg),
              cholesterolMg:
                  Value<double?>(cleaned.micronutrients.cholesterolMg),
              createdAtMs: nowMs,
              updatedAtMs: nowMs,
            ),
          );

      await _outbox.enqueueUpsert(
        entityType: SyncEntityTypes.foodItem,
        entityId: foodId,
        payload: _buildSyncPayload(cleaned, createdAtMs: nowMs),
        baseVersion: 0,
        clientUpdatedAtMs: nowMs,
      );

      final saved = await (_db.select(_db.localFoods)
            ..where(($LocalFoodsTable t) => t.id.equals(foodId)))
          .getSingle();
      return foodFromLocalRow(saved);
    });
  }

  /// Partially/fully updates a user-owned food in Drift + `sync_outbox`.
  /// Preserves explicit `null`s when clearing `brand`, `barcode`, or optional micronutrients.
  Future<Food> updateFood(
    String userId,
    String foodId,
    UpsertFoodInput input,
  ) async {
    final cleaned = _validateAndNormalizeInput(input);
    final nowMs = _clock.nowUtcMs();

    return _db.transaction(() async {
      final existing = await (_db.select(_db.localFoods)
            ..where(
              ($LocalFoodsTable t) =>
                  t.id.equals(foodId) & t.deletedAtMs.isNull(),
            ))
          .getSingleOrNull();
      if (existing == null) {
        throw const DomainValidationFailure(
          field: 'foodId',
          message: 'Food not found.',
        );
      }
      if (existing.ownerUserId != userId) {
        throw const DomainValidationFailure(
          field: 'foodId',
          message: 'Only user-owned foods can be edited.',
        );
      }

      await (_db.update(_db.localFoods)
            ..where(
              ($LocalFoodsTable t) =>
                  t.id.equals(foodId) & t.ownerUserId.equals(userId),
            ))
          .write(
        LocalFoodsCompanion(
          name: Value<String>(cleaned.name),
          brand: Value<String?>(cleaned.brand),
          barcode: Value<String?>(cleaned.barcode),
          baseAmountG: Value<double>(cleaned.baseAmountG),
          defaultServingG: Value<double>(cleaned.defaultServingG),
          servingLabel: Value<String>(cleaned.servingLabel.wireValue),
          kcal: Value<double>(cleaned.kcal),
          proteinG: Value<double>(cleaned.proteinG),
          carbsG: Value<double>(cleaned.carbsG),
          fatsG: Value<double>(cleaned.fatsG),
          sugarsG: Value<double?>(cleaned.micronutrients.sugarsG),
          fiberG: Value<double?>(cleaned.micronutrients.fiberG),
          saturatedFatG: Value<double?>(cleaned.micronutrients.saturatedFatG),
          monounsaturatedFatG:
              Value<double?>(cleaned.micronutrients.monounsaturatedFatG),
          polyunsaturatedFatG:
              Value<double?>(cleaned.micronutrients.polyunsaturatedFatG),
          transFatG: Value<double?>(cleaned.micronutrients.transFatG),
          saltG: Value<double?>(cleaned.micronutrients.saltG),
          sodiumMg: Value<double?>(cleaned.micronutrients.sodiumMg),
          cholesterolMg: Value<double?>(cleaned.micronutrients.cholesterolMg),
          version: Value<int>(existing.version + 1),
          updatedAtMs: Value<int>(nowMs),
        ),
      );

      await _outbox.enqueueUpsert(
        entityType: SyncEntityTypes.foodItem,
        entityId: foodId,
        payload: _buildSyncPayload(cleaned, createdAtMs: existing.createdAtMs),
        baseVersion: existing.version,
        clientUpdatedAtMs: nowMs,
      );

      final saved = await (_db.select(_db.localFoods)
            ..where(($LocalFoodsTable t) => t.id.equals(foodId)))
          .getSingle();
      return foodFromLocalRow(saved);
    });
  }

  /// Soft-deletes a user-owned food atomically in Drift + `sync_outbox`.
  Future<void> deleteFood(String userId, String foodId) async {
    final nowMs = _clock.nowUtcMs();

    await _db.transaction(() async {
      final existing = await (_db.select(_db.localFoods)
            ..where(
              ($LocalFoodsTable t) =>
                  t.id.equals(foodId) & t.deletedAtMs.isNull(),
            ))
          .getSingleOrNull();
      if (existing == null) {
        throw const DomainValidationFailure(
          field: 'foodId',
          message: 'Food not found.',
        );
      }
      if (existing.ownerUserId != userId) {
        throw const DomainValidationFailure(
          field: 'foodId',
          message: 'Only user-owned foods can be deleted.',
        );
      }

      await (_db.update(_db.localFoods)
            ..where(
              ($LocalFoodsTable t) =>
                  t.id.equals(foodId) & t.ownerUserId.equals(userId),
            ))
          .write(
        LocalFoodsCompanion(
          deletedAtMs: Value<int?>(nowMs),
          updatedAtMs: Value<int>(nowMs),
          version: Value<int>(existing.version + 1),
        ),
      );

      await _outbox.enqueueDelete(
        entityType: SyncEntityTypes.foodItem,
        entityId: foodId,
        baseVersion: existing.version,
        clientUpdatedAtMs: nowMs,
      );
    });
  }

  List<Food> _filterFoods(List<Food> items, String normalizedQuery) {
    if (normalizedQuery.isEmpty) {
      return items;
    }
    return items.where((Food f) {
      final name = normalizeNutritionSearchText(f.name);
      final brand = normalizeNutritionSearchText(f.brand ?? '');
      final barcode = (f.barcode ?? '').toLowerCase();
      return name.contains(normalizedQuery) ||
          brand.contains(normalizedQuery) ||
          barcode.contains(normalizedQuery);
    }).toList(growable: false);
  }

  _NormalizedFoodInput _validateAndNormalizeInput(UpsertFoodInput input) {
    final name = input.name.trim();
    if (name.isEmpty || name.length > 140) {
      throw const DomainValidationFailure(
        field: 'name',
        message: 'Food name must be between 1 and 140 characters.',
      );
    }

    String? brand;
    if (input.brand != null) {
      final trimmed = input.brand!.trim();
      if (trimmed.length > 100) {
        throw const DomainValidationFailure(
          field: 'brand',
          message: 'Brand must be at most 100 characters.',
        );
      }
      if (trimmed.isNotEmpty) {
        brand = trimmed;
      }
    }

    String? barcode;
    if (input.barcode != null) {
      final trimmed = input.barcode!.trim();
      if (trimmed.isNotEmpty) {
        if (!foodBarcodePattern.hasMatch(trimmed)) {
          throw const DomainValidationFailure(
            field: 'barcode',
            message: 'Invalid barcode format.',
          );
        }
        barcode = trimmed;
      }
    }

    _requirePositiveBounded(input.baseAmountG, 10000, 'base_amount_g');
    _requirePositiveBounded(input.defaultServingG, 10000, 'default_serving_g');
    _requireNonNegativeBounded(input.proteinG, 10000, 'protein_g');
    _requireNonNegativeBounded(input.carbsG, 10000, 'carbs_g');
    _requireNonNegativeBounded(input.fatsG, 10000, 'fats_g');

    final protein = roundNutrition3(input.proteinG);
    final carbs = roundNutrition3(input.carbsG);
    final fats = roundNutrition3(input.fatsG);

    final energy = EnergyAutoCalculator.resolve(
      proteinG: protein,
      carbsG: carbs,
      fatsG: fats,
      manualKcalOverride: input.kcal,
    );
    _requireNonNegativeBounded(energy.kcal, 100000, 'kcal');

    final micros = _validateMicronutrients(input.micronutrients);

    return _NormalizedFoodInput(
      name: name,
      brand: brand,
      barcode: barcode,
      baseAmountG: roundNutrition3(input.baseAmountG),
      defaultServingG: roundNutrition3(input.defaultServingG),
      servingLabel: input.servingLabel,
      kcal: roundNutrition2(energy.kcal),
      proteinG: protein,
      carbsG: carbs,
      fatsG: fats,
      micronutrients: micros,
      contributeToCommunity: input.contributeToCommunity,
    );
  }

  Micronutrients _validateMicronutrients(Micronutrients raw) {
    double? checkOpt(double? v, double max, String field) {
      if (v == null) {
        return null;
      }
      _requireNonNegativeBounded(v, max, field);
      return roundNutrition3(v);
    }

    return Micronutrients(
      sugarsG: checkOpt(raw.sugarsG, 10000, 'sugars_g'),
      fiberG: checkOpt(raw.fiberG, 10000, 'fiber_g'),
      saturatedFatG: checkOpt(raw.saturatedFatG, 10000, 'saturated_fat_g'),
      monounsaturatedFatG:
          checkOpt(raw.monounsaturatedFatG, 10000, 'monounsaturated_fat_g'),
      polyunsaturatedFatG:
          checkOpt(raw.polyunsaturatedFatG, 10000, 'polyunsaturated_fat_g'),
      transFatG: checkOpt(raw.transFatG, 10000, 'trans_fat_g'),
      saltG: checkOpt(raw.saltG, 10000, 'salt_g'),
      sodiumMg: checkOpt(raw.sodiumMg, 1000000, 'sodium_mg'),
      cholesterolMg: checkOpt(raw.cholesterolMg, 1000000, 'cholesterol_mg'),
    );
  }

  void _requirePositiveBounded(double v, double max, String field) {
    if (v.isNaN || v.isInfinite || v <= 0 || v > max) {
      throw DomainValidationFailure(
        field: field,
        message: '$field must be > 0 and <= $max.',
      );
    }
  }

  void _requireNonNegativeBounded(double v, double max, String field) {
    if (v.isNaN || v.isInfinite || v < 0 || v > max) {
      throw DomainValidationFailure(
        field: field,
        message: '$field must be >= 0 and <= $max.',
      );
    }
  }

  Map<String, Object?> _buildSyncPayload(
    _NormalizedFoodInput cleaned, {
    required int createdAtMs,
  }) {
    return <String, Object?>{
      'name': cleaned.name,
      'brand': cleaned.brand,
      'barcode': cleaned.barcode,
      'base_amount_g': cleaned.baseAmountG,
      'default_serving_g': cleaned.defaultServingG,
      'serving_label': cleaned.servingLabel.wireValue,
      'kcal': cleaned.kcal,
      'protein_g': cleaned.proteinG,
      'carbs_g': cleaned.carbsG,
      'fats_g': cleaned.fatsG,
      'micronutrients': cleaned.micronutrients.toSyncJson(),
      'created_at_ms': createdAtMs,
    };
  }

  Map<String, Object?> _buildApiCreatePayload(
    String foodId,
    _NormalizedFoodInput cleaned,
  ) {
    return <String, Object?>{
      'id': foodId,
      'name': cleaned.name,
      'brand': cleaned.brand,
      'barcode': cleaned.barcode,
      'base_amount_g': cleaned.baseAmountG,
      'default_serving_g': cleaned.defaultServingG,
      'serving_label': cleaned.servingLabel.wireValue,
      'kcal': cleaned.kcal,
      'protein_g': cleaned.proteinG,
      'carbs_g': cleaned.carbsG,
      'fats_g': cleaned.fatsG,
      'contribute_to_community': cleaned.contributeToCommunity,
      'micronutrients': cleaned.micronutrients.toSyncJson(),
    };
  }
}

final class _NormalizedFoodInput {
  const _NormalizedFoodInput({
    required this.name,
    required this.brand,
    required this.barcode,
    required this.baseAmountG,
    required this.defaultServingG,
    required this.servingLabel,
    required this.kcal,
    required this.proteinG,
    required this.carbsG,
    required this.fatsG,
    required this.micronutrients,
    required this.contributeToCommunity,
  });

  final String name;
  final String? brand;
  final String? barcode;
  final double baseAmountG;
  final double defaultServingG;
  final ServingLabel servingLabel;
  final double kcal;
  final double proteinG;
  final double carbsG;
  final double fatsG;
  final Micronutrients micronutrients;
  final bool contributeToCommunity;
}
