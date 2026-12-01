import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iron_mobile/core/database/app_database.dart';
import 'package:iron_mobile/core/network/dio_client.dart';
import 'package:iron_mobile/core/sync/sync_constants.dart';
import 'package:iron_mobile/features/training/data/exercise_catalog_sync_service.dart';
import 'package:iron_mobile/features/training/domain/entities/exercise_entity.dart';

import '../../support/test_fakes.dart';

void main() {
  test(
    'ExerciseCatalogSyncService fetches 200 OK catalog with ETag, inserts ownerUserId=null, and respects 304 Not Modified without rewriting DB',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final clock = FakeIronClock(DateTime.utc(2026, 11, 30, 18, 0, 0, 0));

      final nowMs = clock.nowUtcMs();
      var callCount = 0;
      String? seenIfNoneMatch;

      final adapter = FakeHttpAdapter((RequestOptions options, int _) async {
        callCount++;
        expect(options.path, '/training/exercises/catalog');
        seenIfNoneMatch = options.headers['If-None-Match'] as String?;

        if (seenIfNoneMatch == '"wger-etag-001"') {
          return emptyResponseBody(statusCode: 304);
        }

        final cursorId = options.queryParameters['cursor_id'];
        if (cursorId == null) {
          return jsonResponseBody(
            <String, Object?>{
              'items': <Map<String, Object?>>[
                <String, Object?>{
                  'id': '01937e50-0000-7000-8000-000000000701',
                  'owner_user_id': null,
                  'wger_id': 74,
                  'name': 'Press de banca con barra',
                  'name_es': 'Press de banca con barra',
                  'name_en': 'Barbell bench press',
                  'category': 'chest',
                  'source': 'wger',
                  'equipment': 'barbell',
                  'primary_muscle': 'chest',
                  'secondary_muscles': <String>['triceps', 'shoulders'],
                  'front_anatomy_zones': <String>['chest', 'front_delts'],
                  'back_anatomy_zones': <String>['triceps'],
                  'tracking_type': 'weight_reps',
                  'notes': 'Mantén escápulas retraídas.',
                  'cached_image_path': null,
                  'visual_refs': <String>[
                    'https://wger.de/media/exercise-images/192/Bench-press-1.png',
                  ],
                  'version': 1,
                  'created_at_ms': nowMs,
                  'updated_at_ms': nowMs,
                  'deleted_at_ms': null,
                },
              ],
              'next_cursor_ts': '2026-11-30T18:00:00.000Z',
              'next_cursor_id': '01937e50-0000-7000-8000-000000000701',
              'has_more': true,
              'total_count': 2,
              'etag': '"wger-etag-001"',
            },
            headers: <String, List<String>>{
              'etag': <String>['"wger-etag-001"'],
            },
          );
        }

        return jsonResponseBody(<String, Object?>{
          'items': <Map<String, Object?>>[
            <String, Object?>{
              'id': '01937e50-0000-7000-8000-000000000702',
              'owner_user_id': null,
              'wger_id': 111,
              'name': 'Sentadilla con barra',
              'name_es': 'Sentadilla con barra',
              'name_en': 'Barbell squat',
              'category': 'legs',
              'source': 'wger',
              'equipment': 'barbell',
              'primary_muscle': 'quads',
              'secondary_muscles': <String>['glutes', 'hamstrings'],
              'front_anatomy_zones': <String>['quads'],
              'back_anatomy_zones': <String>['glutes', 'hamstrings'],
              'tracking_type': 'weight_reps',
              'notes': null,
              'cached_image_path': null,
              'visual_refs': <String>[],
              'version': 1,
              'created_at_ms': nowMs + 1,
              'updated_at_ms': nowMs + 1,
              'deleted_at_ms': null,
            },
          ],
          'next_cursor_ts': '2026-11-30T18:00:00.001Z',
          'next_cursor_id': '01937e50-0000-7000-8000-000000000702',
          'has_more': false,
          'total_count': 2,
          'etag': '"wger-etag-page2"',
        });
      });

      final dio = createIronDioClient(
        baseUrl: 'http://localhost:8080/api/v1',
        httpClientAdapter: adapter,
      );
      addTearDown(dio.close);

      final service = ExerciseCatalogSyncService(
        db: db,
        dio: dio,
        clock: clock,
        pageLimit: 1,
      );

      // 1. First sync -> 200 OK across 2 pages
      final firstSync = await service.syncCatalog();
      expect(firstSync.notModified, isFalse);
      expect(firstSync.upsertedCount, 2);
      expect(firstSync.etag, '"wger-etag-001"');
      expect(callCount, 2);

      final meta = await (db.select(db.syncMetadata)
            ..where(
              ($SyncMetadataTable t) =>
                  t.streamKey.equals(SyncStreamKeys.exercisesCatalog),
            ))
          .getSingle();
      expect(meta.exercisesCatalogEtag, '"wger-etag-001"');

      final rows = await db.select(db.localExercises).get();
      expect(rows.length, 2);
      for (final row in rows) {
        expect(row.ownerUserId, isNull);
        expect(row.source, 'wger');
      }

      // Reactive category filter stream
      final chestExercises =
          await service.watchPublicExercises(category: 'chest').first;
      expect(chestExercises.length, 1);
      expect(chestExercises.first.nameEn, 'Barbell bench press');
      expect(chestExercises.first.visualRefs.length, 1);

      // Watch stream emissions before second sync to prove 304 does NOT rewrite DB
      final emissions = <List<ExerciseEntity>>[];
      final sub = service.watchPublicExercises().listen(emissions.add);
      addTearDown(sub.cancel);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(emissions.length, 1);

      // 2. Second sync -> sends If-None-Match and receives 304 Not Modified
      final secondSync = await service.syncCatalog();
      expect(secondSync.notModified, isTrue);
      expect(secondSync.upsertedCount, 0);
      expect(secondSync.etag, '"wger-etag-001"');
      expect(seenIfNoneMatch, '"wger-etag-001"');
      expect(callCount, 3);

      await Future<void>.delayed(const Duration(milliseconds: 20));
      // Still only the initial emission — DB was NOT rewritten on 304!
      expect(emissions.length, 1);

      // 3. Logout purge keeps public wger catalog intact
      await db.purgeUserSessionData();
      expect((await db.select(db.localExercises).get()).length, 2);
    },
  );

  test(
    'ExerciseCatalogSyncService rejects malformed non-string fields with typed ApiFailure (M-03)',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final clock = FakeIronClock(DateTime.utc(2026, 11, 30, 18, 0, 0, 0));

      final adapter = FakeHttpAdapter((RequestOptions options, int _) async {
        return jsonResponseBody(<String, Object?>{
          'items': <Map<String, Object?>>[
            <String, Object?>{
              'id': '01937e50-0000-7000-8000-000000000703',
              'owner_user_id': null,
              'name': 12345,
              'name_es': 'Inválido',
              'name_en': 999,
              'source': 'wger',
              'equipment': 'barbell',
              'primary_muscle': 'chest',
              'version': 1,
              'created_at_ms': clock.nowUtcMs(),
              'updated_at_ms': clock.nowUtcMs(),
            },
          ],
          'has_more': false,
          'total_count': 1,
          'etag': '"wger-bad-1"',
        });
      });

      final dio = createIronDioClient(
        baseUrl: 'http://localhost:8080/api/v1',
        httpClientAdapter: adapter,
      );
      addTearDown(dio.close);

      final service = ExerciseCatalogSyncService(
        db: db,
        dio: dio,
        clock: clock,
      );

      await expectLater(
        service.syncCatalog(),
        throwsA(
          isA<ApiFailure>()
              .having((ApiFailure f) => f.code, 'code', 'INVALID_RESPONSE'),
        ),
      );
    },
  );
}
