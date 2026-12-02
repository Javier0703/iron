import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iron_mobile/core/database/app_database.dart';
import 'package:iron_mobile/core/network/dio_client.dart';
import 'package:iron_mobile/core/sync/connectivity_monitor.dart';
import 'package:iron_mobile/core/sync/outbox_manager.dart';
import 'package:iron_mobile/core/sync/sync_constants.dart';
import 'package:iron_mobile/core/sync/sync_entity_applier.dart';
import 'package:iron_mobile/features/nutrition/data/food_catalog_sync_service.dart';
import 'package:iron_mobile/features/nutrition/data/foods_repository.dart';
import 'package:iron_mobile/features/nutrition/domain/entities/nutrition_entities.dart';
import 'package:iron_mobile/features/users/domain/entities/user_entities.dart';

import '../../support/test_fakes.dart';

void main() {
  const userId = '01937e50-0000-7000-8000-000000000001';

  test(
    'FoodCatalogSyncService fetches 200 OK paginated catalog with ETag, respects 304 Not Modified without rewriting DB, and rejects malformed payloads',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final clock = FakeIronClock(DateTime.utc(2026, 12, 2, 10, 0, 0, 0));
      final nowMs = clock.nowUtcMs();

      var callCount = 0;
      String? seenIfNoneMatch;

      final adapter = FakeHttpAdapter((RequestOptions options, int _) async {
        callCount++;
        expect(options.path, '/nutrition/foods/catalog');
        seenIfNoneMatch = options.headers['If-None-Match'] as String?;

        if (seenIfNoneMatch == '"foods-etag-1"') {
          return emptyResponseBody(statusCode: 304);
        }

        final cursorId = options.queryParameters['cursor_id'];
        if (cursorId == null) {
          return jsonResponseBody(
            <String, Object?>{
              'items': <Map<String, Object?>>[
                <String, Object?>{
                  'id': '01937e50-0000-7000-8000-000000001101',
                  'owner_user_id': null,
                  'name': 'Arándanos frescos',
                  'brand': null,
                  'barcode': null,
                  'source': 'system',
                  'base_amount_g': 100.0,
                  'default_serving_g': 80.0,
                  'serving_label': 'g',
                  'kcal': 57.0,
                  'protein_g': 0.7,
                  'carbs_g': 14.5,
                  'fats_g': 0.3,
                  'micronutrients': <String, Object?>{'fiber_g': 2.4},
                  'version': 1,
                  'created_at_ms': nowMs,
                  'updated_at_ms': nowMs,
                  'deleted_at_ms': null,
                },
              ],
              'next_cursor_ts': '2026-12-02T10:00:00.000Z',
              'next_cursor_id': '01937e50-0000-7000-8000-000000001101',
              'has_more': true,
              'total_count': 2,
              'etag': '"foods-etag-1"',
            },
            headers: <String, List<String>>{
              'etag': <String>['"foods-etag-1"'],
            },
          );
        }

        return jsonResponseBody(<String, Object?>{
          'items': <Map<String, Object?>>[
            <String, Object?>{
              'id': '01937e50-0000-7000-8000-000000001102',
              'owner_user_id': null,
              'name': 'Pechuga de pollo',
              'brand': 'IRON',
              'barcode': '8410000000001',
              'source': 'community',
              'base_amount_g': 100.0,
              'default_serving_g': 150.0,
              'serving_label': 'g',
              'kcal': 165.0,
              'protein_g': 31.0,
              'carbs_g': 0.0,
              'fats_g': 3.6,
              'micronutrients': null,
              'version': 1,
              'created_at_ms': nowMs + 1,
              'updated_at_ms': nowMs + 1,
              'deleted_at_ms': null,
            },
          ],
          'next_cursor_ts': '2026-12-02T10:00:00.001Z',
          'next_cursor_id': '01937e50-0000-7000-8000-000000001102',
          'has_more': false,
          'total_count': 2,
          'etag': '"foods-etag-page2"',
        });
      });

      final dio = createIronDioClient(
        baseUrl: 'http://localhost:8080/api/v1',
        httpClientAdapter: adapter,
      );
      addTearDown(dio.close);

      final service = FoodCatalogSyncService(
        db: db,
        dio: dio,
        clock: clock,
        pageLimit: 1,
      );

      final firstRes = await service.syncCatalog();
      expect(firstRes.notModified, isFalse);
      expect(firstRes.upsertedCount, 2);
      expect(firstRes.etag, '"foods-etag-1"');
      expect(callCount, 2);

      final meta = await (db.select(db.syncMetadata)
            ..where(
              ($SyncMetadataTable t) =>
                  t.streamKey.equals(SyncStreamKeys.foodsCatalog),
            ))
          .getSingle();
      expect(meta.foodsCatalogEtag, '"foods-etag-1"');

      // Accent-insensitive offline stream search
      final filtered = await service.watchPublicFoods(query: 'arandanos').first;
      expect(filtered, hasLength(1));
      expect(filtered.first.micronutrients.fiberG, 2.4);
      expect(filtered.first.isPublic, isTrue);

      final emissions = <List<Food>>[];
      final sub = service.watchPublicFoods().listen(emissions.add);
      addTearDown(sub.cancel);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(emissions, hasLength(1));

      // 304 Not Modified must not rewrite SQLite or trigger extra emissions
      final secondRes = await service.syncCatalog();
      expect(secondRes.notModified, isTrue);
      expect(secondRes.upsertedCount, 0);
      expect(seenIfNoneMatch, '"foods-etag-1"');
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(emissions, hasLength(1));

      // Malformed payload throws typed ApiFailure
      final badDio = createIronDioClient(
        baseUrl: 'http://localhost:8080/api/v1',
        httpClientAdapter: FakeHttpAdapter((RequestOptions _, int _) async {
          return jsonResponseBody(<String, Object?>{
            'items': <Map<String, Object?>>[
              <String, Object?>{
                'id': 'bad-1',
                'name': 999,
                'kcal': 100,
                'protein_g': 10,
                'carbs_g': 10,
                'fats_g': 2,
              },
            ],
            'has_more': false,
            'total_count': 1,
            'etag': '"bad"',
          });
        }),
      );
      addTearDown(badDio.close);

      final badService = FoodCatalogSyncService(
        db: db,
        dio: badDio,
        clock: clock,
      );
      await expectLater(
        badService.syncCatalog(),
        throwsA(
          isA<ApiFailure>()
              .having((ApiFailure f) => f.code, 'code', 'INVALID_RESPONSE'),
        ),
      );
    },
  );

  test(
    'FoodsRepository handles 3-tier barcode cascade (local -> remote cached -> 404 -> offlineMiss -> local create) and explicit null clearing in outbox',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final outbox = OutboxManager(db);
      final clock = FakeIronClock(DateTime.utc(2026, 12, 2, 12, 0, 0, 0));
      final connectivity = NetworkConnectivityMonitor(initialOnline: true);
      addTearDown(connectivity.dispose);

      var remoteCalls = 0;
      final adapter = FakeHttpAdapter((RequestOptions options, int _) async {
        remoteCalls++;
        if (options.path == '/nutrition/foods/barcode/3017620422003') {
          return jsonResponseBody(<String, Object?>{
            'id': '01937e50-0000-7000-8000-000000002001',
            'owner_user_id': null,
            'name': 'Crema de cacao',
            'brand': 'Nutella',
            'barcode': '3017620422003',
            'source': 'openfoodfacts',
            'base_amount_g': 100.0,
            'default_serving_g': 15.0,
            'serving_label': 'g',
            'kcal': 539.0,
            'protein_g': 6.3,
            'carbs_g': 57.5,
            'fats_g': 30.9,
            'micronutrients': <String, Object?>{'sugars_g': 56.3},
            'version': 1,
            'created_at_ms': clock.nowUtcMs(),
            'updated_at_ms': clock.nowUtcMs(),
            'deleted_at_ms': null,
          });
        }
        if (options.path == '/nutrition/foods/barcode/9999999999999') {
          return jsonResponseBody(
            <String, Object?>{
              'code': 'FOOD_NOT_FOUND',
              'message': 'Not found',
              'request_id': 'req-1',
            },
            statusCode: 404,
          );
        }
        if (options.path == '/nutrition/foods' && options.method == 'POST') {
          final req = options.data as Map<String, Object?>;
          return jsonResponseBody(
            <String, Object?>{
              ...req,
              'owner_user_id': null,
              'source': 'community',
              'version': 1,
              'created_at_ms': clock.nowUtcMs(),
              'updated_at_ms': clock.nowUtcMs(),
              'deleted_at_ms': null,
            },
            statusCode: 201,
          );
        }
        return emptyResponseBody(statusCode: 404);
      });

      final dio = createIronDioClient(
        baseUrl: 'http://localhost:8080/api/v1',
        httpClientAdapter: adapter,
      );
      addTearDown(dio.close);

      final repo = FoodsRepository(
        db: db,
        outbox: outbox,
        dio: dio,
        connectivity: connectivity,
        clock: clock,
      );

      // 1. Remote hit (OpenFoodFacts cached via backend) -> auto-cached into Drift
      final remoteHit = await repo.lookupByBarcode(userId, '3017620422003');
      expect(remoteHit.status, BarcodeLookupStatus.foundRemoteCached);
      expect(remoteHit.food?.name, 'Crema de cacao');
      expect(remoteHit.food?.source, FoodSource.openfoodfacts);
      expect(remoteCalls, 1);

      // 2. Second lookup -> instant local hit from Drift (0 network calls, even offline!)
      connectivity.reportConnectivity(false);
      final localHit = await repo.lookupByBarcode(userId, '3017620422003');
      expect(localHit.status, BarcodeLookupStatus.foundLocal);
      expect(localHit.food?.id, remoteHit.food?.id);
      expect(remoteCalls, 1);

      // 3. Unknown barcode while offline -> offlineMiss
      final offlineMiss = await repo.lookupByBarcode(userId, '8411111222223');
      expect(offlineMiss.status, BarcodeLookupStatus.offlineMiss);
      expect(offlineMiss.shouldOfferManualCreation, isTrue);

      // 4. Unknown barcode while online -> notFound (404)
      connectivity.reportConnectivity(true);
      final notFound = await repo.lookupByBarcode(userId, '9999999999999');
      expect(notFound.status, BarcodeLookupStatus.notFound);
      expect(notFound.shouldOfferManualCreation, isTrue);

      // 5. Invalid barcode format throws DomainValidationFailure
      await expectLater(
        repo.lookupByBarcode(userId, '12'),
        throwsA(isA<DomainValidationFailure>()),
      );

      // 6. Tier-3 offline local creation with pre-filled barcode
      connectivity.reportConnectivity(false);
      final created = await repo.createFood(
        userId,
        const UpsertFoodInput(
          name: 'Barrita casera',
          brand: 'Casera',
          barcode: '8411111222223',
          baseAmountG: 50,
          defaultServingG: 50,
          proteinG: 15,
          carbsG: 20,
          fatsG: 5,
          micronutrients: Micronutrients(fiberG: 4.0, sugarsG: 2.0),
        ),
      );
      expect(created.kcal, 185.0);
      expect(created.ownerUserId, userId);

      // Local lookup now resolves the newly created custom food offline!
      final localCustomHit = await repo.lookupByBarcode(userId, '8411111222223');
      expect(localCustomHit.status, BarcodeLookupStatus.foundLocal);
      expect(localCustomHit.food?.id, created.id);

      // 7. Update clearing brand, barcode, and optional micronutrients emits explicit nulls
      clock.advance(const Duration(seconds: 5));
      final updated = await repo.updateFood(
        userId,
        created.id,
        const UpsertFoodInput(
          name: 'Barrita sin marca',
          brand: null,
          barcode: null,
          baseAmountG: 50,
          defaultServingG: 50,
          proteinG: 16,
          carbsG: 20,
          fatsG: 5,
          micronutrients: Micronutrients.empty(),
        ),
      );
      expect(updated.brand, isNull);
      expect(updated.barcode, isNull);
      expect(updated.micronutrients.fiberG, isNull);

      final batch = await outbox.selectOrderedPendingBatch();
      expect(batch, hasLength(1));
      expect(batch.single.payloadJson, contains('"brand":null'));
      expect(batch.single.payloadJson, contains('"barcode":null'));
      expect(batch.single.payloadJson, contains('"fiber_g":null'));

      // 8. Community contribution when online caches public food
      connectivity.reportConnectivity(true);
      final community = await repo.createFood(
        userId,
        const UpsertFoodInput(
          name: 'Kéfir natural',
          barcode: '8499999888881',
          proteinG: 3.5,
          carbsG: 4.0,
          fatsG: 3.2,
          contributeToCommunity: true,
        ),
      );
      expect(community.source, FoodSource.community);
      expect(community.ownerUserId, isNull);

      // 9. Streams reflect my foods vs library foods
      final myFoods = await repo.watchMyFoods(userId).first;
      expect(myFoods.map((Food f) => f.id), <String>[created.id]);

      final libraryFoods = await repo.watchLibraryFoods().first;
      expect(libraryFoods.length, 2);

      // 10. Soft-delete removes from streams & cancels unsynced outbox entry cleanly
      await repo.deleteFood(userId, created.id);
      expect(await repo.watchMyFoods(userId).first, isEmpty);
      expect(await db.watchPendingOutboxCount().first, 0);

      // 11. SyncEntityApplier parity for food_item
      final applier = SyncEntityApplier(db, outbox);
      await applier.applyAuthoritativeSnapshot(
        entityType: SyncEntityTypes.foodItem,
        entityId: '01937e50-0000-7000-8000-000000002099',
        snapshot: <String, Object?>{
          'name': 'Salmón ahumado',
          'source': 'user',
          'base_amount_g': 100.0,
          'default_serving_g': 80.0,
          'serving_label': 'g',
          'kcal': 185.0,
          'protein_g': 22.0,
          'carbs_g': 0.5,
          'fats_g': 10.5,
          'micronutrients': <String, Object?>{'sodium_mg': 780.0},
        },
        userId: userId,
        serverVersion: 2,
        serverUpdatedAtMs: clock.nowUtcMs() + 1000,
      );
      final syncedFood = await repo.getFoodById(
        userId,
        '01937e50-0000-7000-8000-000000002099',
      );
      expect(syncedFood?.ownerUserId, userId);
      expect(syncedFood?.micronutrients.sodiumMg, 780.0);
    },
  );
}
