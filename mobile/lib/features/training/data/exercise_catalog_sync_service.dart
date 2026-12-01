import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart';

import 'package:iron_mobile/core/database/app_database.dart';
import 'package:iron_mobile/core/network/dio_client.dart';
import 'package:iron_mobile/core/sync/sync_constants.dart';
import 'package:iron_mobile/core/time/iron_clock.dart';
import 'package:iron_mobile/features/training/domain/entities/exercise_entity.dart';

/// Result of syncing the public `wger` catalog from `GET /api/v1/training/exercises/catalog`.
final class CatalogSyncResult {
  const CatalogSyncResult({
    required this.notModified,
    required this.upsertedCount,
    this.etag,
  });

  final bool notModified;
  final int upsertedCount;
  final String? etag;
}

/// Downloads and caches the public `wger` exercise catalog with HTTP `If-None-Match` / `ETag`
/// validation (`304 Not Modified` avoids rewriting SQLite) and exposes reactive Drift streams.
final class ExerciseCatalogSyncService {
  ExerciseCatalogSyncService({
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

  /// Reactive stream of public `wger` catalog exercises (`owner_user_id IS NULL`).
  Stream<List<ExerciseEntity>> watchPublicExercises({
    String? category,
    String? primaryMuscle,
    String? query,
  }) {
    final normalizedQuery = query?.trim().toLowerCase();
    final selectStmt = _db.select(_db.localExercises)
      ..where(($LocalExercisesTable t) {
        var predicate = t.ownerUserId.isNull() & t.deletedAtMs.isNull();
        if (category != null && category.isNotEmpty) {
          predicate = predicate & t.category.equals(category);
        }
        if (primaryMuscle != null && primaryMuscle.isNotEmpty) {
          predicate = predicate & t.primaryMuscle.equals(primaryMuscle);
        }
        return predicate;
      })
      ..orderBy(<OrderingTerm Function($LocalExercisesTable)>[
        ($LocalExercisesTable t) => OrderingTerm.asc(t.name),
      ]);

    return selectStmt.watch().map((List<LocalExercise> rows) {
      final entities =
          rows.map(ExerciseEntity.fromLocalRow).toList(growable: false);
      if (normalizedQuery == null || normalizedQuery.isEmpty) {
        return entities;
      }
      return entities.where((ExerciseEntity ex) {
        return ex.name.toLowerCase().contains(normalizedQuery) ||
            (ex.nameEs?.toLowerCase().contains(normalizedQuery) ?? false) ||
            (ex.nameEn?.toLowerCase().contains(normalizedQuery) ?? false);
      }).toList(growable: false);
    });
  }

  /// Fetches the public `wger` exercise catalog using `If-None-Match` / `ETag`.
  /// When the server returns `304 Not Modified`, returns without modifying SQLite.
  Future<CatalogSyncResult> syncCatalog() async {
    final storedMeta = await (_db.select(_db.syncMetadata)
          ..where(
            ($SyncMetadataTable t) =>
                t.streamKey.equals(SyncStreamKeys.exercisesCatalog),
          ))
        .getSingleOrNull();

    final storedEtag = storedMeta?.exercisesCatalogEtag;
    final headers = <String, Object?>{
      if (storedEtag != null && storedEtag.isNotEmpty)
        'If-None-Match': storedEtag,
    };

    Response<Map<String, Object?>> firstResponse;
    try {
      firstResponse = await _dio.get<Map<String, Object?>>(
        '/training/exercises/catalog',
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
      return CatalogSyncResult(
        notModified: true,
        upsertedCount: 0,
        etag: storedEtag,
      );
    }

    final firstBody = firstResponse.data;
    if (firstBody == null) {
      throw const ApiFailure(
        code: 'INVALID_RESPONSE',
        message: 'Empty /training/exercises/catalog response body.',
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
          '/training/exercises/catalog',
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
          message: 'Empty paginated /training/exercises/catalog response.',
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

    await _db.transaction(() async {
      for (final raw in collectedItems) {
        await _db.into(_db.localExercises).insertOnConflictUpdate(
              _mapCatalogExerciseToCompanion(raw),
            );
      }

      await _db.into(_db.syncMetadata).insertOnConflictUpdate(
            SyncMetadataCompanion(
              streamKey: const Value<String>(SyncStreamKeys.exercisesCatalog),
              cursorTs: Value<String?>(cursorTs),
              cursorId: Value<String?>(cursorId),
              exercisesCatalogEtag: Value<String?>(rootEtag),
              lastPulledAtMs: Value<int?>(_clock.nowUtcMs()),
            ),
          );
    });

    return CatalogSyncResult(
      notModified: false,
      upsertedCount: collectedItems.length,
      etag: rootEtag,
    );
  }

  _CatalogPage _parseCatalogPage(Map<String, Object?> json) {
    final itemsRaw = json['items'];
    final hasMore = json['has_more'];
    final etag = json['etag'];
    if (itemsRaw is! List<Object?> || hasMore is! bool) {
      throw const ApiFailure(
        code: 'INVALID_RESPONSE',
        message: 'Malformed ExerciseCatalogResponse payload.',
      );
    }

    final items = <Map<String, Object?>>[];
    for (final raw in itemsRaw) {
      if (raw is! Map<String, Object?>) {
        throw const ApiFailure(
          code: 'INVALID_RESPONSE',
          message: 'Malformed exercise item in catalog response.',
        );
      }
      items.add(raw);
    }

    return _CatalogPage(
      items: items,
      nextCursorTs: _optString(json['next_cursor_ts']),
      nextCursorId: _optString(json['next_cursor_id']),
      hasMore: hasMore,
      etag: etag is String ? etag : null,
    );
  }

  LocalExercisesCompanion _mapCatalogExerciseToCompanion(
    Map<String, Object?> json,
  ) {
    final id = _reqString(json['id'], 'id');
    final name = _reqString(json['name'], 'name');
    final primaryMuscle = _reqString(json['primary_muscle'], 'primary_muscle');
    final equipment = _optString(json['equipment']) ?? 'other';
    final source = _optString(json['source']) ?? 'wger';
    final trackingType = _optString(json['tracking_type']) ?? 'weight_reps';
    final version = _asInt(json['version']) ?? 1;
    final createdAtMs = _asInt(json['created_at_ms']) ?? _clock.nowUtcMs();
    final updatedAtMs = _asInt(json['updated_at_ms']) ?? createdAtMs;

    return LocalExercisesCompanion(
      id: Value<String>(id),
      ownerUserId: const Value<String?>(null),
      wgerId: Value<int?>(_asInt(json['wger_id'])),
      name: Value<String>(name),
      nameEs: Value<String?>(_optString(json['name_es'])),
      nameEn: Value<String?>(_optString(json['name_en'])),
      category: Value<String>(_optString(json['category']) ?? 'other'),
      source: Value<String>(source),
      equipment: Value<String>(equipment),
      primaryMuscle: Value<String>(primaryMuscle),
      secondaryMusclesJson: Value<String>(
        _encodeStringList(json['secondary_muscles']),
      ),
      frontAnatomyZonesJson: Value<String>(
        _encodeStringList(json['front_anatomy_zones']),
      ),
      backAnatomyZonesJson: Value<String>(
        _encodeStringList(json['back_anatomy_zones']),
      ),
      trackingType: Value<String>(trackingType),
      notes: Value<String?>(_optString(json['notes'])),
      cachedImagePath: Value<String?>(_optString(json['cached_image_path'])),
      visualRefs: Value<String>(_encodeStringList(json['visual_refs'])),
      version: Value<int>(version),
      createdAtMs: Value<int>(createdAtMs),
      updatedAtMs: Value<int>(updatedAtMs),
      deletedAtMs: Value<int?>(_asInt(json['deleted_at_ms'])),
    );
  }
}

final class _CatalogPage {
  const _CatalogPage({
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

String _encodeStringList(Object? raw) {
  if (raw is List<Object?>) {
    return jsonEncode(raw.whereType<String>().toList(growable: false));
  }
  return '[]';
}

String _reqString(Object? raw, String field) {
  if (raw is String && raw.isNotEmpty) {
    return raw;
  }
  throw ApiFailure(
    code: 'INVALID_RESPONSE',
    message: 'Malformed $field in exercise catalog payload.',
  );
}

String? _optString(Object? raw) {
  if (raw == null) {
    return null;
  }
  if (raw is String) {
    return raw;
  }
  throw const ApiFailure(
    code: 'INVALID_RESPONSE',
    message: 'Malformed string field in exercise catalog payload.',
  );
}

int? _asInt(Object? raw) {
  if (raw == null) {
    return null;
  }
  if (raw is int) {
    return raw;
  }
  if (raw is num) {
    return raw.toInt();
  }
  return null;
}
