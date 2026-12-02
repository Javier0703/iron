import 'package:drift/drift.dart';
import 'package:iron_mobile/core/database/app_database.dart';
import 'package:iron_mobile/core/sync/outbox_manager.dart';
import 'package:iron_mobile/core/sync/sync_constants.dart';
import 'package:iron_mobile/core/time/iron_clock.dart';
import 'package:iron_mobile/features/users/domain/entities/user_entities.dart';
import 'package:uuid/uuid.dart';

/// Input item for replacing/reordering the user's 2..8 daily meal slots.
final class MealSlotDraft {
  const MealSlotDraft({
    this.id,
    required this.slotIndex,
    required this.name,
  });

  final String? id;
  final int slotIndex;
  final String name;
}

/// Offline-first Drift repository for configurable daily meal slots (2..8).
final class UserMealSlotsRepository {
  UserMealSlotsRepository({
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

  /// Reactive Drift stream of active daily meal slots ordered by `slotIndex ASC`.
  Stream<List<UserMealSlotEntity>> watchMealSlots(String userId) {
    return (_db.select(_db.localUserMealSlots)
          ..where(
            ($LocalUserMealSlotsTable t) =>
                t.userId.equals(userId) & t.deletedAtMs.isNull(),
          )
          ..orderBy(<OrderingTerm Function($LocalUserMealSlotsTable)>[
            ($LocalUserMealSlotsTable t) => OrderingTerm.asc(t.slotIndex),
          ]))
        .watch()
        .map(
          (List<LocalUserMealSlot> rows) =>
              rows.map(_mapRow).toList(growable: false),
        );
  }

  /// Atomically replaces the user's `2..8` daily meal slots in Drift and `sync_outbox`.
  Future<List<UserMealSlotEntity>> replaceMealSlots(
    String userId,
    List<MealSlotDraft> drafts,
  ) async {
    if (drafts.length < 2 || drafts.length > 8) {
      throw const DomainValidationFailure(
        field: 'items',
        message: 'Meal slots must contain between 2 and 8 items.',
      );
    }

    final seenIds = <String>{};
    final seenIndices = <int>{};
    final normalized = <({String id, int slotIndex, String name})>[];

    for (final draft in drafts) {
      if (draft.slotIndex < 0 || draft.slotIndex > 7) {
        throw const DomainValidationFailure(
          field: 'slot_index',
          message: 'slot_index must be between 0 and 7.',
        );
      }
      if (!seenIndices.add(draft.slotIndex)) {
        throw const DomainValidationFailure(
          field: 'slot_index',
          message: 'Duplicate slot_index in meal slots.',
        );
      }
      final trimmedName = draft.name.trim();
      if (trimmedName.isEmpty || trimmedName.length > 40) {
        throw const DomainValidationFailure(
          field: 'name',
          message: 'Meal slot name must be between 1 and 40 characters.',
        );
      }
      final id = (draft.id != null && draft.id!.trim().isNotEmpty)
          ? draft.id!.trim()
          : _uuid.v7();
      if (!seenIds.add(id)) {
        throw const DomainValidationFailure(
          field: 'id',
          message: 'Duplicate meal slot id.',
        );
      }
      normalized.add((id: id, slotIndex: draft.slotIndex, name: trimmedName));
    }

    final nowMs = _clock.nowUtcMs();

    return _db.transaction(() async {
      final existingRows = await (_db.select(_db.localUserMealSlots)
            ..where(
              ($LocalUserMealSlotsTable t) =>
                  t.userId.equals(userId) & t.deletedAtMs.isNull(),
            ))
          .get();

      final existingById = <String, LocalUserMealSlot>{
        for (final row in existingRows) row.id: row,
      };
      final incomingIds = normalized.map((e) => e.id).toSet();

      // Soft-delete removed slots first so unique active slot_index constraints stay clean.
      for (final old in existingRows) {
        if (incomingIds.contains(old.id)) {
          continue;
        }
        await (_db.update(_db.localUserMealSlots)
              ..where(($LocalUserMealSlotsTable t) => t.id.equals(old.id)))
            .write(
          LocalUserMealSlotsCompanion(
            deletedAtMs: Value<int?>(nowMs),
            updatedAtMs: Value<int>(nowMs),
            version: Value<int>(old.version + 1),
          ),
        );
        await _outbox.enqueueDelete(
          entityType: SyncEntityTypes.userMealSlot,
          entityId: old.id,
          baseVersion: old.version,
          clientUpdatedAtMs: nowMs,
        );
      }

      for (final slot in normalized) {
        final prev = existingById[slot.id];
        final createdAtMs = prev?.createdAtMs ?? nowMs;
        final baseVersion = prev?.version ?? 0;
        final nextVersion = prev != null ? prev.version + 1 : 1;

        await _db.into(_db.localUserMealSlots).insertOnConflictUpdate(
              LocalUserMealSlotsCompanion(
                id: Value<String>(slot.id),
                userId: Value<String>(userId),
                slotIndex: Value<int>(slot.slotIndex),
                name: Value<String>(slot.name),
                version: Value<int>(nextVersion),
                createdAtMs: Value<int>(createdAtMs),
                updatedAtMs: Value<int>(nowMs),
                deletedAtMs: const Value<int?>(null),
              ),
            );

        await _outbox.enqueueUpsert(
          entityType: SyncEntityTypes.userMealSlot,
          entityId: slot.id,
          payload: <String, Object?>{
            'id': slot.id,
            'slot_index': slot.slotIndex,
            'name': slot.name,
            'created_at_ms': createdAtMs,
          },
          baseVersion: baseVersion,
          clientUpdatedAtMs: nowMs,
        );
      }

      final activeRows = await (_db.select(_db.localUserMealSlots)
            ..where(
              ($LocalUserMealSlotsTable t) =>
                  t.userId.equals(userId) & t.deletedAtMs.isNull(),
            )
            ..orderBy(<OrderingTerm Function($LocalUserMealSlotsTable)>[
              ($LocalUserMealSlotsTable t) => OrderingTerm.asc(t.slotIndex),
            ]))
          .get();

      return activeRows.map(_mapRow).toList(growable: false);
    });
  }

  /// Ensures the user has at least the 4 canonical default meal slots
  /// (`Desayuno`, `Comida`, `Merienda`, `Cena`) when no active slots exist locally.
  Future<List<UserMealSlotEntity>> ensureDefaultMealSlots(String userId) async {
    return _db.transaction(() async {
      final activeRows = await (_db.select(_db.localUserMealSlots)
            ..where(
              ($LocalUserMealSlotsTable t) =>
                  t.userId.equals(userId) & t.deletedAtMs.isNull(),
            )
            ..orderBy(<OrderingTerm Function($LocalUserMealSlotsTable)>[
              ($LocalUserMealSlotsTable t) => OrderingTerm.asc(t.slotIndex),
            ]))
          .get();
      if (activeRows.isNotEmpty) {
        return activeRows.map(_mapRow).toList(growable: false);
      }

      const defaultNames = <String>[
        'Desayuno',
        'Comida',
        'Merienda',
        'Cena',
      ];
      final nowMs = _clock.nowUtcMs();
      for (var i = 0; i < defaultNames.length; i++) {
        final slotId = _uuid.v7();
        final name = defaultNames[i];
        await _db.into(_db.localUserMealSlots).insert(
              LocalUserMealSlotsCompanion.insert(
                id: slotId,
                userId: userId,
                slotIndex: i,
                name: name,
                version: const Value<int>(1),
                createdAtMs: nowMs,
                updatedAtMs: nowMs,
              ),
            );
        await _outbox.enqueueUpsert(
          entityType: SyncEntityTypes.userMealSlot,
          entityId: slotId,
          payload: <String, Object?>{
            'id': slotId,
            'slot_index': i,
            'name': name,
            'created_at_ms': nowMs,
          },
          baseVersion: 0,
          clientUpdatedAtMs: nowMs,
        );
      }

      final seededRows = await (_db.select(_db.localUserMealSlots)
            ..where(
              ($LocalUserMealSlotsTable t) =>
                  t.userId.equals(userId) & t.deletedAtMs.isNull(),
            )
            ..orderBy(<OrderingTerm Function($LocalUserMealSlotsTable)>[
              ($LocalUserMealSlotsTable t) => OrderingTerm.asc(t.slotIndex),
            ]))
          .get();
      return seededRows.map(_mapRow).toList(growable: false);
    });
  }

  UserMealSlotEntity _mapRow(LocalUserMealSlot row) {
    return UserMealSlotEntity(
      id: row.id,
      userId: row.userId,
      slotIndex: row.slotIndex,
      name: row.name,
      version: row.version,
      createdAtMs: row.createdAtMs,
      updatedAtMs: row.updatedAtMs,
    );
  }
}
