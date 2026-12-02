import 'package:dio/dio.dart';
import 'package:drift/drift.dart';

import 'package:iron_mobile/core/database/app_database.dart';
import 'package:iron_mobile/core/network/dio_client.dart';
import 'package:iron_mobile/core/sync/sync_constants.dart';
import 'package:iron_mobile/core/time/iron_clock.dart';
import 'package:iron_mobile/features/nutrition/data/food_json_mapper.dart';
import 'package:iron_mobile/features/nutrition/domain/entities/nutrition_entities.dart';

/// Result of syncing the public food catalog from `GET /api/v1/nutrition/foods/catalog`.
final class FoodCatalogSyncResult {
  const FoodCatalogSyncResult({
    required this.notModified,
    required this.upsertedCount,
    this.etag,
  });

  final bool notModified;
  final int upsertedCount;
  final String? etag;
}

/// Downloads and caches the public nutrition catalog (`system`, `community`, `openfoodfacts`)
/// using HTTP `If-None-Match` / `ETag` (`304 Not Modified` avoids rewriting SQLite).
final class FoodCatalogSyncService {
  FoodCatalogSyncService({
    required AppDatabase db,
    required Dio dio,
    required IronClock clock,
    int pageLimit = 100,
  })  : _db = db,
        _dio = dio,
        _clock = clock,
        _pageLimit = pageLimit.clamp(1, 500);

  final AppDatabase _db;
  final Dio _dio;
  final IronClock _clock;
  final int _pageLimit;

  /// Reactive stream of public catalog foods (`owner_user_id IS NULL`).
  Stream<List<Food>> watchPublicFoods({
    FoodSource? source,
    String? query,
  }) {
    final normalizedQuery = normalizeNutritionSearchText(query ?? '');
    final selectStmt = _db.select(_db.localFoods)
      ..where(($LocalFoodsTable t) {
        var predicate = t.ownerUserId.isNull() & t.deletedAtMs.isNull();
        if (source != null) {
          predicate = predicate & t.source.equals(source.wireValue);
        }
        return predicate;
      })
      ..orderBy(<OrderingTerm Function($LocalFoodsTable)>[
        ($LocalFoodsTable t) => OrderingTerm.asc(t.name),
      ]);

    return selectStmt.watch().map((List<LocalFood> rows) {
      final entities = rows.map(foodFromLocalRow).toList(growable: false);
      if (normalizedQuery.isEmpty) {
        return entities;
      }
      return entities.where((Food food) {
        final name = normalizeNutritionSearchText(food.name);
        final brand = normalizeNutritionSearchText(food.brand ?? '');
        final barcode = (food.barcode ?? '').toLowerCase();
        return name.contains(normalizedQuery) ||
            brand.contains(normalizedQuery) ||
            barcode.contains(normalizedQuery);
      }).toList(growable: false);
    });
  }

  /// Fetches the paginated public food catalog using `If-None-Match` / `ETag`.
  /// When the server returns `304 Not Modified`, returns without modifying SQLite.
  Future<FoodCatalogSyncResult> syncCatalog() async {
    final storedMeta = await (_db.select(_db.syncMetadata)
          ..where(
            ($SyncMetadataTable t) =>
                t.streamKey.equals(SyncStreamKeys.foodsCatalog),
          ))
        .getSingleOrNull();

    final storedEtag = storedMeta?.foodsCatalogEtag;
    final headers = <String, Object?>{
      if (storedEtag != null && storedEtag.isNotEmpty)
        'If-None-Match': storedEtag,
    };

    Response<Map<String, Object?>> firstResponse;
    try {
      firstResponse = await _dio.get<Map<String, Object?>>(
        '/nutrition/foods/catalog',
        queryParameters: <String, Object?>{'limit': _pageLimit},
        options: Options(
          headers: headers,
          validateStatus: (int? status) =>
              status != null && ((status >= 200 && status < 300) || status == 304),
        ),
      );
    } on DioException catch (err) {
      throw ApiFailure.fromDioException(err);
    }

    if (firstResponse.statusCode == 304) {
      return FoodCatalogSyncResult(
        notModified: true,
        upsertedCount: 0,
        etag: storedEtag,
      );
    }

    final firstBody = firstResponse.data;
    if (firstBody == null) {
      throw const ApiFailure(
        code: 'INVALID_RESPONSE',
        message: 'Empty /nutrition/foods/catalog response body.',
      );
    }

    final firstPage = _parseCatalogPage(firstBody);
    final rootEtag = firstResponse.headers.value('etag') ?? firstPage.etag;

    final collectedItems = <Map<String, Object?>>[...firstPage.items];
    var hasMore = firstPage.hasMore;
    var cursorTs = firstPage.nextCursorTs;
    var cursorId = firstPage.nextCursorId;

    while (hasMore && cursorTs != null && cursorId != null) {
      Response<Map<String, Object?>> pageResponse;
      try {
        pageResponse = await _dio.get<Map<String, Object?>>(
          '/nutrition/foods/catalog',
          queryParameters: <String, Object?>{
            'limit': _pageLimit,
            'cursor_ts': cursorTs,
            'cursor_id': cursorId,
          },
        );
      } on DioException catch (err) {
        throw ApiFailure.fromDioException(err);
      }

      final pageBody = pageResponse.data;
      if (pageBody == null) {
        throw const ApiFailure(
          code: 'INVALID_RESPONSE',
          message: 'Empty paginated /nutrition/foods/catalog response.',
        );
      }
      final page = _parseCatalogPage(pageBody);
      collectedItems.addAll(page.items);

      final advanced =
          page.nextCursorTs != cursorTs || page.nextCursorId != cursorId;
      hasMore = page.hasMore && page.items.isNotEmpty && advanced;
      cursorTs = page.nextCursorTs;
      cursorId = page.nextCursorId;
    }

    final nowMs = _clock.nowUtcMs();
    final companions = collectedItems
        .map(
          (Map<String, Object?> raw) => foodCompanionFromApiJson(
            raw,
            fallbackNowMs: nowMs,
            forcePublicOwner: true,
          ),
        )
        .toList(growable: false);

    await _db.transaction(() async {
      for (final companion in companions) {
        await _db.into(_db.localFoods).insertOnConflictUpdate(companion);
      }

      await _db.into(_db.syncMetadata).insertOnConflictUpdate(
            SyncMetadataCompanion(
              streamKey: const Value<String>(SyncStreamKeys.foodsCatalog),
              cursorTs: Value<String?>(cursorTs),
              cursorId: Value<String?>(cursorId),
              foodsCatalogEtag: Value<String?>(rootEtag),
              lastPulledAtMs: Value<int?>(nowMs),
            ),
          );
    });

    return FoodCatalogSyncResult(
      notModified: false,
      upsertedCount: companions.length,
      etag: rootEtag,
    );
  }

  _FoodCatalogPage _parseCatalogPage(Map<String, Object?> json) {
    final itemsRaw = json['items'];
    final hasMore = json['has_more'];
    final etag = json['etag'];
    if (itemsRaw is! List<Object?> || hasMore is! bool) {
      throw const ApiFailure(
        code: 'INVALID_RESPONSE',
        message: 'Malformed FoodCatalogResponse payload.',
      );
    }

    final items = <Map<String, Object?>>[];
    for (final raw in itemsRaw) {
      if (raw is! Map<String, Object?>) {
        throw const ApiFailure(
          code: 'INVALID_RESPONSE',
          message: 'Malformed food item in catalog response.',
        );
      }
      items.add(raw);
    }

    return _FoodCatalogPage(
      items: items,
      nextCursorTs: optionalJsonString(json['next_cursor_ts'], 'next_cursor_ts'),
      nextCursorId: optionalJsonString(json['next_cursor_id'], 'next_cursor_id'),
      hasMore: hasMore,
      etag: etag is String ? etag : null,
    );
  }
}

final class _FoodCatalogPage {
  const _FoodCatalogPage({
    required this.items,
    required this.hasMore,
    this.nextCursorTs,
    this.nextCursorId,
    this.etag,
  });

  final List<Map<String, Object?>> items;
  final String? nextCursorTs;
  final String? nextCursorId;
  final bool hasMore;
  final String? etag;
}
