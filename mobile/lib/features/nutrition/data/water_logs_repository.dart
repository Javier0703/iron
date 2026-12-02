import 'dart:math' as math;

import 'package:drift/drift.dart';
import 'package:iron_mobile/core/database/app_database.dart';
import 'package:iron_mobile/core/sync/outbox_manager.dart';
import 'package:iron_mobile/core/sync/sync_constants.dart';
import 'package:iron_mobile/core/time/iron_clock.dart';
import 'package:iron_mobile/features/nutrition/data/food_json_mapper.dart';
import 'package:iron_mobile/features/nutrition/domain/entities/nutrition_entities.dart';
import 'package:iron_mobile/features/users/domain/entities/user_entities.dart';
import 'package:uuid/uuid.dart';

/// Offline-first Drift repository for daily hydration logs (`ml`) with configurable
/// quick steps (100–500 ml), custom quantities (10–2000 ml), and safe non-negative subtraction.
final class WaterLogsRepository {
  WaterLogsRepository({
    required AppDatabase db,
    required OutboxManager outbox,
    required IronClock clock,
    Uuid uuid = const Uuid(),
  })  : _db = db,
        _outbox = outbox,
        _clock = clock,
        _uuid = uuid;

  static const List<int> quickStepPresetsMl = <int>[100, 200, 250, 330, 500];
  static const int minQuickStepMl = 100;
  static const int maxQuickStepMl = 500;
  static const int minCustomAmountMl = 10;
  static const int maxCustomAmountMl = 2000;

  final AppDatabase _db;
  final OutboxManager _outbox;
  final IronClock _clock;
  final Uuid _uuid;

  /// Reactive Drift stream of active water logs for [diaryDateIso].
  Stream<List<WaterLog>> watchWaterLogsForDate(
    String userId,
    String diaryDateIso,
  ) {
    final normalizedDate = validateNutritionIsoDate(diaryDateIso, field: 'date');
    return (_db.select(_db.localWaterLogs)
          ..where(
            ($LocalWaterLogsTable t) =>
                t.userId.equals(userId) &
                t.diaryDateIso.equals(normalizedDate) &
                t.deletedAtMs.isNull(),
          )
          ..orderBy(<OrderingTerm Function($LocalWaterLogsTable)>[
            ($LocalWaterLogsTable t) => OrderingTerm.asc(t.createdAtMs),
            ($LocalWaterLogsTable t) => OrderingTerm.asc(t.id),
          ]))
        .watch()
        .map(
          (List<LocalWaterLog> rows) =>
              rows.map(_mapRow).toList(growable: false),
        );
  }

  /// Reactive daily total in milliliters clamped to `>= 0`.
  Stream<int> watchDailyTotalMl(String userId, String diaryDateIso) {
    return watchWaterLogsForDate(userId, diaryDateIso).map((List<WaterLog> logs) {
      var sum = 0;
      for (final log in logs) {
        sum += log.amountMl;
      }
      return sum < 0 ? 0 : sum;
    });
  }

  /// Adds hydration using the user's quick-step preset (`100..500 ml`).
  Future<WaterLog> addQuickStep({
    required String userId,
    required String diaryDateIso,
    required int stepMl,
  }) async {
    if (stepMl < minQuickStepMl || stepMl > maxQuickStepMl) {
      throw const DomainValidationFailure(
        field: 'step_used_ml',
        message: 'Quick water step must be between 100 and 500 ml.',
      );
    }
    return _recordDelta(
      userId: userId,
      diaryDateIso: diaryDateIso,
      amountMl: stepMl,
      stepUsedMl: stepMl,
    );
  }

  /// Safely subtracts [stepMl] (`100..500 ml`), clamping at `0 ml` or returning `null` if already `0`.
  Future<WaterLog?> subtractQuickStep({
    required String userId,
    required String diaryDateIso,
    required int stepMl,
  }) async {
    if (stepMl < minQuickStepMl || stepMl > maxQuickStepMl) {
      throw const DomainValidationFailure(
        field: 'step_used_ml',
        message: 'Quick water step must be between 100 and 500 ml.',
      );
    }
    return subtractWater(
      userId: userId,
      diaryDateIso: diaryDateIso,
      amountMl: stepMl,
      stepUsedMl: stepMl,
    );
  }

  /// Adds a custom hydration amount (`10..2000 ml`).
  Future<WaterLog> addCustomWater({
    required String userId,
    required String diaryDateIso,
    required int amountMl,
  }) async {
    if (amountMl < minCustomAmountMl || amountMl > maxCustomAmountMl) {
      throw const DomainValidationFailure(
        field: 'amount_ml',
        message: 'Custom water amount must be between 10 and 2000 ml.',
      );
    }
    return _recordDelta(
      userId: userId,
      diaryDateIso: diaryDateIso,
      amountMl: amountMl,
      stepUsedMl: amountMl,
    );
  }

  /// Safely subtracts [amountMl] (`10..2000 ml`) without ever letting the daily total go negative.
  /// Returns `null` if the daily total is already `0 ml`.
  Future<WaterLog?> subtractWater({
    required String userId,
    required String diaryDateIso,
    required int amountMl,
    int? stepUsedMl,
  }) async {
    final normalizedDate = validateNutritionIsoDate(diaryDateIso);
    if (amountMl < minCustomAmountMl || amountMl > maxCustomAmountMl) {
      throw const DomainValidationFailure(
        field: 'amount_ml',
        message: 'Water subtraction amount must be between 10 and 2000 ml.',
      );
    }
    final effectiveStep = stepUsedMl ?? amountMl;
    if (effectiveStep < minCustomAmountMl || effectiveStep > maxCustomAmountMl) {
      throw const DomainValidationFailure(
        field: 'step_used_ml',
        message: 'step_used_ml must be between 10 and 2000 ml.',
      );
    }

    final logId = _uuid.v7();
    final nowMs = _clock.nowUtcMs();

    return _db.transaction(() async {
      final currentTotal = await _getRawDailyTotalMl(userId, normalizedDate);
      if (currentTotal <= 0) {
        return null;
      }
      final clampedSub = math.min(amountMl, currentTotal);
      final delta = -clampedSub;

      await _db.into(_db.localWaterLogs).insert(
            LocalWaterLogsCompanion.insert(
              id: logId,
              userId: userId,
              diaryDateIso: normalizedDate,
              amountMl: delta,
              stepUsedMl: Value<int>(effectiveStep),
              createdAtMs: nowMs,
              updatedAtMs: nowMs,
            ),
          );

      await _outbox.enqueueUpsert(
        entityType: SyncEntityTypes.waterLog,
        entityId: logId,
        payload: <String, Object?>{
          'diary_date': normalizedDate,
          'amount_ml': delta,
          'step_used_ml': effectiveStep,
          'created_at_ms': nowMs,
        },
        baseVersion: 0,
        clientUpdatedAtMs: nowMs,
      );

      final saved = await (_db.select(_db.localWaterLogs)
            ..where(($LocalWaterLogsTable t) => t.id.equals(logId)))
          .getSingle();
      return _mapRow(saved);
    });
  }

  /// Soft-deletes a water log entry if doing so does not leave the day negative.
  Future<void> deleteWaterLog(String userId, String logId) async {
    final nowMs = _clock.nowUtcMs();

    await _db.transaction(() async {
      final existing = await (_db.select(_db.localWaterLogs)
            ..where(
              ($LocalWaterLogsTable t) =>
                  t.id.equals(logId) &
                  t.userId.equals(userId) &
                  t.deletedAtMs.isNull(),
            ))
          .getSingleOrNull();
      if (existing == null) {
        throw const DomainValidationFailure(
          field: 'logId',
          message: 'Water log not found.',
        );
      }

      final currentTotal =
          await _getRawDailyTotalMl(userId, existing.diaryDateIso);
      if (currentTotal - existing.amountMl < 0) {
        throw const DomainValidationFailure(
          field: 'logId',
          message: 'Deleting this log would leave daily hydration negative.',
        );
      }

      await (_db.update(_db.localWaterLogs)
            ..where(
              ($LocalWaterLogsTable t) =>
                  t.id.equals(logId) & t.userId.equals(userId),
            ))
          .write(
        LocalWaterLogsCompanion(
          deletedAtMs: Value<int?>(nowMs),
          updatedAtMs: Value<int>(nowMs),
          version: Value<int>(existing.version + 1),
        ),
      );

      await _outbox.enqueueDelete(
        entityType: SyncEntityTypes.waterLog,
        entityId: logId,
        baseVersion: existing.version,
        clientUpdatedAtMs: nowMs,
      );
    });
  }

  Future<WaterLog> _recordDelta({
    required String userId,
    required String diaryDateIso,
    required int amountMl,
    required int stepUsedMl,
  }) async {
    final normalizedDate = validateNutritionIsoDate(diaryDateIso);
    final logId = _uuid.v7();
    final nowMs = _clock.nowUtcMs();

    return _db.transaction(() async {
      await _db.into(_db.localWaterLogs).insert(
            LocalWaterLogsCompanion.insert(
              id: logId,
              userId: userId,
              diaryDateIso: normalizedDate,
              amountMl: amountMl,
              stepUsedMl: Value<int>(stepUsedMl),
              createdAtMs: nowMs,
              updatedAtMs: nowMs,
            ),
          );

      await _outbox.enqueueUpsert(
        entityType: SyncEntityTypes.waterLog,
        entityId: logId,
        payload: <String, Object?>{
          'diary_date': normalizedDate,
          'amount_ml': amountMl,
          'step_used_ml': stepUsedMl,
          'created_at_ms': nowMs,
        },
        baseVersion: 0,
        clientUpdatedAtMs: nowMs,
      );

      final saved = await (_db.select(_db.localWaterLogs)
            ..where(($LocalWaterLogsTable t) => t.id.equals(logId)))
          .getSingle();
      return _mapRow(saved);
    });
  }

  Future<int> _getRawDailyTotalMl(String userId, String diaryDateIso) async {
    final rows = await (_db.select(_db.localWaterLogs)
          ..where(
            ($LocalWaterLogsTable t) =>
                t.userId.equals(userId) &
                t.diaryDateIso.equals(diaryDateIso) &
                t.deletedAtMs.isNull(),
          ))
        .get();
    var sum = 0;
    for (final row in rows) {
      sum += row.amountMl;
    }
    return sum;
  }

  WaterLog _mapRow(LocalWaterLog row) {
    return WaterLog(
      id: row.id,
      userId: row.userId,
      diaryDateIso: row.diaryDateIso,
      amountMl: row.amountMl,
      stepUsedMl: row.stepUsedMl,
      version: row.version,
      createdAtMs: row.createdAtMs,
      updatedAtMs: row.updatedAtMs,
      deletedAtMs: row.deletedAtMs,
    );
  }
}
