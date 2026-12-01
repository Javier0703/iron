import 'dart:async';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart' show Value;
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
import 'package:iron_mobile/core/sync/sync_entity_applier.dart';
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

  test(
    'SyncEngine reconciles singleton canonical IDs without duplicating rows, retargets outbox, and preserves bmr_kcal when omitted (C-02)',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final clock = FakeIronClock(DateTime.utc(2026, 12, 1, 10, 0, 0, 0));
      final tokenStorage = InMemoryTokenStorage();
      await tokenStorage.writeTokens(
        const AuthTokens(
          accessToken: 'access-1',
          refreshToken: 'refresh-123456789012345678901234567890',
          expiresAtMs: 1764700000000,
          userId: userId,
        ),
      );
      final connectivity = NetworkConnectivityMonitor(initialOnline: true);
      addTearDown(connectivity.dispose);
      final outbox = OutboxManager(db);

      const provPrefId = '01937e50-0000-7000-8000-000000009001';
      const canonPrefId = '01937e50-0000-7000-8000-000000000010';
      const provGoalId = '01937e50-0000-7000-8000-000000009002';
      const canonGoalId = '01937e50-0000-7000-8000-000000000020';
      final tsMs = clock.nowUtcMs();

      await db.into(db.localUsers).insert(
            LocalUsersCompanion.insert(
              id: userId,
              email: 'elena@iron.app',
              handle: 'elena456',
              displayName: 'Elena',
              createdAtMs: tsMs,
              updatedAtMs: tsMs,
            ),
          );
      await db.into(db.localUserPreferences).insert(
            LocalUserPreferencesCompanion.insert(
              id: provPrefId,
              userId: userId,
              createdAtMs: tsMs,
              updatedAtMs: tsMs,
            ),
          );
      await db.into(db.localNutritionGoals).insert(
            LocalNutritionGoalsCompanion.insert(
              id: provGoalId,
              userId: userId,
              targetKcal: 2100,
              maintenanceKcal: 2300,
              proteinPct: 30,
              carbsPct: 40,
              fatsPct: 30,
              bmrKcal: const Value<int?>(1540),
              createdAtMs: tsMs,
              updatedAtMs: tsMs,
            ),
          );

      // Pending outbox mutations referencing provisional IDs with OLDER timestamps
      await outbox.enqueueUpsert(
        entityType: SyncEntityTypes.userPreferences,
        entityId: provPrefId,
        payload: <String, Object?>{'weight_unit': 'kg'},
        baseVersion: 0,
        clientUpdatedAtMs: tsMs,
      );
      await outbox.enqueueUpsert(
        entityType: SyncEntityTypes.nutritionGoal,
        entityId: provGoalId,
        payload: <String, Object?>{'target_kcal': 2100},
        baseVersion: 0,
        clientUpdatedAtMs: tsMs,
      );

      final serverTsMs = tsMs + 2000;
      final serverTsIso = DateTime.fromMillisecondsSinceEpoch(
        serverTsMs,
        isUtc: true,
      ).toIso8601String();

      final adapter = FakeHttpAdapter((RequestOptions options, int _) async {
        if (options.path == '/sync/pull') {
          return jsonResponseBody(<String, Object?>{
            'changes': <Map<String, Object?>>[
              <String, Object?>{
                'entity_type': 'user_preferences',
                'entity_id': canonPrefId,
                'version': 2,
                'updated_at': serverTsIso,
                'updated_at_ms': serverTsMs,
                'deleted_at_ms': null,
                'is_deleted': false,
                'data': <String, Object?>{
                  'id': canonPrefId,
                  'weight_unit': 'lb',
                  'height_unit': 'ft_in',
                  'food_unit': 'oz',
                  'energy_unit': 'kj',
                  'water_unit': 'fl_oz',
                  'decimal_separator': 'dot',
                },
              },
              <String, Object?>{
                'entity_type': 'nutrition_goal',
                'entity_id': canonGoalId,
                'version': 3,
                'updated_at': serverTsIso,
                'updated_at_ms': serverTsMs,
                'deleted_at_ms': null,
                'is_deleted': false,
                'data': <String, Object?>{
                  'id': canonGoalId,
                  'target_kcal': 2450,
                  'maintenance_kcal': 2450,
                  'diet_type': 'balanced',
                  'protein_pct': 30,
                  'carbs_pct': 45,
                  'fats_pct': 25,
                  'bmr_kcal': 1610,
                },
              },
            ],
            'next_cursor_ts': serverTsIso,
            'next_cursor_id': canonGoalId,
            'has_more': false,
            'server_time_ms': serverTsMs,
          });
        }
        return jsonResponseBody(<String, Object?>{
          'results': <Object?>[],
          'server_time_ms': serverTsMs,
        });
      });

      final dio = createIronDioClient(
        baseUrl: 'http://localhost:8080/api/v1',
        tokenStorage: tokenStorage,
        httpClientAdapter: adapter,
      );
      addTearDown(dio.close);

      final engine = SyncEngine(
        db: db,
        dio: dio,
        tokenStorage: tokenStorage,
        connectivity: connectivity,
        clock: clock,
        outboxManager: outbox,
      );
      addTearDown(engine.dispose);

      final pullRes = await engine.pull();
      expect(pullRes.pulledChanges, 2);

      // Zero duplicate singleton rows; canonical UUIDs adopted
      final prefsRows = await db.select(db.localUserPreferences).get();
      expect(prefsRows, hasLength(1));
      expect(prefsRows.single.id, canonPrefId);
      expect(prefsRows.single.weightUnit, 'lb');

      final goalRows = await db.select(db.localNutritionGoals).get();
      expect(goalRows, hasLength(1));
      expect(goalRows.single.id, canonGoalId);
      expect(goalRows.single.bmrKcal, 1610);

      // Pending outbox retargeted from provisional IDs to canonical IDs
      final outboxRows = await db.select(db.syncOutbox).get();
      expect(
        outboxRows.map((SyncOutboxData r) => r.entityId).toSet(),
        equals(<String>{canonPrefId, canonGoalId}),
      );

      // Authoritative snapshot omitting bmr_kcal preserves existing bmrKcal (1610)
      await db.transaction(() async {
        await outbox.enqueueUpsert(
          entityType: SyncEntityTypes.nutritionGoal,
          entityId: canonGoalId,
          payload: <String, Object?>{'target_kcal': 2450},
          baseVersion: 3,
          clientUpdatedAtMs: serverTsMs + 10,
        );
      });
      await SyncEntityApplier(db, outbox).applyAuthoritativeSnapshot(
        entityType: SyncEntityTypes.nutritionGoal,
        entityId: canonGoalId,
        snapshot: <String, Object?>{
          'id': canonGoalId,
          'target_kcal': 2500,
          'maintenance_kcal': 2500,
          'diet_type': 'balanced',
          'protein_pct': 30,
          'carbs_pct': 45,
          'fats_pct': 25,
        },
        userId: userId,
        serverVersion: 4,
        serverUpdatedAtMs: serverTsMs + 20,
      );
      final afterOmitBmr = await db.select(db.localNutritionGoals).get();
      expect(afterOmitBmr.single.targetKcal, 2500);
      expect(afterOmitBmr.single.bmrKcal, 1610);
    },
  );

  test(
    'SyncEngine preserves newer local pending outbox edit on push stale_conflict (A-05)',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final clock = FakeIronClock(DateTime.utc(2026, 12, 1, 11, 0, 0, 0));
      final tokenStorage = InMemoryTokenStorage();
      await tokenStorage.writeTokens(
        const AuthTokens(
          accessToken: 'access-1',
          refreshToken: 'refresh-123456789012345678901234567890',
          expiresAtMs: 1764700000000,
          userId: userId,
        ),
      );
      final connectivity = NetworkConnectivityMonitor(initialOnline: true);
      addTearDown(connectivity.dispose);
      final outbox = OutboxManager(db);

      const weightId = '01937e50-0000-7000-8000-000000009011';
      final t1 = clock.nowUtcMs();

      await db.into(db.localWeightEntries).insert(
            LocalWeightEntriesCompanion.insert(
              id: weightId,
              userId: userId,
              weightKg: 70.0,
              loggedDateIso: '2026-12-01',
              recordedAtMs: t1,
              createdAtMs: t1,
              updatedAtMs: t1,
            ),
          );
      await outbox.enqueueUpsert(
        entityType: SyncEntityTypes.weightEntry,
        entityId: weightId,
        payload: <String, Object?>{
          'weight_kg': 70.0,
          'logged_date': '2026-12-01',
          'recorded_at_ms': t1,
        },
        baseVersion: 1,
        clientUpdatedAtMs: t1,
      );

      final tLocalNewer = t1 + 5000;
      final adapter = FakeHttpAdapter((RequestOptions options, int _) async {
        expect(options.path, '/sync/push');
        final data = options.data as Map<String, Object?>;
        final ops = (data['operations'] as List<Object?>).cast<Map<String, Object?>>();

        // Simulate user editing the weight locally AFTER the batch left the client
        // with a timestamp newer than server_updated_at_ms!
        await (db.update(db.localWeightEntries)
              ..where(($LocalWeightEntriesTable t) => t.id.equals(weightId)))
            .write(
          LocalWeightEntriesCompanion(
            weightKg: const Value<double>(72.5),
            updatedAtMs: Value<int>(tLocalNewer),
          ),
        );
        await outbox.enqueueUpsert(
          entityType: SyncEntityTypes.weightEntry,
          entityId: weightId,
          payload: <String, Object?>{
            'weight_kg': 72.5,
            'logged_date': '2026-12-01',
            'recorded_at_ms': tLocalNewer,
          },
          baseVersion: 1,
          clientUpdatedAtMs: tLocalNewer,
        );

        return jsonResponseBody(<String, Object?>{
          'results': <Map<String, Object?>>[
            <String, Object?>{
              'operation_id': ops.first['operation_id'],
              'entity_id': weightId,
              'status': 'stale_conflict',
              'server_version': 3,
              'server_updated_at_ms': t1 + 1000,
              'server_snapshot': <String, Object?>{
                'id': weightId,
                'weight_kg': 68.0,
                'logged_date': '2026-12-01',
                'recorded_at_ms': t1 + 1000,
                'version': 3,
                'created_at_ms': t1,
                'updated_at_ms': t1 + 1000,
                'deleted_at_ms': null,
              },
            },
          ],
          'server_time_ms': t1 + 1000,
        });
      });

      final dio = createIronDioClient(
        baseUrl: 'http://localhost:8080/api/v1',
        tokenStorage: tokenStorage,
        httpClientAdapter: adapter,
      );
      addTearDown(dio.close);

      final engine = SyncEngine(
        db: db,
        dio: dio,
        tokenStorage: tokenStorage,
        connectivity: connectivity,
        clock: clock,
        outboxManager: outbox,
      );
      addTearDown(engine.dispose);

      await engine.push();

      final row = await (db.select(db.localWeightEntries)
            ..where(($LocalWeightEntriesTable t) => t.id.equals(weightId)))
          .getSingle();
      expect(row.weightKg, 72.5);
    },
  );

  test(
    'SyncEngine.stop() during in-flight /sync/pull cancels request and writes zero rows/cursors (C-03)',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final clock = FakeIronClock(DateTime.utc(2026, 12, 1, 12, 0, 0, 0));
      final tokenStorage = InMemoryTokenStorage();
      await tokenStorage.writeTokens(
        const AuthTokens(
          accessToken: 'access-1',
          refreshToken: 'refresh-123456789012345678901234567890',
          expiresAtMs: 1764700000000,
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

      final pullStarted = Completer<void>();
      final releasePull = Completer<void>();
      final nowMs = clock.nowUtcMs();
      final nowIso = DateTime.fromMillisecondsSinceEpoch(
        nowMs,
        isUtc: true,
      ).toIso8601String();

      final adapter = FakeHttpAdapter((RequestOptions options, int _) async {
        expect(options.path, '/sync/pull');
        if (!pullStarted.isCompleted) {
          pullStarted.complete();
        }
        await releasePull.future;
        return jsonResponseBody(<String, Object?>{
          'changes': <Map<String, Object?>>[
            <String, Object?>{
              'entity_type': 'weight_entry',
              'entity_id': '01937e50-0000-7000-8000-000000009099',
              'version': 1,
              'updated_at': nowIso,
              'updated_at_ms': nowMs,
              'deleted_at_ms': null,
              'is_deleted': false,
              'data': <String, Object?>{
                'id': '01937e50-0000-7000-8000-000000009099',
                'weight_kg': 75.0,
                'logged_date': '2026-12-01',
                'recorded_at_ms': nowMs,
              },
            },
          ],
          'next_cursor_ts': nowIso,
          'next_cursor_id': '01937e50-0000-7000-8000-000000009099',
          'has_more': false,
          'server_time_ms': nowMs,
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
      );
      addTearDown(engine.dispose);
      await engine.start();

      final pullFuture = engine.pull();
      await pullStarted.future;

      await lifecycle.revokeSessionAndPurge();
      releasePull.complete();

      final result = await pullFuture;
      expect(result.skippedUnauthenticated, isTrue);
      expect(await db.select(db.localWeightEntries).get(), isEmpty);
      expect(await db.select(db.syncMetadata).get(), isEmpty);
    },
  );

  test(
    'SyncEngine reverting failed /sync/push waits for exponential backoff instead of looping at outboxDebounce',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final clock = FakeIronClock(DateTime.utc(2026, 12, 1, 13, 0, 0, 0));
      final tokenStorage = InMemoryTokenStorage();
      await tokenStorage.writeTokens(
        const AuthTokens(
          accessToken: 'access-1',
          refreshToken: 'refresh-123456789012345678901234567890',
          expiresAtMs: 1764700000000,
          userId: userId,
        ),
      );
      final connectivity = NetworkConnectivityMonitor(initialOnline: true);
      addTearDown(connectivity.dispose);
      final outbox = OutboxManager(db);

      var pushCalls = 0;
      final adapter = FakeHttpAdapter((RequestOptions options, int _) async {
        if (options.path == '/sync/push') {
          pushCalls++;
          return emptyResponseBody(statusCode: 500);
        }
        return jsonResponseBody(<String, Object?>{
          'changes': <Object?>[],
          'next_cursor_ts': null,
          'next_cursor_id': null,
          'has_more': false,
          'server_time_ms': clock.nowUtcMs(),
        });
      });

      final dio = createIronDioClient(
        baseUrl: 'http://localhost:8080/api/v1',
        tokenStorage: tokenStorage,
        httpClientAdapter: adapter,
      );
      addTearDown(dio.close);

      final engine = SyncEngine(
        db: db,
        dio: dio,
        tokenStorage: tokenStorage,
        connectivity: connectivity,
        clock: clock,
        outboxManager: outbox,
        outboxDebounce: const Duration(milliseconds: 20),
        initialBackoff: const Duration(milliseconds: 400),
      );
      addTearDown(engine.dispose);
      await engine.start();

      await outbox.enqueueUpsert(
        entityType: SyncEntityTypes.weightEntry,
        entityId: '01937e50-0000-7000-8000-000000009088',
        payload: <String, Object?>{
          'weight_kg': 70.0,
          'logged_date': '2026-12-01',
          'recorded_at_ms': clock.nowUtcMs(),
        },
        baseVersion: 0,
        clientUpdatedAtMs: clock.nowUtcMs(),
      );

      // Wait longer than outboxDebounce (20ms) x 6, but shorter than initialBackoff (400ms):
      // pushCalls must stay at 1 (no tight 20ms retry storm).
      await Future<void>.delayed(const Duration(milliseconds: 160));
      expect(pushCalls, 1);

      final pendingRows = await db.select(db.syncOutbox).get();
      expect(pendingRows, hasLength(1));
      expect(pendingRows.single.status, SyncOutboxStatus.pending);
      expect(pendingRows.single.retryCount, 1);
    },
  );
}
