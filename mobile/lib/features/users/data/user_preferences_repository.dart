import 'package:drift/drift.dart';
import 'package:iron_mobile/core/database/app_database.dart';
import 'package:iron_mobile/core/sync/outbox_manager.dart';
import 'package:iron_mobile/core/sync/sync_constants.dart';
import 'package:iron_mobile/core/time/iron_clock.dart';
import 'package:iron_mobile/features/users/domain/entities/user_entities.dart';
import 'package:uuid/uuid.dart';

/// Input payload for updating display/unit/notification preferences offline-first.
final class SaveUserPreferencesInput {
  const SaveUserPreferencesInput({
    required this.weightUnit,
    required this.heightUnit,
    required this.foodUnit,
    required this.energyUnit,
    required this.waterUnit,
    required this.timeFormat,
    required this.weekStart,
    required this.decimalSeparator,
    required this.defaultWaterStepMl,
    required this.mealReminderEnabled,
    required this.mealReminderTime,
    required this.waterReminderEnabled,
    required this.healthSyncEnabled,
  });

  final WeightUnit weightUnit;
  final HeightUnit heightUnit;
  final FoodUnit foodUnit;
  final EnergyUnit energyUnit;
  final WaterUnit waterUnit;
  final TimeFormat timeFormat;
  final WeekStart weekStart;
  final DecimalSeparator decimalSeparator;
  final int defaultWaterStepMl;
  final bool mealReminderEnabled;
  final String mealReminderTime;
  final bool waterReminderEnabled;
  final bool healthSyncEnabled;
}

/// Offline-first Drift repository for `UserPreferences`.
final class UserPreferencesRepository {
  UserPreferencesRepository({
    required AppDatabase db,
    required OutboxManager outbox,
    required IronClock clock,
    Uuid uuid = const Uuid(),
  })  : _db = db,
        _outbox = outbox,
        _clock = clock,
        _uuid = uuid;

  static final RegExp _hhmmRx = RegExp(r'^([01][0-9]|2[0-3]):[0-5][0-9]$');

  final AppDatabase _db;
  final OutboxManager _outbox;
  final IronClock _clock;
  final Uuid _uuid;

  /// Reactive Drift stream of active user preferences (`deleted_at_ms IS NULL`).
  Stream<UserPreferencesEntity?> watchPreferences(String userId) {
    return (_db.select(_db.localUserPreferences)
          ..where(
            ($LocalUserPreferencesTable t) =>
                t.userId.equals(userId) & t.deletedAtMs.isNull(),
          )
          ..limit(1))
        .watchSingleOrNull()
        .map(
          (LocalUserPreference? row) => row == null ? null : _mapRow(row),
        );
  }

  /// Validates and persists preferences atomically in Drift + `sync_outbox`.
  Future<UserPreferencesEntity> savePreferences(
    String userId,
    SaveUserPreferencesInput input,
  ) async {
    if (input.defaultWaterStepMl < 10 || input.defaultWaterStepMl > 2000) {
      throw const DomainValidationFailure(
        field: 'default_water_step_ml',
        message: 'default_water_step_ml must be between 10 and 2000.',
      );
    }
    final reminderTime = input.mealReminderTime.trim();
    if (!_hhmmRx.hasMatch(reminderTime)) {
      throw const DomainValidationFailure(
        field: 'meal_reminder_time',
        message: 'meal_reminder_time must match HH:MM (24h).',
      );
    }

    final nowMs = _clock.nowUtcMs();

    return _db.transaction(() async {
      final existing = await (_db.select(_db.localUserPreferences)
            ..where(
              ($LocalUserPreferencesTable t) =>
                  t.userId.equals(userId) & t.deletedAtMs.isNull(),
            )
            ..limit(1))
          .getSingleOrNull();

      final entityId = existing?.id ?? _uuid.v7();
      final createdAtMs = existing?.createdAtMs ?? nowMs;
      final baseVersion = existing?.version ?? 0;
      final nextVersion = existing != null ? existing.version + 1 : 1;

      await _db.into(_db.localUserPreferences).insertOnConflictUpdate(
            LocalUserPreferencesCompanion(
              id: Value<String>(entityId),
              userId: Value<String>(userId),
              weightUnit: Value<String>(input.weightUnit.wireValue),
              heightUnit: Value<String>(input.heightUnit.wireValue),
              foodUnit: Value<String>(input.foodUnit.wireValue),
              energyUnit: Value<String>(input.energyUnit.wireValue),
              waterUnit: Value<String>(input.waterUnit.wireValue),
              timeFormat: Value<String>(input.timeFormat.wireValue),
              weekStart: Value<String>(input.weekStart.wireValue),
              decimalSeparator:
                  Value<String>(input.decimalSeparator.wireValue),
              defaultWaterStepMl: Value<int>(input.defaultWaterStepMl),
              mealReminderEnabled: Value<bool>(input.mealReminderEnabled),
              mealReminderTime: Value<String>(reminderTime),
              waterReminderEnabled: Value<bool>(input.waterReminderEnabled),
              healthSyncEnabled: Value<bool>(input.healthSyncEnabled),
              version: Value<int>(nextVersion),
              createdAtMs: Value<int>(createdAtMs),
              updatedAtMs: Value<int>(nowMs),
              deletedAtMs: const Value<int?>(null),
            ),
          );

      await _outbox.enqueueUpsert(
        entityType: SyncEntityTypes.userPreferences,
        entityId: entityId,
        payload: <String, Object?>{
          'id': entityId,
          'weight_unit': input.weightUnit.wireValue,
          'height_unit': input.heightUnit.wireValue,
          'food_unit': input.foodUnit.wireValue,
          'energy_unit': input.energyUnit.wireValue,
          'water_unit': input.waterUnit.wireValue,
          'time_format': input.timeFormat.wireValue,
          'week_start': input.weekStart.wireValue,
          'decimal_separator': input.decimalSeparator.wireValue,
          'default_water_step_ml': input.defaultWaterStepMl,
          'meal_reminder_enabled': input.mealReminderEnabled,
          'meal_reminder_time': reminderTime,
          'water_reminder_enabled': input.waterReminderEnabled,
          'health_sync_enabled': input.healthSyncEnabled,
          'created_at_ms': createdAtMs,
        },
        baseVersion: baseVersion,
        clientUpdatedAtMs: nowMs,
      );

      final saved = await (_db.select(_db.localUserPreferences)
            ..where(($LocalUserPreferencesTable t) => t.id.equals(entityId)))
          .getSingle();
      return _mapRow(saved);
    });
  }

  UserPreferencesEntity _mapRow(LocalUserPreference row) {
    return UserPreferencesEntity(
      id: row.id,
      userId: row.userId,
      weightUnit: WeightUnit.fromWire(row.weightUnit),
      heightUnit: HeightUnit.fromWire(row.heightUnit),
      foodUnit: FoodUnit.fromWire(row.foodUnit),
      energyUnit: EnergyUnit.fromWire(row.energyUnit),
      waterUnit: WaterUnit.fromWire(row.waterUnit),
      timeFormat: TimeFormat.fromWire(row.timeFormat),
      weekStart: WeekStart.fromWire(row.weekStart),
      decimalSeparator: DecimalSeparator.fromWire(row.decimalSeparator),
      defaultWaterStepMl: row.defaultWaterStepMl,
      mealReminderEnabled: row.mealReminderEnabled,
      mealReminderTime: row.mealReminderTime,
      waterReminderEnabled: row.waterReminderEnabled,
      healthSyncEnabled: row.healthSyncEnabled,
      version: row.version,
      createdAtMs: row.createdAtMs,
      updatedAtMs: row.updatedAtMs,
    );
  }
}
