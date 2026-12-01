import 'package:drift/drift.dart';
import 'package:iron_mobile/core/database/app_database.dart';
import 'package:iron_mobile/core/sync/outbox_manager.dart';
import 'package:iron_mobile/core/sync/sync_constants.dart';
import 'package:iron_mobile/core/time/iron_clock.dart';
import 'package:iron_mobile/features/users/domain/entities/user_entities.dart';
import 'package:iron_mobile/features/users/domain/usecases/macro_distribution_engine.dart';
import 'package:uuid/uuid.dart';

/// Input for persisting nutrition, macro, hydration, and Mifflin-St Jeor goals.
final class SaveNutritionGoalsInput {
  const SaveNutritionGoalsInput({
    required this.targetKcal,
    required this.maintenanceKcal,
    required this.macroSplit,
    required this.exerciseDaysPerWeek,
    required this.goalDeltaPct,
    required this.waterGoalMl,
    this.bmrKcal,
  });

  final int targetKcal;
  final int maintenanceKcal;
  final MacroSplit macroSplit;
  final int exerciseDaysPerWeek;
  final double goalDeltaPct;
  final int waterGoalMl;
  final int? bmrKcal;
}

/// Offline-first Drift repository for `NutritionGoals`.
final class NutritionGoalsRepository {
  NutritionGoalsRepository({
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

  /// Reactive Drift stream of active nutrition goals (`deleted_at_ms IS NULL`).
  Stream<NutritionGoalsEntity?> watchNutritionGoals(String userId) {
    return (_db.select(_db.localNutritionGoals)
          ..where(
            ($LocalNutritionGoalsTable t) =>
                t.userId.equals(userId) & t.deletedAtMs.isNull(),
          )
          ..limit(1))
        .watchSingleOrNull()
        .map(
          (LocalNutritionGoal? row) => row == null ? null : _mapRow(row),
        );
  }

  /// Validates macro sum == 100%, kcal/days/water bounds, and saves atomically
  /// in Drift + `sync_outbox`.
  Future<NutritionGoalsEntity> saveNutritionGoals(
    String userId,
    SaveNutritionGoalsInput input,
  ) async {
    input.macroSplit.validate();

    if (input.targetKcal < 800 || input.targetKcal > 10000) {
      throw const DomainValidationFailure(
        field: 'target_kcal',
        message: 'target_kcal must be between 800 and 10000.',
      );
    }
    if (input.maintenanceKcal < 800 || input.maintenanceKcal > 10000) {
      throw const DomainValidationFailure(
        field: 'maintenance_kcal',
        message: 'maintenance_kcal must be between 800 and 10000.',
      );
    }
    if (input.exerciseDaysPerWeek < 1 || input.exerciseDaysPerWeek > 7) {
      throw const DomainValidationFailure(
        field: 'exercise_days_per_week',
        message: 'exercise_days_per_week must be between 1 and 7.',
      );
    }
    if (input.goalDeltaPct.isNaN ||
        input.goalDeltaPct.isInfinite ||
        input.goalDeltaPct < -25 ||
        input.goalDeltaPct > 25) {
      throw const DomainValidationFailure(
        field: 'goal_delta_pct',
        message: 'goal_delta_pct must be between -25 and 25.',
      );
    }
    if (input.waterGoalMl < 500 || input.waterGoalMl > 10000) {
      throw const DomainValidationFailure(
        field: 'water_goal_ml',
        message: 'water_goal_ml must be between 500 and 10000.',
      );
    }

    final nowMs = _clock.nowUtcMs();
    final split = input.macroSplit;
    final roundedDelta = (input.goalDeltaPct * 100.0).round() / 100.0;

    return _db.transaction(() async {
      final existing = await (_db.select(_db.localNutritionGoals)
            ..where(
              ($LocalNutritionGoalsTable t) =>
                  t.userId.equals(userId) & t.deletedAtMs.isNull(),
            )
            ..limit(1))
          .getSingleOrNull();

      final entityId = existing?.id ?? _uuid.v7();
      final createdAtMs = existing?.createdAtMs ?? nowMs;
      final baseVersion = existing?.version ?? 0;
      final nextVersion = existing != null ? existing.version + 1 : 1;

      await _db.into(_db.localNutritionGoals).insertOnConflictUpdate(
            LocalNutritionGoalsCompanion(
              id: Value<String>(entityId),
              userId: Value<String>(userId),
              targetKcal: Value<int>(input.targetKcal),
              maintenanceKcal: Value<int>(input.maintenanceKcal),
              dietType: Value<String>(split.dietType.wireValue),
              proteinPct: Value<int>(split.proteinPct),
              carbsPct: Value<int>(split.carbsPct),
              fatsPct: Value<int>(split.fatsPct),
              lockedMacro: Value<String?>(split.lockedMacro?.wireValue),
              exerciseDaysPerWeek: Value<int>(input.exerciseDaysPerWeek),
              goalDeltaPct: Value<double>(roundedDelta),
              waterGoalMl: Value<int>(input.waterGoalMl),
              bmrKcal: Value<int?>(input.bmrKcal),
              version: Value<int>(nextVersion),
              createdAtMs: Value<int>(createdAtMs),
              updatedAtMs: Value<int>(nowMs),
              deletedAtMs: const Value<int?>(null),
            ),
          );

      await _outbox.enqueueUpsert(
        entityType: SyncEntityTypes.nutritionGoal,
        entityId: entityId,
        payload: <String, Object?>{
          'id': entityId,
          'target_kcal': input.targetKcal,
          'maintenance_kcal': input.maintenanceKcal,
          'diet_type': split.dietType.wireValue,
          'protein_pct': split.proteinPct,
          'carbs_pct': split.carbsPct,
          'fats_pct': split.fatsPct,
          'locked_macro': split.lockedMacro?.wireValue,
          'exercise_days_per_week': input.exerciseDaysPerWeek,
          'goal_delta_pct': roundedDelta,
          'water_goal_ml': input.waterGoalMl,
          if (input.bmrKcal != null) 'bmr_kcal': input.bmrKcal,
          'created_at_ms': createdAtMs,
        },
        baseVersion: baseVersion,
        clientUpdatedAtMs: nowMs,
      );

      final saved = await (_db.select(_db.localNutritionGoals)
            ..where(($LocalNutritionGoalsTable t) => t.id.equals(entityId)))
          .getSingle();
      return _mapRow(saved);
    });
  }

  NutritionGoalsEntity _mapRow(LocalNutritionGoal row) {
    return NutritionGoalsEntity(
      id: row.id,
      userId: row.userId,
      targetKcal: row.targetKcal,
      maintenanceKcal: row.maintenanceKcal,
      dietType: DietType.fromWire(row.dietType),
      proteinPct: row.proteinPct,
      carbsPct: row.carbsPct,
      fatsPct: row.fatsPct,
      lockedMacro: MacroType.tryFromWire(row.lockedMacro),
      exerciseDaysPerWeek: row.exerciseDaysPerWeek,
      goalDeltaPct: row.goalDeltaPct,
      waterGoalMl: row.waterGoalMl,
      bmrKcal: row.bmrKcal,
      version: row.version,
      createdAtMs: row.createdAtMs,
      updatedAtMs: row.updatedAtMs,
    );
  }
}
