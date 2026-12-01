import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:iron_mobile/core/database/app_database.dart';
import 'package:iron_mobile/core/sync/sync_constants.dart';
import 'package:uuid/uuid.dart';

/// Transactional outbox manager with mutation compaction, orphan cleanup,
/// and topological FK ordering (Rule 03-sync-and-security).
final class OutboxManager {
  OutboxManager(
    this._db, {
    Uuid uuid = const Uuid(),
  }) : _uuid = uuid;

  final AppDatabase _db;
  final Uuid _uuid;

  /// Enqueues or compacts a `PENDING` `UPSERT` operation inside a SQLite transaction.
  Future<void> enqueueUpsert({
    required String entityType,
    required String entityId,
    required Map<String, Object?> payload,
    required int baseVersion,
    required int clientUpdatedAtMs,
    String? dependsOnEntityId,
  }) async {
    await _db.transaction(() async {
      final pendingRows = await (_db.select(_db.syncOutbox)
            ..where(
              ($SyncOutboxTable t) =>
                  t.entityType.equals(entityType) &
                  t.entityId.equals(entityId) &
                  t.status.equals(SyncOutboxStatus.pending),
            )
            ..orderBy(<OrderingTerm Function($SyncOutboxTable)>[
              ($SyncOutboxTable t) => OrderingTerm.asc(t.clientUpdatedAtMs),
            ]))
          .get();

      final encodedPayload = jsonEncode(payload);

      if (pendingRows.isNotEmpty) {
        final primary = pendingRows.first;
        // Preserve original baseVersion so offline-created records (baseVersion == 0)
        // retain baseVersion 0 across consecutive local edits before first sync.
        final effectiveBaseVersion = primary.baseVersion;
        if (pendingRows.length > 1) {
          final extraIds =
              pendingRows.skip(1).map((SyncOutboxData r) => r.operationId).toList();
          await (_db.delete(_db.syncOutbox)
                ..where(($SyncOutboxTable t) => t.operationId.isIn(extraIds)))
              .go();
        }
        await (_db.update(_db.syncOutbox)
              ..where(
                ($SyncOutboxTable t) =>
                    t.operationId.equals(primary.operationId),
              ))
            .write(
          SyncOutboxCompanion(
            opType: const Value<String>(SyncOpTypes.upsert),
            dependsOnEntityId: Value<String?>(
              dependsOnEntityId ?? primary.dependsOnEntityId,
            ),
            payloadJson: Value<String>(encodedPayload),
            baseVersion: Value<int>(effectiveBaseVersion),
            clientUpdatedAtMs: Value<int>(clientUpdatedAtMs),
            retryCount: const Value<int>(0),
            lastError: const Value<String?>(null),
          ),
        );
        return;
      }

      await _db.into(_db.syncOutbox).insert(
            SyncOutboxCompanion.insert(
              operationId: _uuid.v7(),
              entityType: entityType,
              entityId: entityId,
              opType: SyncOpTypes.upsert,
              dependsOnEntityId: Value<String?>(dependsOnEntityId),
              payloadJson: encodedPayload,
              baseVersion: Value<int>(baseVersion),
              clientUpdatedAtMs: clientUpdatedAtMs,
            ),
          );
    });
  }

  /// Enqueues a soft-delete mutation or cancels an unsynced offline insert
  /// along with any dependent pending child mutations to prevent orphan FK errors.
  Future<void> enqueueDelete({
    required String entityType,
    required String entityId,
    required int baseVersion,
    required int clientUpdatedAtMs,
  }) async {
    await _db.transaction(() async {
      final pendingRows = await (_db.select(_db.syncOutbox)
            ..where(
              ($SyncOutboxTable t) =>
                  t.entityType.equals(entityType) &
                  t.entityId.equals(entityId) &
                  t.status.equals(SyncOutboxStatus.pending),
            )
            ..orderBy(<OrderingTerm Function($SyncOutboxTable)>[
              ($SyncOutboxTable t) => OrderingTerm.asc(t.clientUpdatedAtMs),
            ]))
          .get();

      final hasUnsyncedOfflineCreate = pendingRows.any(
        (SyncOutboxData row) =>
            row.opType == SyncOpTypes.upsert && row.baseVersion == 0,
      );

      if (hasUnsyncedOfflineCreate) {
        // Entity never reached the server: remove it and any pending children cleanly.
        await (_db.delete(_db.syncOutbox)
              ..where(
                ($SyncOutboxTable t) =>
                    t.entityType.equals(entityType) &
                    t.entityId.equals(entityId) &
                    t.status.equals(SyncOutboxStatus.pending),
              ))
            .go();
        await _purgePendingDependents(entityId);
        return;
      }

      final effectiveBaseVersion = pendingRows.isNotEmpty
          ? pendingRows.first.baseVersion
          : baseVersion;

      if (pendingRows.isNotEmpty) {
        final ids = pendingRows.map((SyncOutboxData r) => r.operationId).toList();
        await (_db.delete(_db.syncOutbox)
              ..where(($SyncOutboxTable t) => t.operationId.isIn(ids)))
            .go();
      }

      await _db.into(_db.syncOutbox).insert(
            SyncOutboxCompanion.insert(
              operationId: _uuid.v7(),
              entityType: entityType,
              entityId: entityId,
              opType: SyncOpTypes.delete,
              payloadJson: '{}',
              baseVersion: Value<int>(effectiveBaseVersion),
              clientUpdatedAtMs: clientUpdatedAtMs,
            ),
          );
    });
  }

  /// Resets interrupted `IN_FLIGHT` rows back to `PENDING` preserving `operationId`
  /// so retries remain 100% idempotent on `/api/v1/sync/push`.
  Future<int> resetInFlightToPending() {
    return (_db.update(_db.syncOutbox)
          ..where(
            ($SyncOutboxTable t) =>
                t.status.equals(SyncOutboxStatus.inFlight),
          ))
        .write(
      const SyncOutboxCompanion(
        status: Value<String>(SyncOutboxStatus.pending),
      ),
    );
  }

  /// Selects up to [limit] `PENDING` operations sorted in valid topological FK order.
  Future<List<SyncOutboxData>> selectOrderedPendingBatch({
    int limit = 100,
  }) async {
    final allPending = await (_db.select(_db.syncOutbox)
          ..where(
            ($SyncOutboxTable t) => t.status.equals(SyncOutboxStatus.pending),
          ))
        .get();

    if (allPending.isEmpty) {
      return const <SyncOutboxData>[];
    }

    final sorted = _topologicalSort(allPending);
    if (sorted.length <= limit) {
      return sorted;
    }
    return sorted.sublist(0, limit);
  }

  /// Marks [operationIds] as `IN_FLIGHT` before network transmission.
  Future<void> markInFlight(List<String> operationIds) async {
    if (operationIds.isEmpty) {
      return;
    }
    await (_db.update(_db.syncOutbox)
          ..where(($SyncOutboxTable t) => t.operationId.isIn(operationIds)))
        .write(
      const SyncOutboxCompanion(
        status: Value<String>(SyncOutboxStatus.inFlight),
      ),
    );
  }

  /// Reverts failed batch rows back to `PENDING` without changing `operationId`.
  Future<void> revertBatchToPending(
    List<String> operationIds, {
    required String errorMessage,
  }) async {
    if (operationIds.isEmpty) {
      return;
    }
    await _db.transaction(() async {
      final rows = await (_db.select(_db.syncOutbox)
            ..where(($SyncOutboxTable t) => t.operationId.isIn(operationIds)))
          .get();
      for (final row in rows) {
        await (_db.update(_db.syncOutbox)
              ..where(
                ($SyncOutboxTable t) => t.operationId.equals(row.operationId),
              ))
            .write(
          SyncOutboxCompanion(
            status: const Value<String>(SyncOutboxStatus.pending),
            retryCount: Value<int>(row.retryCount + 1),
            lastError: Value<String?>(errorMessage),
          ),
        );
      }
    });
  }

  /// Checks whether any `PENDING` or `IN_FLIGHT` outbox item is newer than [updatedAtMs].
  Future<bool> hasNewerLocalMutation({
    required String entityType,
    required String entityId,
    required int updatedAtMs,
  }) async {
    final rows = await (_db.select(_db.syncOutbox)
          ..where(
            ($SyncOutboxTable t) =>
                t.entityType.equals(entityType) &
                t.entityId.equals(entityId) &
                (t.status.equals(SyncOutboxStatus.pending) |
                    t.status.equals(SyncOutboxStatus.inFlight)) &
                t.clientUpdatedAtMs.isBiggerThanValue(updatedAtMs),
          )
          ..limit(1))
        .get();
    return rows.isNotEmpty;
  }

  Future<void> _purgePendingDependents(String rootEntityId) async {
    final queue = <String>[rootEntityId];
    final visited = <String>{rootEntityId};

    while (queue.isNotEmpty) {
      final parentId = queue.removeAt(0);
      final children = await (_db.select(_db.syncOutbox)
            ..where(
              ($SyncOutboxTable t) =>
                  t.dependsOnEntityId.equals(parentId) &
                  t.status.equals(SyncOutboxStatus.pending),
            ))
          .get();

      if (children.isEmpty) {
        continue;
      }

      final childOpIds = <String>[];
      for (final child in children) {
        childOpIds.add(child.operationId);
        if (visited.add(child.entityId)) {
          queue.add(child.entityId);
        }
      }

      await (_db.delete(_db.syncOutbox)
            ..where(($SyncOutboxTable t) => t.operationId.isIn(childOpIds)))
          .go();
    }
  }

  List<SyncOutboxData> _topologicalSort(List<SyncOutboxData> rows) {
    final byOpId = <String, SyncOutboxData>{
      for (final r in rows) r.operationId: r,
    };
    final upsertOpIdsByEntityId = <String, List<String>>{};
    for (final r in rows) {
      if (r.opType == SyncOpTypes.upsert) {
        upsertOpIdsByEntityId
            .putIfAbsent(r.entityId, () => <String>[])
            .add(r.operationId);
      }
    }

    final adjacency = <String, List<String>>{
      for (final r in rows) r.operationId: <String>[],
    };
    final inDegree = <String, int>{
      for (final r in rows) r.operationId: 0,
    };

    for (final child in rows) {
      final depId = child.dependsOnEntityId;
      if (depId == null || depId.isEmpty || child.opType != SyncOpTypes.upsert) {
        continue;
      }
      final parentOps = upsertOpIdsByEntityId[depId];
      if (parentOps == null) {
        continue;
      }
      for (final parentOpId in parentOps) {
        if (parentOpId == child.operationId) {
          continue;
        }
        adjacency[parentOpId]!.add(child.operationId);
        inDegree[child.operationId] = (inDegree[child.operationId] ?? 0) + 1;
      }
    }

    int compareRows(SyncOutboxData a, SyncOutboxData b) {
      final aRank = _effectiveOrderRank(a);
      final bRank = _effectiveOrderRank(b);
      if (aRank != bRank) {
        return aRank.compareTo(bRank);
      }
      if (a.clientUpdatedAtMs != b.clientUpdatedAtMs) {
        return a.clientUpdatedAtMs.compareTo(b.clientUpdatedAtMs);
      }
      return a.operationId.compareTo(b.operationId);
    }

    final ready = <SyncOutboxData>[
      for (final r in rows)
        if ((inDegree[r.operationId] ?? 0) == 0) r,
    ]..sort(compareRows);

    final result = <SyncOutboxData>[];
    final visited = <String>{};

    while (ready.isNotEmpty) {
      final current = ready.removeAt(0);
      if (!visited.add(current.operationId)) {
        continue;
      }
      result.add(current);

      final neighbors = adjacency[current.operationId] ?? const <String>[];
      var added = false;
      for (final nextOpId in neighbors) {
        final nextDeg = (inDegree[nextOpId] ?? 0) - 1;
        inDegree[nextOpId] = nextDeg;
        if (nextDeg == 0) {
          final nextRow = byOpId[nextOpId];
          if (nextRow != null) {
            ready.add(nextRow);
            added = true;
          }
        }
      }
      if (added) {
        ready.sort(compareRows);
      }
    }

    if (result.length < rows.length) {
      // Defensive fallback if an external cycle ever occurred: append remaining deterministically.
      final remaining = rows
          .where((SyncOutboxData r) => !visited.contains(r.operationId))
          .toList()
        ..sort(compareRows);
      result.addAll(remaining);
    }

    return result;
  }

  int _effectiveOrderRank(SyncOutboxData row) {
    final baseRank = SyncEntityTypes.upsertRank(row.entityType);
    if (row.opType == SyncOpTypes.delete) {
      // Apply deletions after upserts and delete children before parents.
      return 1000 + (100 - baseRank);
    }
    return baseRank;
  }
}
