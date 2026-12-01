import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iron_mobile/core/auth/session_lifecycle_manager.dart';
import 'package:iron_mobile/core/auth/token_storage.dart';
import 'package:iron_mobile/core/database/app_database.dart';
import 'package:iron_mobile/core/network/dio_client.dart';
import 'package:iron_mobile/core/sync/connectivity_monitor.dart';
import 'package:iron_mobile/core/sync/outbox_manager.dart';
import 'package:iron_mobile/core/sync/sync_constants.dart';
import 'package:iron_mobile/core/sync/sync_engine.dart';
import 'package:iron_mobile/core/sync/sync_models.dart';

import '../../support/test_fakes.dart';

void main() {
  const userId = '01937e50-0000-7000-8000-000000000001';

  test(
    'SyncEngine handles offline FK ordering, idempotent push retry, LWW stale_conflict, keyset pull with same-ms tie-breaker, and soft-delete tombstone',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final clock = FakeIronClock(DateTime.utc(2026, 11, 30, 12, 0, 0, 100));
      final tokenStorage = InMemoryTokenStorage();
      await tokenStorage.writeTokens(
        const AuthTokens(
          accessToken: 'access-1',
          refreshToken: 'refresh-123456789012345678901234567890',
          expiresAtMs: 1764600000000,
          userId: userId,
        ),
      );

      final connectivity = NetworkConnectivityMonitor(initialOnline: true);
      addTearDown(connectivity.dispose);
      final lifecycle = SessionLifecycleManager(
        tokenStorage: tokenStorage,
        db: db,
      );
      addTearDown(lifecycle.dispose);

      final outbox = OutboxManager(db);

      const foodId = '01937e50-0000-7000-8000-000000000301';
      const slotId = '01937e50-0000-7000-8000-000000000302';
      const diaryId = '01937e50-0000-7000-8000-000000000303';
      const weightId = '01937e50-0000-7000-8000-000000000304';

      // Create offline entities with FK dependency: diary_entry depends on food_item + user_meal_slot
      await db.into(db.localFoods).insert(
            LocalFoodsCompanion.insert(
              id: foodId,
              name: 'Yogur griego',
              source: 'user',
              kcal: 120,
              proteinG: 10,
              carbsG: 4,
              fatsG: 7,
              createdAtMs: clock.nowUtcMs(),
              updatedAtMs: clock.nowUtcMs(),
            ),
          );
      await db.into(db.localUserMealSlots).insert(
            LocalUserMealSlotsCompanion.insert(
              id: slotId,
              userId: userId,
              slotIndex: 0,
              name: 'Desayuno',
              createdAtMs: clock.nowUtcMs(),
              updatedAtMs: clock.nowUtcMs(),
            ),
          );
      await db.into(db.localDiaryEntries).insert(
            LocalDiaryEntriesCompanion.insert(
              id: diaryId,
              userId: userId,
              diaryDateIso: '2026-11-30',
              mealSlotId: slotId,
              itemNameSnapshot: 'Yogur griego',
              quantityG: 150,
              kcal: 180,
              proteinG: 15,
              carbsG: 6,
              fatsG: 10.5,
              createdAtMs: clock.nowUtcMs(),
              updatedAtMs: clock.nowUtcMs(),
            ),
          );

      // Enqueue child FIRST in time, parent SECOND, to verify topological FK sort puts parents first!
      await outbox.enqueueUpsert(
        entityType: SyncEntityTypes.diaryEntry,
        entityId: diaryId,
        dependsOnEntityId: foodId,
        payload: <String, Object?>{
          'diary_date': '2026-11-30',
          'meal_slot_id': slotId,
          'food_id': foodId,
          'item_name_snapshot': 'Yogur griego',
          'quantity_g': 150.0,
          'kcal': 180.0,
          'protein_g': 15.0,
          'carbs_g': 6.0,
          'fats_g': 10.5,
        },
        baseVersion: 0,
        clientUpdatedAtMs: clock.nowUtcMs(),
      );
      clock.advance(const Duration(milliseconds: 5));
      await outbox.enqueueUpsert(
        entityType: SyncEntityTypes.foodItem,
        entityId: foodId,
        payload: <String, Object?>{
          'name': 'Yogur griego',
          'base_amount_g': 100.0,
          'serving_label': 'g',
          'kcal': 120.0,
          'protein_g': 10.0,
          'carbs_g': 4.0,
          'fats_g': 7.0,
        },
        baseVersion: 0,
        clientUpdatedAtMs: clock.nowUtcMs(),
      );
      await outbox.enqueueUpsert(
        entityType: SyncEntityTypes.userMealSlot,
        entityId: slotId,
        payload: <String, Object?>{'slot_index': 0, 'name': 'Desayuno'},
        baseVersion: 0,
        clientUpdatedAtMs: clock.nowUtcMs(),
      );

      var pushAttempts = 0;
      String? capturedFirstOpId;
      final pushedOrder = <String>[];
      final pullQueries = <Map<String, Object?>>[];

      const tieTsStr = '2026-11-30T12:00:05.555Z';
      final tieTsMs =
          DateTime.utc(2026, 11, 30, 12, 0, 5, 555).millisecondsSinceEpoch;
      const pullIdA = '01937e50-0000-7000-8000-000000000401';
      const pullIdB = '01937e50-0000-7000-8000-000000000402';

      final adapter = FakeHttpAdapter((RequestOptions options, int _) async {
        if (options.path == '/sync/push') {
          pushAttempts++;
          final body = options.data as Map<String, Object?>;
          final ops = (body['operations'] as List<Object?>)
              .cast<Map<String, Object?>>();

          if (pushAttempts == 1) {
            pushedOrder.addAll(
              ops.map((Map<String, Object?> o) => o['entity_type'] as String),
            );
            capturedFirstOpId = ops.first['operation_id'] as String;
            // Simulate drop of response after server commit on attempt 1
            throw DioException(
              requestOptions: options,
              type: DioExceptionType.connectionTimeout,
              message: 'Simulated timeout after server commit',
            );
          }

          if (pushAttempts == 2) {
            // Retry MUST preserve exact same operation_id for idempotency
            expect(ops.first['operation_id'], capturedFirstOpId);
            return jsonResponseBody(<String, Object?>{
              'results': ops
                  .map(
                    (Map<String, Object?> o) => <String, Object?>{
                      'operation_id': o['operation_id'],
                      'entity_id': o['entity_id'],
                      'status': o['operation_id'] == capturedFirstOpId
                          ? 'duplicate_ignored'
                          : 'applied',
                      'server_version': 1,
                      'server_updated_at_ms': clock.nowUtcMs(),
                      'error_code': null,
                      'server_snapshot': null,
                    },
                  )
                  .toList(growable: false),
              'server_time_ms': clock.nowUtcMs(),
            });
          }

          // Attempt 3: stale_conflict on weightId
          return jsonResponseBody(<String, Object?>{
            'results': ops
                .map(
                  (Map<String, Object?> o) => <String, Object?>{
                    'operation_id': o['operation_id'],
                    'entity_id': o['entity_id'],
                    'status': 'stale_conflict',
                    'server_version': 4,
                    'server_updated_at_ms': tieTsMs + 1000,
                    'error_code': null,
                    'server_snapshot': <String, Object?>{
                      'id': weightId,
                      'weight_kg': 77.7,
                      'logged_date': '2026-11-30',
                      'recorded_at_ms': tieTsMs + 1000,
                      'context_tag': 'morning',
                      'note': 'Server wins',
                      'external_source': 'manual',
                      'version': 4,
                      'created_at_ms': tieTsMs,
                      'updated_at_ms': tieTsMs + 1000,
                      'deleted_at_ms': null,
                    },
                  },
                )
                .toList(growable: false),
            'server_time_ms': tieTsMs + 1000,
          });
        }

        if (options.path == '/sync/pull') {
          pullQueries.add(Map<String, Object?>.from(options.queryParameters));
          final cursorId = options.queryParameters['cursor_id'];
          if (cursorId == null) {
            // Page 1 ends at tieTsStr + pullIdA with has_more: true
            return jsonResponseBody(<String, Object?>{
              'changes': <Map<String, Object?>>[
                <String, Object?>{
                  'entity_type': 'weight_entry',
                  'entity_id': pullIdA,
                  'version': 1,
                  'updated_at': tieTsStr,
                  'updated_at_ms': tieTsMs,
                  'deleted_at_ms': null,
                  'is_deleted': false,
                  'data': <String, Object?>{
                    'id': pullIdA,
                    'weight_kg': 64.0,
                    'logged_date': '2026-11-30',
                    'recorded_at_ms': tieTsMs,
                    'context_tag': 'fasted',
                    'note': null,
                    'external_source': 'manual',
                    'version': 1,
                    'created_at_ms': tieTsMs,
                    'updated_at_ms': tieTsMs,
                    'deleted_at_ms': null,
                  },
                },
              ],
              'next_cursor_ts': tieTsStr,
              'next_cursor_id': pullIdA,
              'has_more': true,
              'server_time_ms': tieTsMs,
            });
          }

          // Page 2 shares EXACT same millisecond tieTsStr, distinguished by cursor_id == pullIdA,
          // and includes a soft-delete tombstone for pullIdA!
          expect(options.queryParameters['since'], tieTsStr);
          expect(cursorId, pullIdA);
          return jsonResponseBody(<String, Object?>{
            'changes': <Map<String, Object?>>[
              <String, Object?>{
                'entity_type': 'weight_entry',
                'entity_id': pullIdB,
                'version': 1,
                'updated_at': tieTsStr,
                'updated_at_ms': tieTsMs,
                'deleted_at_ms': null,
                'is_deleted': false,
                'data': <String, Object?>{
                  'id': pullIdB,
                  'weight_kg': 63.8,
                  'logged_date': '2026-11-30',
                  'recorded_at_ms': tieTsMs,
                  'context_tag': 'evening',
                  'note': 'Same ms tie-breaker',
                  'external_source': 'manual',
                  'version': 1,
                  'created_at_ms': tieTsMs,
                  'updated_at_ms': tieTsMs,
                  'deleted_at_ms': null,
                },
              },
              <String, Object?>{
                'entity_type': 'weight_entry',
                'entity_id': pullIdA,
                'version': 2,
                'updated_at': '2026-11-30T12:00:05.556Z',
                'updated_at_ms': tieTsMs + 1,
                'deleted_at_ms': tieTsMs + 1,
                'is_deleted': true,
                'data': null,
              },
            ],
            'next_cursor_ts': '2026-11-30T12:00:05.556Z',
            'next_cursor_id': pullIdA,
            'has_more': false,
            'server_time_ms': tieTsMs + 1,
          });
        }

        throw StateError('Unexpected path ${options.path}');
      });

      final dio = createIronDioClient(
        baseUrl: 'http://localhost:8080/api/v1',
        tokenStorage: tokenStorage,
        sessionLifecycle: lifecycle,
        httpClientAdapter: adapter,
      );
      addTearDown(dio.close);

      final engine = SyncEngine(
        db: db,
        dio: dio,
        tokenStorage: tokenStorage,
        connectivity: connectivity,
        clock: clock,
        sessionLifecycle: lifecycle,
        outboxManager: outbox,
        pullPageLimit: 1,
      );
      addTearDown(engine.dispose);

      // 1. First push fails -> ops revert to PENDING with exact same operation_id
      await expectLater(engine.push(), throwsA(isA<ApiFailure>()));
      expect(await db.watchPendingOutboxCount().first, 3);
      // Verify parents came before diary_entry!
      expect(pushedOrder.indexOf(SyncEntityTypes.foodItem),
          lessThan(pushedOrder.indexOf(SyncEntityTypes.diaryEntry)));
      expect(pushedOrder.indexOf(SyncEntityTypes.userMealSlot),
          lessThan(pushedOrder.indexOf(SyncEntityTypes.diaryEntry)));

      // 2. Retry push + pull keyset pagination
      final syncRes = await engine.syncNow();
      expect(syncRes.pushedDuplicateIgnored, 1);
      expect(syncRes.pushedApplied, 2);
      expect(syncRes.pulledChanges, 3);
      expect(await db.watchPendingOutboxCount().first, 0);

      // Verify keyset cursor_ts (.SSSZ) + cursor_id persisted in SyncMetadata
      final meta = await (db.select(db.syncMetadata)
            ..where(
              ($SyncMetadataTable t) =>
                  t.streamKey.equals(SyncStreamKeys.userSync),
            ))
          .getSingle();
      expect(meta.cursorTs, '2026-11-30T12:00:05.556Z');
      expect(meta.cursorId, pullIdA);
      expect(pullQueries.length, 2);
      expect(pullQueries[1]['since'], tieTsStr);
      expect(pullQueries[1]['cursor_id'], pullIdA);

      // Verify pullIdA was soft-deleted via tombstone while pullIdB remains active
      final activeWeights = await (db.select(db.localWeightEntries)
            ..where(($LocalWeightEntriesTable t) => t.deletedAtMs.isNull()))
          .get();
      expect(activeWeights.map((LocalWeightEntry e) => e.id), <String>[pullIdB]);

      final deletedRow = await (db.select(db.localWeightEntries)
            ..where(($LocalWeightEntriesTable t) => t.id.equals(pullIdA)))
          .getSingle();
      expect(deletedRow.deletedAtMs, tieTsMs + 1);
      expect(deletedRow.version, 2);

      // 3. Stale conflict on push reconciles local Drift row with server snapshot
      await db.into(db.localWeightEntries).insert(
            LocalWeightEntriesCompanion.insert(
              id: weightId,
              userId: userId,
              weightKg: 81.0,
              loggedDateIso: '2026-11-30',
              recordedAtMs: tieTsMs,
              createdAtMs: tieTsMs,
              updatedAtMs: tieTsMs,
            ),
          );
      await outbox.enqueueUpsert(
        entityType: SyncEntityTypes.weightEntry,
        entityId: weightId,
        payload: <String, Object?>{
          'weight_kg': 81.0,
          'logged_date': '2026-11-30',
          'recorded_at_ms': tieTsMs,
          'context_tag': 'fasted',
        },
        baseVersion: 1,
        clientUpdatedAtMs: tieTsMs,
      );

      final conflictRes = await engine.push();
      expect(conflictRes.pushedStaleConflicts, 1);
      expect(await db.watchPendingOutboxCount().first, 0);

      final reconciled = await (db.select(db.localWeightEntries)
            ..where(($LocalWeightEntriesTable t) => t.id.equals(weightId)))
          .getSingle();
      expect(reconciled.weightKg, 77.7);
      expect(reconciled.version, 4);
      expect(reconciled.note, 'Server wins');
    },
  );

  test(
    'OutboxManager compacts consecutive offline edits and purges unsynced create + dependent children on delete',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final outbox = OutboxManager(db);

      const sessionId = '01937e50-0000-7000-8000-000000000501';
      const setId = '01937e50-0000-7000-8000-000000000502';

      await outbox.enqueueUpsert(
        entityType: SyncEntityTypes.workoutSession,
        entityId: sessionId,
        payload: <String, Object?>{'title': 'Push A'},
        baseVersion: 0,
        clientUpdatedAtMs: 1000,
      );
      await outbox.enqueueUpsert(
        entityType: SyncEntityTypes.workoutSession,
        entityId: sessionId,
        payload: <String, Object?>{'title': 'Push A (Editado)'},
        baseVersion: 0,
        clientUpdatedAtMs: 2000,
      );
      await outbox.enqueueUpsert(
        entityType: SyncEntityTypes.workoutSet,
        entityId: setId,
        dependsOnEntityId: sessionId,
        payload: <String, Object?>{'session_id': sessionId, 'weight_kg': 100},
        baseVersion: 0,
        clientUpdatedAtMs: 2100,
      );

      expect(await db.watchPendingOutboxCount().first, 2);

      // Deleting unsynced parent session purges both session & dependent set from outbox
      await outbox.enqueueDelete(
        entityType: SyncEntityTypes.workoutSession,
        entityId: sessionId,
        baseVersion: 1,
        clientUpdatedAtMs: 3000,
      );
      expect(await db.watchPendingOutboxCount().first, 0);
    },
  );

  test(
    'SyncEngine mutex prevents parallel syncs, auto-syncs on reconnect, and cancels timers/streams on dispose',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final clock = FakeIronClock(DateTime.utc(2026, 11, 30, 14, 0, 0, 0));
      final tokenStorage = InMemoryTokenStorage();
      await tokenStorage.writeTokens(
        const AuthTokens(
          accessToken: 'access-1',
          refreshToken: 'refresh-123456789012345678901234567890',
          expiresAtMs: 1764600000000,
          userId: userId,
        ),
      );
      final connectivity = NetworkConnectivityMonitor(initialOnline: false);
      addTearDown(connectivity.dispose);
      final lifecycle = SessionLifecycleManager(
        tokenStorage: tokenStorage,
        db: db,
      );
      addTearDown(lifecycle.dispose);

      var pullNetworkCalls = 0;
      final adapter = FakeHttpAdapter((RequestOptions options, int _) async {
        if (options.path == '/sync/pull') {
          pullNetworkCalls++;
          await Future<void>.delayed(const Duration(milliseconds: 30));
          return jsonResponseBody(<String, Object?>{
            'changes': <Object?>[],
            'next_cursor_ts': null,
            'next_cursor_id': null,
            'has_more': false,
            'server_time_ms': clock.nowUtcMs(),
          });
        }
        return jsonResponseBody(<String, Object?>{
          'results': <Object?>[],
          'server_time_ms': clock.nowUtcMs(),
        });
      });

      final dio = createIronDioClient(
        baseUrl: 'http://localhost:8080/api/v1',
        tokenStorage: tokenStorage,
        sessionLifecycle: lifecycle,
        httpClientAdapter: adapter,
      );
      addTearDown(dio.close);

      final engine = SyncEngine(
        db: db,
        dio: dio,
        tokenStorage: tokenStorage,
        connectivity: connectivity,
        clock: clock,
        sessionLifecycle: lifecycle,
        initialBackoff: const Duration(milliseconds: 40),
        outboxDebounce: const Duration(milliseconds: 20),
      );

      await engine.start();

      // Offline -> skippedOffline
      final offlineRes = await engine.syncNow();
      expect(offlineRes.skippedOffline, isTrue);

      // Transition to online triggers background sync
      connectivity.emitForTest(true);
      await Future<void>.delayed(const Duration(milliseconds: 60));
      expect(pullNetworkCalls, 1);

      // Mutex: two concurrent syncNow calls -> second returns skippedBusy
      final concurrent = await Future.wait<SyncRunResult>(
        <Future<SyncRunResult>>[engine.syncNow(), engine.syncNow()],
      );
      expect(
        concurrent.where((SyncRunResult r) => r.skippedBusy).length,
        1,
      );

      await engine.dispose();
    },
  );
}
