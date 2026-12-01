import 'package:drift/drift.dart';
import 'package:iron_mobile/core/database/app_database.dart';
import 'package:iron_mobile/core/sync/outbox_manager.dart';
import 'package:iron_mobile/core/sync/sync_constants.dart';
import 'package:iron_mobile/core/time/iron_clock.dart';
import 'package:iron_mobile/features/users/domain/entities/user_entities.dart';
import 'package:uuid/uuid.dart';

/// Input for logging or updating a body weight entry strictly in SI `kg`.
final class UpsertWeightEntryInput {
  const UpsertWeightEntryInput({
    required this.weightKg,
    required this.loggedDateIso,
    required this.recordedAtMs,
    required this.contextTag,
    this.note,
    this.externalSource = ExternalSource.manual,
  });

  final double weightKg;
  final String loggedDateIso;
  final int recordedAtMs;
  final WeightContextTag contextTag;
  final String? note;
  final ExternalSource externalSource;
}

/// Offline-first Drift repository for body weight measurements (`kg` + context tags).
final class WeightEntriesRepository {
  WeightEntriesRepository({
    required AppDatabase db,
    required OutboxManager outbox,
    required IronClock clock,
    Uuid uuid = const Uuid(),
  })  : _db = db,
        _outbox = outbox,
        _clock = clock,
        _uuid = uuid;

  static final RegExp _isoDateRx = RegExp(r'^\d{4}-\d{2}-\d{2}$');

  final AppDatabase _db;
  final OutboxManager _outbox;
  final IronClock _clock;
  final Uuid _uuid;

  /// Reactive Drift stream of active weight entries ordered newest-first.
  Stream<List<WeightEntryEntity>> watchWeightEntries(
    String userId, {
    String? fromDateIso,
    String? toDateIso,
  }) {
    final query = _db.select(_db.localWeightEntries)
      ..where(($LocalWeightEntriesTable t) {
        var predicate = t.userId.equals(userId) & t.deletedAtMs.isNull();
        if (fromDateIso != null && fromDateIso.isNotEmpty) {
          predicate = predicate &
              t.loggedDateIso.isBiggerOrEqualValue(fromDateIso);
        }
        if (toDateIso != null && toDateIso.isNotEmpty) {
          predicate = predicate &
              t.loggedDateIso.isSmallerOrEqualValue(toDateIso);
        }
        return predicate;
      })
      ..orderBy(<OrderingTerm Function($LocalWeightEntriesTable)>[
        ($LocalWeightEntriesTable t) => OrderingTerm.desc(t.recordedAtMs),
        ($LocalWeightEntriesTable t) => OrderingTerm.desc(t.id),
      ]);

    return query.watch().map(
          (List<LocalWeightEntry> rows) =>
              rows.map(_mapRow).toList(growable: false),
        );
  }

  /// Reactive summary (`minKg`, `avgKg`, `maxKg`, `latestKg`) derived from [watchWeightEntries].
  Stream<WeightHistorySummary> watchWeightHistorySummary(
    String userId, {
    String? fromDateIso,
    String? toDateIso,
  }) {
    return watchWeightEntries(
      userId,
      fromDateIso: fromDateIso,
      toDateIso: toDateIso,
    ).map((List<WeightEntryEntity> items) {
      if (items.isEmpty) {
        return const WeightHistorySummary(items: <WeightEntryEntity>[]);
      }
      var minV = items.first.weightKg;
      var maxV = items.first.weightKg;
      var sum = 0.0;
      for (final item in items) {
        if (item.weightKg < minV) {
          minV = item.weightKg;
        }
        if (item.weightKg > maxV) {
          maxV = item.weightKg;
        }
        sum += item.weightKg;
      }
      return WeightHistorySummary(
        items: items,
        minKg: _round2(minV),
        avgKg: _round2(sum / items.length),
        maxKg: _round2(maxV),
        latestKg: items.first.weightKg,
      );
    });
  }

  /// Creates a new body weight entry atomically in Drift + `sync_outbox`.
  Future<WeightEntryEntity> logWeight(
    String userId,
    UpsertWeightEntryInput input,
  ) async {
    final cleaned = _validateInput(input);
    final entryId = _uuid.v7();
    final nowMs = _clock.nowUtcMs();

    return _db.transaction(() async {
      await _db.into(_db.localWeightEntries).insert(
            LocalWeightEntriesCompanion.insert(
              id: entryId,
              userId: userId,
              weightKg: cleaned.weightKg,
              loggedDateIso: cleaned.loggedDateIso,
              recordedAtMs: cleaned.recordedAtMs,
              contextTag: Value<String>(cleaned.contextTag.wireValue),
              note: Value<String?>(cleaned.note),
              externalSource: Value<String>(cleaned.externalSource.wireValue),
              createdAtMs: nowMs,
              updatedAtMs: nowMs,
            ),
          );

      await _outbox.enqueueUpsert(
        entityType: SyncEntityTypes.weightEntry,
        entityId: entryId,
        payload: _buildSyncPayload(cleaned, createdAtMs: nowMs),
        baseVersion: 0,
        clientUpdatedAtMs: nowMs,
      );

      final saved = await (_db.select(_db.localWeightEntries)
            ..where(($LocalWeightEntriesTable t) => t.id.equals(entryId)))
          .getSingle();
      return _mapRow(saved);
    });
  }

  /// Updates an existing weight entry atomically in Drift + `sync_outbox`.
  Future<WeightEntryEntity> updateWeight(
    String userId,
    String entryId,
    UpsertWeightEntryInput input,
  ) async {
    final cleaned = _validateInput(input);
    final nowMs = _clock.nowUtcMs();

    return _db.transaction(() async {
      final existing = await (_db.select(_db.localWeightEntries)
            ..where(
              ($LocalWeightEntriesTable t) =>
                  t.id.equals(entryId) &
                  t.userId.equals(userId) &
                  t.deletedAtMs.isNull(),
            ))
          .getSingleOrNull();
      if (existing == null) {
        throw const DomainValidationFailure(
          field: 'entryId',
          message: 'Weight entry not found.',
        );
      }

      await (_db.update(_db.localWeightEntries)
            ..where(
              ($LocalWeightEntriesTable t) =>
                  t.id.equals(entryId) & t.userId.equals(userId),
            ))
          .write(
        LocalWeightEntriesCompanion(
          weightKg: Value<double>(cleaned.weightKg),
          loggedDateIso: Value<String>(cleaned.loggedDateIso),
          recordedAtMs: Value<int>(cleaned.recordedAtMs),
          contextTag: Value<String>(cleaned.contextTag.wireValue),
          note: Value<String?>(cleaned.note),
          externalSource: Value<String>(cleaned.externalSource.wireValue),
          version: Value<int>(existing.version + 1),
          updatedAtMs: Value<int>(nowMs),
        ),
      );

      await _outbox.enqueueUpsert(
        entityType: SyncEntityTypes.weightEntry,
        entityId: entryId,
        payload: _buildSyncPayload(
          cleaned,
          createdAtMs: existing.createdAtMs,
        ),
        baseVersion: existing.version,
        clientUpdatedAtMs: nowMs,
      );

      final saved = await (_db.select(_db.localWeightEntries)
            ..where(($LocalWeightEntriesTable t) => t.id.equals(entryId)))
          .getSingle();
      return _mapRow(saved);
    });
  }

  /// Soft-deletes a weight entry atomically in Drift + `sync_outbox`.
  Future<void> deleteWeight(String userId, String entryId) async {
    final nowMs = _clock.nowUtcMs();

    await _db.transaction(() async {
      final existing = await (_db.select(_db.localWeightEntries)
            ..where(
              ($LocalWeightEntriesTable t) =>
                  t.id.equals(entryId) &
                  t.userId.equals(userId) &
                  t.deletedAtMs.isNull(),
            ))
          .getSingleOrNull();
      if (existing == null) {
        throw const DomainValidationFailure(
          field: 'entryId',
          message: 'Weight entry not found.',
        );
      }

      await (_db.update(_db.localWeightEntries)
            ..where(
              ($LocalWeightEntriesTable t) =>
                  t.id.equals(entryId) & t.userId.equals(userId),
            ))
          .write(
        LocalWeightEntriesCompanion(
          deletedAtMs: Value<int?>(nowMs),
          updatedAtMs: Value<int>(nowMs),
          version: Value<int>(existing.version + 1),
        ),
      );

      await _outbox.enqueueDelete(
        entityType: SyncEntityTypes.weightEntry,
        entityId: entryId,
        baseVersion: existing.version,
        clientUpdatedAtMs: nowMs,
      );
    });
  }

  UpsertWeightEntryInput _validateInput(UpsertWeightEntryInput input) {
    if (input.weightKg.isNaN ||
        input.weightKg.isInfinite ||
        input.weightKg < 20 ||
        input.weightKg > 400) {
      throw const DomainValidationFailure(
        field: 'weight_kg',
        message: 'weight_kg must be between 20 and 400.',
      );
    }
    final dateIso = input.loggedDateIso.trim();
    if (!_isoDateRx.hasMatch(dateIso) ||
        DateTime.tryParse('${dateIso}T00:00:00Z') == null) {
      throw const DomainValidationFailure(
        field: 'logged_date',
        message: 'logged_date must match YYYY-MM-DD.',
      );
    }
    if (input.recordedAtMs <= 0) {
      throw const DomainValidationFailure(
        field: 'recorded_at_ms',
        message: 'recorded_at_ms must be positive.',
      );
    }
    String? cleanNote;
    if (input.note != null) {
      final trimmed = input.note!.trim();
      if (trimmed.length > 200) {
        throw const DomainValidationFailure(
          field: 'note',
          message: 'note must be at most 200 characters.',
        );
      }
      if (trimmed.isNotEmpty) {
        cleanNote = trimmed;
      }
    }
    return UpsertWeightEntryInput(
      weightKg: _round2(input.weightKg),
      loggedDateIso: dateIso,
      recordedAtMs: input.recordedAtMs,
      contextTag: input.contextTag,
      note: cleanNote,
      externalSource: input.externalSource,
    );
  }

  Map<String, Object?> _buildSyncPayload(
    UpsertWeightEntryInput cleaned, {
    required int createdAtMs,
  }) {
    return <String, Object?>{
      'weight_kg': cleaned.weightKg,
      'logged_date': cleaned.loggedDateIso,
      'recorded_at_ms': cleaned.recordedAtMs,
      'context_tag': cleaned.contextTag.wireValue,
      if (cleaned.note != null) 'note': cleaned.note,
      'external_source': cleaned.externalSource.wireValue,
      'created_at_ms': createdAtMs,
    };
  }

  WeightEntryEntity _mapRow(LocalWeightEntry row) {
    return WeightEntryEntity(
      id: row.id,
      userId: row.userId,
      weightKg: row.weightKg,
      loggedDateIso: row.loggedDateIso,
      recordedAtMs: row.recordedAtMs,
      contextTag: WeightContextTag.fromWire(row.contextTag),
      note: row.note,
      externalSource: ExternalSource.fromWire(row.externalSource),
      version: row.version,
      createdAtMs: row.createdAtMs,
      updatedAtMs: row.updatedAtMs,
    );
  }

  double _round2(double v) => (v * 100.0).round() / 100.0;
}
