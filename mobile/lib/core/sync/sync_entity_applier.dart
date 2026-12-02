import 'dart:convert';

import 'package:drift/drift.dart';

import 'package:iron_mobile/core/database/app_database.dart';
import 'package:iron_mobile/core/sync/outbox_manager.dart';
import 'package:iron_mobile/core/sync/sync_constants.dart';
import 'package:iron_mobile/core/sync/sync_models.dart';

/// Applies `/api/v1/sync/pull` deltas, tombstones, and authoritative `/sync/push`
/// conflict snapshots into Drift while protecting newer local pending outbox edits.
final class SyncEntityApplier {
  SyncEntityApplier(this._db, this._outbox);

  final AppDatabase _db;
  final OutboxManager _outbox;

  /// Applies a pulled [SyncChangeRecordDto] inside the caller's transaction.
  /// Returns `true` if applied, `false` if skipped due to a newer pending local edit.
  Future<bool> applyPulledChange(
    SyncChangeRecordDto change, {
    required String userId,
  }) async {
    final hasNewerLocal = await _outbox.hasNewerLocalMutation(
      entityType: change.entityType,
      entityId: change.entityId,
      updatedAtMs: change.updatedAtMs,
    );
    if (hasNewerLocal) {
      return false;
    }

    if (change.isDeleted) {
      await _applyTombstone(
        entityType: change.entityType,
        entityId: change.entityId,
        version: change.version,
        updatedAtMs: change.updatedAtMs,
        deletedAtMs: change.deletedAtMs ?? change.updatedAtMs,
      );
      return true;
    }

    final data = change.data;
    if (data == null) {
      return false;
    }

    await _upsertEntityFromMap(
      entityType: change.entityType,
      entityId: change.entityId,
      userId: userId,
      data: data,
      fallbackVersion: change.version,
      fallbackUpdatedAtMs: change.updatedAtMs,
      fallbackDeletedAtMs: change.deletedAtMs,
    );
    return true;
  }

  /// Applies an authoritative `server_snapshot` returned by `/api/v1/sync/push`
  /// (used on `applied` confirmation or `stale_conflict` LWW reconciliation).
  Future<void> applyAuthoritativeSnapshot({
    required String entityType,
    required String entityId,
    required Map<String, Object?> snapshot,
    required String userId,
    required int serverVersion,
    required int serverUpdatedAtMs,
  }) async {
    final deletedAtMs = _optInt(snapshot['deleted_at_ms']);
    if (deletedAtMs != null) {
      await _applyTombstone(
        entityType: entityType,
        entityId: entityId,
        version: serverVersion,
        updatedAtMs: serverUpdatedAtMs,
        deletedAtMs: deletedAtMs,
      );
      return;
    }
    await _upsertEntityFromMap(
      entityType: entityType,
      entityId: entityId,
      userId: userId,
      data: snapshot,
      fallbackVersion: serverVersion,
      fallbackUpdatedAtMs: serverUpdatedAtMs,
      fallbackDeletedAtMs: null,
    );
  }

  /// Updates version and updatedAtMs on a local row after a confirmed push without snapshot.
  Future<void> markSyncedVersion({
    required String entityType,
    required String entityId,
    required int version,
    required int updatedAtMs,
  }) async {
    final hasNewer = await _outbox.hasNewerLocalMutation(
      entityType: entityType,
      entityId: entityId,
      updatedAtMs: updatedAtMs,
    );
    if (hasNewer) {
      return;
    }

    switch (entityType) {
      case SyncEntityTypes.userProfile:
        await (_db.update(_db.localUsers)
              ..where(($LocalUsersTable t) => t.id.equals(entityId)))
            .write(
          LocalUsersCompanion(
            version: Value<int>(version),
            updatedAtMs: Value<int>(updatedAtMs),
          ),
        );
      case SyncEntityTypes.userPreferences:
        await (_db.update(_db.localUserPreferences)
              ..where(($LocalUserPreferencesTable t) => t.id.equals(entityId)))
            .write(
          LocalUserPreferencesCompanion(
            version: Value<int>(version),
            updatedAtMs: Value<int>(updatedAtMs),
          ),
        );
      case SyncEntityTypes.userMealSlot:
        await (_db.update(_db.localUserMealSlots)
              ..where(($LocalUserMealSlotsTable t) => t.id.equals(entityId)))
            .write(
          LocalUserMealSlotsCompanion(
            version: Value<int>(version),
            updatedAtMs: Value<int>(updatedAtMs),
          ),
        );
      case SyncEntityTypes.nutritionGoal:
        await (_db.update(_db.localNutritionGoals)
              ..where(($LocalNutritionGoalsTable t) => t.id.equals(entityId)))
            .write(
          LocalNutritionGoalsCompanion(
            version: Value<int>(version),
            updatedAtMs: Value<int>(updatedAtMs),
          ),
        );
      case SyncEntityTypes.weightEntry:
        await (_db.update(_db.localWeightEntries)
              ..where(($LocalWeightEntriesTable t) => t.id.equals(entityId)))
            .write(
          LocalWeightEntriesCompanion(
            version: Value<int>(version),
            updatedAtMs: Value<int>(updatedAtMs),
          ),
        );
      case SyncEntityTypes.foodItem:
        await (_db.update(_db.localFoods)
              ..where(($LocalFoodsTable t) => t.id.equals(entityId)))
            .write(
          LocalFoodsCompanion(
            version: Value<int>(version),
            updatedAtMs: Value<int>(updatedAtMs),
          ),
        );
      case SyncEntityTypes.recipe:
        await (_db.update(_db.localRecipes)
              ..where(($LocalRecipesTable t) => t.id.equals(entityId)))
            .write(
          LocalRecipesCompanion(
            version: Value<int>(version),
            updatedAtMs: Value<int>(updatedAtMs),
          ),
        );
      case SyncEntityTypes.diaryEntry:
        await (_db.update(_db.localDiaryEntries)
              ..where(($LocalDiaryEntriesTable t) => t.id.equals(entityId)))
            .write(
          LocalDiaryEntriesCompanion(
            version: Value<int>(version),
            updatedAtMs: Value<int>(updatedAtMs),
          ),
        );
      case SyncEntityTypes.waterLog:
        await (_db.update(_db.localWaterLogs)
              ..where(($LocalWaterLogsTable t) => t.id.equals(entityId)))
            .write(
          LocalWaterLogsCompanion(
            version: Value<int>(version),
            updatedAtMs: Value<int>(updatedAtMs),
          ),
        );
      case SyncEntityTypes.exercise:
        await (_db.update(_db.localExercises)
              ..where(($LocalExercisesTable t) => t.id.equals(entityId)))
            .write(
          LocalExercisesCompanion(
            version: Value<int>(version),
            updatedAtMs: Value<int>(updatedAtMs),
          ),
        );
      case SyncEntityTypes.trainingPlan:
        await (_db.update(_db.localTrainingPlans)
              ..where(($LocalTrainingPlansTable t) => t.id.equals(entityId)))
            .write(
          LocalTrainingPlansCompanion(
            version: Value<int>(version),
            updatedAtMs: Value<int>(updatedAtMs),
          ),
        );
      case SyncEntityTypes.workoutTemplate:
        await (_db.update(_db.localWorkoutTemplates)
              ..where(($LocalWorkoutTemplatesTable t) => t.id.equals(entityId)))
            .write(
          LocalWorkoutTemplatesCompanion(
            version: Value<int>(version),
            updatedAtMs: Value<int>(updatedAtMs),
          ),
        );
      case SyncEntityTypes.workoutSession:
        await (_db.update(_db.localWorkoutSessions)
              ..where(($LocalWorkoutSessionsTable t) => t.id.equals(entityId)))
            .write(
          LocalWorkoutSessionsCompanion(
            version: Value<int>(version),
            updatedAtMs: Value<int>(updatedAtMs),
          ),
        );
      case SyncEntityTypes.workoutSet:
        await (_db.update(_db.localWorkoutSets)
              ..where(($LocalWorkoutSetsTable t) => t.id.equals(entityId)))
            .write(
          LocalWorkoutSetsCompanion(
            version: Value<int>(version),
            updatedAtMs: Value<int>(updatedAtMs),
          ),
        );
      case SyncEntityTypes.personalRecord:
        await (_db.update(_db.localPersonalRecords)
              ..where(($LocalPersonalRecordsTable t) => t.id.equals(entityId)))
            .write(
          LocalPersonalRecordsCompanion(
            version: Value<int>(version),
            updatedAtMs: Value<int>(updatedAtMs),
          ),
        );
      case SyncEntityTypes.dailyActivityMetric:
        await (_db.update(_db.localDailyActivityMetrics)
              ..where(
                ($LocalDailyActivityMetricsTable t) => t.id.equals(entityId),
              ))
            .write(
          LocalDailyActivityMetricsCompanion(
            version: Value<int>(version),
            updatedAtMs: Value<int>(updatedAtMs),
          ),
        );
    }
  }

  Future<void> _applyTombstone({
    required String entityType,
    required String entityId,
    required int version,
    required int updatedAtMs,
    required int deletedAtMs,
  }) async {
    switch (entityType) {
      case SyncEntityTypes.userProfile:
        await (_db.update(_db.localUsers)
              ..where(($LocalUsersTable t) => t.id.equals(entityId)))
            .write(
          LocalUsersCompanion(
            version: Value<int>(version),
            updatedAtMs: Value<int>(updatedAtMs),
            deletedAtMs: Value<int?>(deletedAtMs),
          ),
        );
      case SyncEntityTypes.userPreferences:
        await (_db.update(_db.localUserPreferences)
              ..where(($LocalUserPreferencesTable t) => t.id.equals(entityId)))
            .write(
          LocalUserPreferencesCompanion(
            version: Value<int>(version),
            updatedAtMs: Value<int>(updatedAtMs),
            deletedAtMs: Value<int?>(deletedAtMs),
          ),
        );
      case SyncEntityTypes.userMealSlot:
        await (_db.update(_db.localUserMealSlots)
              ..where(($LocalUserMealSlotsTable t) => t.id.equals(entityId)))
            .write(
          LocalUserMealSlotsCompanion(
            version: Value<int>(version),
            updatedAtMs: Value<int>(updatedAtMs),
            deletedAtMs: Value<int?>(deletedAtMs),
          ),
        );
      case SyncEntityTypes.nutritionGoal:
        await (_db.update(_db.localNutritionGoals)
              ..where(($LocalNutritionGoalsTable t) => t.id.equals(entityId)))
            .write(
          LocalNutritionGoalsCompanion(
            version: Value<int>(version),
            updatedAtMs: Value<int>(updatedAtMs),
            deletedAtMs: Value<int?>(deletedAtMs),
          ),
        );
      case SyncEntityTypes.weightEntry:
        await (_db.update(_db.localWeightEntries)
              ..where(($LocalWeightEntriesTable t) => t.id.equals(entityId)))
            .write(
          LocalWeightEntriesCompanion(
            version: Value<int>(version),
            updatedAtMs: Value<int>(updatedAtMs),
            deletedAtMs: Value<int?>(deletedAtMs),
          ),
        );
      case SyncEntityTypes.foodItem:
        await (_db.update(_db.localFoods)
              ..where(($LocalFoodsTable t) => t.id.equals(entityId)))
            .write(
          LocalFoodsCompanion(
            version: Value<int>(version),
            updatedAtMs: Value<int>(updatedAtMs),
            deletedAtMs: Value<int?>(deletedAtMs),
          ),
        );
      case SyncEntityTypes.recipe:
        await (_db.update(_db.localRecipes)
              ..where(($LocalRecipesTable t) => t.id.equals(entityId)))
            .write(
          LocalRecipesCompanion(
            version: Value<int>(version),
            updatedAtMs: Value<int>(updatedAtMs),
            deletedAtMs: Value<int?>(deletedAtMs),
          ),
        );
        await (_db.update(_db.localRecipeIngredients)
              ..where(
                ($LocalRecipeIngredientsTable t) =>
                    t.recipeId.equals(entityId) & t.deletedAtMs.isNull(),
              ))
            .write(
          LocalRecipeIngredientsCompanion(
            version: Value<int>(version),
            updatedAtMs: Value<int>(updatedAtMs),
            deletedAtMs: Value<int?>(deletedAtMs),
          ),
        );
      case SyncEntityTypes.diaryEntry:
        await (_db.update(_db.localDiaryEntries)
              ..where(($LocalDiaryEntriesTable t) => t.id.equals(entityId)))
            .write(
          LocalDiaryEntriesCompanion(
            version: Value<int>(version),
            updatedAtMs: Value<int>(updatedAtMs),
            deletedAtMs: Value<int?>(deletedAtMs),
          ),
        );
      case SyncEntityTypes.waterLog:
        await (_db.update(_db.localWaterLogs)
              ..where(($LocalWaterLogsTable t) => t.id.equals(entityId)))
            .write(
          LocalWaterLogsCompanion(
            version: Value<int>(version),
            updatedAtMs: Value<int>(updatedAtMs),
            deletedAtMs: Value<int?>(deletedAtMs),
          ),
        );
      case SyncEntityTypes.exercise:
        await (_db.update(_db.localExercises)
              ..where(($LocalExercisesTable t) => t.id.equals(entityId)))
            .write(
          LocalExercisesCompanion(
            version: Value<int>(version),
            updatedAtMs: Value<int>(updatedAtMs),
            deletedAtMs: Value<int?>(deletedAtMs),
          ),
        );
      case SyncEntityTypes.trainingPlan:
        await (_db.update(_db.localTrainingPlans)
              ..where(($LocalTrainingPlansTable t) => t.id.equals(entityId)))
            .write(
          LocalTrainingPlansCompanion(
            version: Value<int>(version),
            updatedAtMs: Value<int>(updatedAtMs),
            deletedAtMs: Value<int?>(deletedAtMs),
          ),
        );
      case SyncEntityTypes.workoutTemplate:
        await (_db.update(_db.localWorkoutTemplates)
              ..where(($LocalWorkoutTemplatesTable t) => t.id.equals(entityId)))
            .write(
          LocalWorkoutTemplatesCompanion(
            version: Value<int>(version),
            updatedAtMs: Value<int>(updatedAtMs),
            deletedAtMs: Value<int?>(deletedAtMs),
          ),
        );
      case SyncEntityTypes.workoutSession:
        await (_db.update(_db.localWorkoutSessions)
              ..where(($LocalWorkoutSessionsTable t) => t.id.equals(entityId)))
            .write(
          LocalWorkoutSessionsCompanion(
            version: Value<int>(version),
            updatedAtMs: Value<int>(updatedAtMs),
            deletedAtMs: Value<int?>(deletedAtMs),
          ),
        );
      case SyncEntityTypes.workoutSet:
        await (_db.update(_db.localWorkoutSets)
              ..where(($LocalWorkoutSetsTable t) => t.id.equals(entityId)))
            .write(
          LocalWorkoutSetsCompanion(
            version: Value<int>(version),
            updatedAtMs: Value<int>(updatedAtMs),
            deletedAtMs: Value<int?>(deletedAtMs),
          ),
        );
      case SyncEntityTypes.personalRecord:
        await (_db.update(_db.localPersonalRecords)
              ..where(($LocalPersonalRecordsTable t) => t.id.equals(entityId)))
            .write(
          LocalPersonalRecordsCompanion(
            version: Value<int>(version),
            updatedAtMs: Value<int>(updatedAtMs),
            deletedAtMs: Value<int?>(deletedAtMs),
          ),
        );
      case SyncEntityTypes.dailyActivityMetric:
        await (_db.update(_db.localDailyActivityMetrics)
              ..where(
                ($LocalDailyActivityMetricsTable t) => t.id.equals(entityId),
              ))
            .write(
          LocalDailyActivityMetricsCompanion(
            version: Value<int>(version),
            updatedAtMs: Value<int>(updatedAtMs),
            deletedAtMs: Value<int?>(deletedAtMs),
          ),
        );
    }
  }

  Future<void> _upsertEntityFromMap({
    required String entityType,
    required String entityId,
    required String userId,
    required Map<String, Object?> data,
    required int fallbackVersion,
    required int fallbackUpdatedAtMs,
    required int? fallbackDeletedAtMs,
  }) async {
    final version = _optInt(data['version']) ?? fallbackVersion;
    final updatedAtMs = _optInt(data['updated_at_ms']) ?? fallbackUpdatedAtMs;
    final createdAtMs = _optInt(data['created_at_ms']) ?? updatedAtMs;
    final deletedAtMs = _optInt(data['deleted_at_ms']) ?? fallbackDeletedAtMs;

    switch (entityType) {
      case SyncEntityTypes.userProfile:
        final ent = data['entitlements'];
        final entMap = ent is Map<String, Object?> ? ent : null;
        await _db.into(_db.localUsers).insertOnConflictUpdate(
              LocalUsersCompanion(
                id: Value<String>(entityId),
                email: Value<String>(_reqString(data['email'], 'email')),
                handle: Value<String>(_reqString(data['handle'], 'handle')),
                displayName:
                    Value<String>(_reqString(data['display_name'], 'display_name')),
                bio: Value<String>(_optString(data['bio']) ?? ''),
                specialty: Value<String>(_optString(data['specialty']) ?? 'general'),
                avatarPreset: Value<String?>(_optString(data['avatar_preset'])),
                avatarUrl: Value<String?>(_optString(data['avatar_url'])),
                birthDateIso: Value<String?>(_optString(data['birth_date'])),
                biologicalSex: Value<String?>(_optString(data['biological_sex'])),
                heightCm: Value<double?>(_optDouble(data['height_cm'])),
                startWeightKg: Value<double?>(_optDouble(data['start_weight_kg'])),
                goalWeightKg: Value<double?>(_optDouble(data['goal_weight_kg'])),
                planTier: Value<String>(
                  _optString(entMap?['plan_tier']) ?? 'free',
                ),
                maxCustomExercises: Value<int?>(
                  entMap != null ? _optInt(entMap['max_custom_exercises']) : 6,
                ),
                maxCustomWorkouts: Value<int?>(
                  entMap != null ? _optInt(entMap['max_custom_workouts']) : 4,
                ),
                entitlementValidUntilMs: Value<int?>(
                  _optInt(entMap?['valid_until_ms']),
                ),
                version: Value<int>(version),
                createdAtMs: Value<int>(createdAtMs),
                updatedAtMs: Value<int>(updatedAtMs),
                deletedAtMs: Value<int?>(deletedAtMs),
              ),
            );
      case SyncEntityTypes.userPreferences:
        final rawPrefId = _optString(data['id']);
        final canonicalPrefId =
            (rawPrefId != null && rawPrefId.isNotEmpty) ? rawPrefId : entityId;
        final replacedPrefRows = await (_db.select(_db.localUserPreferences)
              ..where(
                ($LocalUserPreferencesTable t) =>
                    t.userId.equals(userId) & t.id.equals(canonicalPrefId).not(),
              ))
            .get();
        await (_db.delete(_db.localUserPreferences)
              ..where(
                ($LocalUserPreferencesTable t) =>
                    t.userId.equals(userId) & t.id.equals(canonicalPrefId).not(),
              ))
            .go();
        final stalePrefIds = <String>{
          for (final r in replacedPrefRows) r.id,
          if (canonicalPrefId != entityId) entityId,
        }..remove(canonicalPrefId);
        if (stalePrefIds.isNotEmpty) {
          await (_db.update(_db.syncOutbox)
                ..where(
                  ($SyncOutboxTable t) =>
                      t.entityType.equals(SyncEntityTypes.userPreferences) &
                      t.entityId.isIn(stalePrefIds.toList(growable: false)),
                ))
              .write(SyncOutboxCompanion(entityId: Value<String>(canonicalPrefId)));
        }
        await _db.into(_db.localUserPreferences).insertOnConflictUpdate(
              LocalUserPreferencesCompanion(
                id: Value<String>(canonicalPrefId),
                userId: Value<String>(userId),
                weightUnit:
                    Value<String>(_optString(data['weight_unit']) ?? 'kg'),
                heightUnit:
                    Value<String>(_optString(data['height_unit']) ?? 'cm'),
                foodUnit: Value<String>(_optString(data['food_unit']) ?? 'g'),
                energyUnit:
                    Value<String>(_optString(data['energy_unit']) ?? 'kcal'),
                waterUnit: Value<String>(_optString(data['water_unit']) ?? 'ml'),
                timeFormat:
                    Value<String>(_optString(data['time_format']) ?? '24h'),
                weekStart:
                    Value<String>(_optString(data['week_start']) ?? 'monday'),
                decimalSeparator: Value<String>(
                  _optString(data['decimal_separator']) ?? 'comma',
                ),
                defaultWaterStepMl: Value<int>(
                  _optInt(data['default_water_step_ml']) ?? 250,
                ),
                mealReminderEnabled: Value<bool>(
                  _optBool(data['meal_reminder_enabled']) ?? false,
                ),
                mealReminderTime: Value<String>(
                  _optString(data['meal_reminder_time']) ?? '14:00',
                ),
                waterReminderEnabled: Value<bool>(
                  _optBool(data['water_reminder_enabled']) ?? false,
                ),
                healthSyncEnabled: Value<bool>(
                  _optBool(data['health_sync_enabled']) ?? false,
                ),
                version: Value<int>(version),
                createdAtMs: Value<int>(createdAtMs),
                updatedAtMs: Value<int>(updatedAtMs),
                deletedAtMs: Value<int?>(deletedAtMs),
              ),
            );
      case SyncEntityTypes.userMealSlot:
        final slotIndex = _reqInt(data['slot_index'], 'slot_index');
        if (deletedAtMs == null) {
          final conflictingSlots = await (_db.select(_db.localUserMealSlots)
                ..where(
                  ($LocalUserMealSlotsTable t) =>
                      t.userId.equals(userId) &
                      t.slotIndex.equals(slotIndex) &
                      t.id.equals(entityId).not() &
                      t.deletedAtMs.isNull(),
                ))
              .get();
          for (final other in conflictingSlots) {
            final keepLocal = await _outbox.hasNewerLocalMutation(
              entityType: SyncEntityTypes.userMealSlot,
              entityId: other.id,
              updatedAtMs: updatedAtMs,
            );
            if (!keepLocal) {
              await (_db.update(_db.localUserMealSlots)
                    ..where(($LocalUserMealSlotsTable t) => t.id.equals(other.id)))
                  .write(
                LocalUserMealSlotsCompanion(
                  deletedAtMs: Value<int?>(updatedAtMs),
                  updatedAtMs: Value<int>(updatedAtMs),
                ),
              );
            }
          }
        }
        await _db.into(_db.localUserMealSlots).insertOnConflictUpdate(
              LocalUserMealSlotsCompanion(
                id: Value<String>(entityId),
                userId: Value<String>(userId),
                slotIndex: Value<int>(slotIndex),
                name: Value<String>(_reqString(data['name'], 'name')),
                version: Value<int>(version),
                createdAtMs: Value<int>(createdAtMs),
                updatedAtMs: Value<int>(updatedAtMs),
                deletedAtMs: Value<int?>(deletedAtMs),
              ),
            );
      case SyncEntityTypes.nutritionGoal:
        final rawGoalId = _optString(data['id']);
        final canonicalGoalId =
            (rawGoalId != null && rawGoalId.isNotEmpty) ? rawGoalId : entityId;
        final replacedGoalRows = await (_db.select(_db.localNutritionGoals)
              ..where(
                ($LocalNutritionGoalsTable t) =>
                    t.userId.equals(userId) & t.id.equals(canonicalGoalId).not(),
              ))
            .get();
        await (_db.delete(_db.localNutritionGoals)
              ..where(
                ($LocalNutritionGoalsTable t) =>
                    t.userId.equals(userId) & t.id.equals(canonicalGoalId).not(),
              ))
            .go();
        final staleGoalIds = <String>{
          for (final r in replacedGoalRows) r.id,
          if (canonicalGoalId != entityId) entityId,
        }..remove(canonicalGoalId);
        if (staleGoalIds.isNotEmpty) {
          await (_db.update(_db.syncOutbox)
                ..where(
                  ($SyncOutboxTable t) =>
                      t.entityType.equals(SyncEntityTypes.nutritionGoal) &
                      t.entityId.isIn(staleGoalIds.toList(growable: false)),
                ))
              .write(SyncOutboxCompanion(entityId: Value<String>(canonicalGoalId)));
        }
        await _db.into(_db.localNutritionGoals).insertOnConflictUpdate(
              LocalNutritionGoalsCompanion(
                id: Value<String>(canonicalGoalId),
                userId: Value<String>(userId),
                targetKcal:
                    Value<int>(_reqInt(data['target_kcal'], 'target_kcal')),
                maintenanceKcal: Value<int>(
                  _reqInt(data['maintenance_kcal'], 'maintenance_kcal'),
                ),
                dietType:
                    Value<String>(_optString(data['diet_type']) ?? 'balanced'),
                proteinPct:
                    Value<int>(_reqInt(data['protein_pct'], 'protein_pct')),
                carbsPct: Value<int>(_reqInt(data['carbs_pct'], 'carbs_pct')),
                fatsPct: Value<int>(_reqInt(data['fats_pct'], 'fats_pct')),
                lockedMacro: Value<String?>(_optString(data['locked_macro'])),
                exerciseDaysPerWeek: Value<int>(
                  _optInt(data['exercise_days_per_week']) ?? 4,
                ),
                goalDeltaPct:
                    Value<double>(_optDouble(data['goal_delta_pct']) ?? 0),
                waterGoalMl: Value<int>(_optInt(data['water_goal_ml']) ?? 2500),
                bmrKcal: data.containsKey('bmr_kcal')
                    ? Value<int?>(_optInt(data['bmr_kcal']))
                    : const Value<int?>.absent(),
                version: Value<int>(version),
                createdAtMs: Value<int>(createdAtMs),
                updatedAtMs: Value<int>(updatedAtMs),
                deletedAtMs: Value<int?>(deletedAtMs),
              ),
            );
      case SyncEntityTypes.weightEntry:
        await _db.into(_db.localWeightEntries).insertOnConflictUpdate(
              LocalWeightEntriesCompanion(
                id: Value<String>(entityId),
                userId: Value<String>(userId),
                weightKg:
                    Value<double>(_reqDouble(data['weight_kg'], 'weight_kg')),
                loggedDateIso: Value<String>(
                  _reqString(data['logged_date'], 'logged_date'),
                ),
                recordedAtMs: Value<int>(
                  _reqInt(data['recorded_at_ms'], 'recorded_at_ms'),
                ),
                contextTag:
                    Value<String>(_optString(data['context_tag']) ?? 'fasted'),
                note: Value<String?>(_optString(data['note'])),
                externalSource: Value<String>(
                  _optString(data['external_source']) ?? 'manual',
                ),
                version: Value<int>(version),
                createdAtMs: Value<int>(createdAtMs),
                updatedAtMs: Value<int>(updatedAtMs),
                deletedAtMs: Value<int?>(deletedAtMs),
              ),
            );
      case SyncEntityTypes.foodItem:
        final microRaw = data['micronutrients'];
        final micro = microRaw is Map<String, Object?> ? microRaw : null;
        final source = _optString(data['source']) ?? 'user';
        final resolvedOwnerUserId = data.containsKey('owner_user_id')
            ? _optString(data['owner_user_id'])
            : (source == 'user' ? userId : null);
        await _db.into(_db.localFoods).insertOnConflictUpdate(
              LocalFoodsCompanion(
                id: Value<String>(entityId),
                ownerUserId: Value<String?>(resolvedOwnerUserId),
                name: Value<String>(_reqString(data['name'], 'name')),
                brand: Value<String?>(_optString(data['brand'])),
                barcode: Value<String?>(_optString(data['barcode'])),
                source: Value<String>(source),
                baseAmountG:
                    Value<double>(_optDouble(data['base_amount_g']) ?? 100),
                defaultServingG:
                    Value<double>(_optDouble(data['default_serving_g']) ?? 100),
                servingLabel:
                    Value<String>(_optString(data['serving_label']) ?? 'g'),
                kcal: Value<double>(_reqDouble(data['kcal'], 'kcal')),
                proteinG:
                    Value<double>(_reqDouble(data['protein_g'], 'protein_g')),
                carbsG: Value<double>(_reqDouble(data['carbs_g'], 'carbs_g')),
                fatsG: Value<double>(_reqDouble(data['fats_g'], 'fats_g')),
                sugarsG: Value<double?>(_optDouble(micro?['sugars_g'])),
                fiberG: Value<double?>(_optDouble(micro?['fiber_g'])),
                saturatedFatG:
                    Value<double?>(_optDouble(micro?['saturated_fat_g'])),
                monounsaturatedFatG: Value<double?>(
                  _optDouble(micro?['monounsaturated_fat_g']),
                ),
                polyunsaturatedFatG: Value<double?>(
                  _optDouble(micro?['polyunsaturated_fat_g']),
                ),
                transFatG: Value<double?>(_optDouble(micro?['trans_fat_g'])),
                saltG: Value<double?>(_optDouble(micro?['salt_g'])),
                sodiumMg: Value<double?>(_optDouble(micro?['sodium_mg'])),
                cholesterolMg:
                    Value<double?>(_optDouble(micro?['cholesterol_mg'])),
                version: Value<int>(version),
                createdAtMs: Value<int>(createdAtMs),
                updatedAtMs: Value<int>(updatedAtMs),
                deletedAtMs: Value<int?>(deletedAtMs),
              ),
            );
      case SyncEntityTypes.recipe:
        await _db.into(_db.localRecipes).insertOnConflictUpdate(
              LocalRecipesCompanion(
                id: Value<String>(entityId),
                userId: Value<String>(userId),
                name: Value<String>(_reqString(data['name'], 'name')),
                servingsYield:
                    Value<double>(_optDouble(data['servings_yield']) ?? 1),
                version: Value<int>(version),
                createdAtMs: Value<int>(createdAtMs),
                updatedAtMs: Value<int>(updatedAtMs),
                deletedAtMs: Value<int?>(deletedAtMs),
              ),
            );
        final ingRaw = data['ingredients'];
        if (ingRaw is List<Object?>) {
          final incomingIds = <String>{};
          final parsedIngredients = <Map<String, Object?>>[];
          for (final item in ingRaw) {
            if (item is! Map<String, Object?>) {
              continue;
            }
            final ingId = _reqString(item['id'], 'ingredient.id');
            incomingIds.add(ingId);
            parsedIngredients.add(item);
          }

          await (_db.update(_db.localRecipeIngredients)
                ..where(
                  ($LocalRecipeIngredientsTable t) =>
                      t.recipeId.equals(entityId) &
                      t.deletedAtMs.isNull() &
                      (incomingIds.isEmpty
                          ? const Constant<bool>(true)
                          : t.id.isNotIn(incomingIds)),
                ))
              .write(
            LocalRecipeIngredientsCompanion(
              version: Value<int>(version),
              updatedAtMs: Value<int>(updatedAtMs),
              deletedAtMs: Value<int?>(updatedAtMs),
            ),
          );

          for (final item in parsedIngredients) {
            await _db.into(_db.localRecipeIngredients).insertOnConflictUpdate(
                  LocalRecipeIngredientsCompanion(
                    id: Value<String>(_reqString(item['id'], 'ingredient.id')),
                    recipeId: Value<String>(entityId),
                    foodId: Value<String>(
                      _reqString(item['food_id'], 'ingredient.food_id'),
                    ),
                    amountG: Value<double>(
                      _reqDouble(item['amount_g'], 'ingredient.amount_g'),
                    ),
                    position: Value<int>(_optInt(item['position']) ?? 0),
                    version: Value<int>(version),
                    createdAtMs: Value<int>(createdAtMs),
                    updatedAtMs: Value<int>(updatedAtMs),
                    deletedAtMs: const Value<int?>(null),
                  ),
                );
          }
        }
      case SyncEntityTypes.diaryEntry:
        await _db.into(_db.localDiaryEntries).insertOnConflictUpdate(
              LocalDiaryEntriesCompanion(
                id: Value<String>(entityId),
                userId: Value<String>(userId),
                diaryDateIso:
                    Value<String>(_reqString(data['diary_date'], 'diary_date')),
                mealSlotId: Value<String>(
                  _reqString(data['meal_slot_id'], 'meal_slot_id'),
                ),
                foodId: Value<String?>(_optString(data['food_id'])),
                recipeId: Value<String?>(_optString(data['recipe_id'])),
                itemNameSnapshot: Value<String>(
                  _optString(data['item_name_snapshot']) ?? '',
                ),
                quantityG:
                    Value<double>(_reqDouble(data['quantity_g'], 'quantity_g')),
                servingsCount: Value<double?>(_optDouble(data['servings_count'])),
                kcal: Value<double>(_reqDouble(data['kcal'], 'kcal')),
                proteinG:
                    Value<double>(_reqDouble(data['protein_g'], 'protein_g')),
                carbsG: Value<double>(_reqDouble(data['carbs_g'], 'carbs_g')),
                fatsG: Value<double>(_reqDouble(data['fats_g'], 'fats_g')),
                version: Value<int>(version),
                createdAtMs: Value<int>(createdAtMs),
                updatedAtMs: Value<int>(updatedAtMs),
                deletedAtMs: Value<int?>(deletedAtMs),
              ),
            );
      case SyncEntityTypes.waterLog:
        await _db.into(_db.localWaterLogs).insertOnConflictUpdate(
              LocalWaterLogsCompanion(
                id: Value<String>(entityId),
                userId: Value<String>(userId),
                diaryDateIso:
                    Value<String>(_reqString(data['diary_date'], 'diary_date')),
                amountMl: Value<int>(_reqInt(data['amount_ml'], 'amount_ml')),
                stepUsedMl: Value<int>(_optInt(data['step_used_ml']) ?? 250),
                version: Value<int>(version),
                createdAtMs: Value<int>(createdAtMs),
                updatedAtMs: Value<int>(updatedAtMs),
                deletedAtMs: Value<int?>(deletedAtMs),
              ),
            );
      case SyncEntityTypes.exercise:
        await _db.into(_db.localExercises).insertOnConflictUpdate(
              LocalExercisesCompanion(
                id: Value<String>(entityId),
                ownerUserId: Value<String?>(_optString(data['owner_user_id'])),
                wgerId: Value<int?>(_optInt(data['wger_id'])),
                name: Value<String>(_reqString(data['name'], 'name')),
                nameEs: Value<String?>(_optString(data['name_es'])),
                nameEn: Value<String?>(_optString(data['name_en'])),
                category: Value<String>(_optString(data['category']) ?? 'other'),
                source: Value<String>(_optString(data['source']) ?? 'user'),
                equipment:
                    Value<String>(_optString(data['equipment']) ?? 'other'),
                primaryMuscle: Value<String>(
                  _reqString(data['primary_muscle'], 'primary_muscle'),
                ),
                secondaryMusclesJson: Value<String>(
                  _encodeStringList(data['secondary_muscles']),
                ),
                frontAnatomyZonesJson: Value<String>(
                  _encodeStringList(data['front_anatomy_zones']),
                ),
                backAnatomyZonesJson: Value<String>(
                  _encodeStringList(data['back_anatomy_zones']),
                ),
                trackingType: Value<String>(
                  _optString(data['tracking_type']) ?? 'weight_reps',
                ),
                notes: Value<String?>(_optString(data['notes'])),
                cachedImagePath:
                    Value<String?>(_optString(data['cached_image_path'])),
                visualRefs: Value<String>(
                  _encodeStringList(data['visual_refs']),
                ),
                version: Value<int>(version),
                createdAtMs: Value<int>(createdAtMs),
                updatedAtMs: Value<int>(updatedAtMs),
                deletedAtMs: Value<int?>(deletedAtMs),
              ),
            );
      case SyncEntityTypes.trainingPlan:
        await _db.into(_db.localTrainingPlans).insertOnConflictUpdate(
              LocalTrainingPlansCompanion(
                id: Value<String>(entityId),
                ownerUserId: Value<String?>(_optString(data['owner_user_id'])),
                name: Value<String>(_reqString(data['name'], 'name')),
                source: Value<String>(_optString(data['source']) ?? 'user'),
                goal: Value<String>(_optString(data['goal']) ?? 'general'),
                level:
                    Value<String>(_optString(data['level']) ?? 'intermediate'),
                isActive: Value<bool>(_optBool(data['is_active']) ?? false),
                version: Value<int>(version),
                createdAtMs: Value<int>(createdAtMs),
                updatedAtMs: Value<int>(updatedAtMs),
                deletedAtMs: Value<int?>(deletedAtMs),
              ),
            );
        final daysRaw = data['days'];
        if (daysRaw is List<Object?>) {
          await (_db.delete(_db.localTrainingPlanDays)
                ..where(
                  ($LocalTrainingPlanDaysTable t) => t.planId.equals(entityId),
                ))
              .go();
          for (final item in daysRaw) {
            if (item is! Map<String, Object?>) {
              continue;
            }
            await _db.into(_db.localTrainingPlanDays).insertOnConflictUpdate(
                  LocalTrainingPlanDaysCompanion(
                    id: Value<String>(_reqString(item['id'], 'day.id')),
                    planId: Value<String>(entityId),
                    dayOfWeek: Value<int>(
                      _reqInt(item['day_of_week'], 'day.day_of_week'),
                    ),
                    isRestDay:
                        Value<bool>(_optBool(item['is_rest_day']) ?? false),
                    focusTitle: Value<String?>(_optString(item['focus_title'])),
                    estimatedDurationMin: Value<int?>(
                      _optInt(item['estimated_duration_min']),
                    ),
                    workoutTemplateId: Value<String?>(
                      _optString(item['workout_template_id']),
                    ),
                    version: Value<int>(version),
                    createdAtMs: Value<int>(createdAtMs),
                    updatedAtMs: Value<int>(updatedAtMs),
                    deletedAtMs: const Value<int?>(null),
                  ),
                );
          }
        }
      case SyncEntityTypes.workoutTemplate:
        await _db.into(_db.localWorkoutTemplates).insertOnConflictUpdate(
              LocalWorkoutTemplatesCompanion(
                id: Value<String>(entityId),
                userId: Value<String>(userId),
                name: Value<String>(_reqString(data['name'], 'name')),
                focus: Value<String>(_optString(data['focus']) ?? 'general'),
                estimatedDurationMin: Value<int>(
                  _optInt(data['estimated_duration_min']) ?? 55,
                ),
                clonedFromPostId: Value<String?>(
                  _optString(data['cloned_from_post_id']),
                ),
                version: Value<int>(version),
                createdAtMs: Value<int>(createdAtMs),
                updatedAtMs: Value<int>(updatedAtMs),
                deletedAtMs: Value<int?>(deletedAtMs),
              ),
            );
        final exRaw = data['exercises'];
        if (exRaw is List<Object?>) {
          await (_db.delete(_db.localWorkoutTemplateExercises)
                ..where(
                  ($LocalWorkoutTemplateExercisesTable t) =>
                      t.workoutTemplateId.equals(entityId),
                ))
              .go();
          for (final item in exRaw) {
            if (item is! Map<String, Object?>) {
              continue;
            }
            await _db
                .into(_db.localWorkoutTemplateExercises)
                .insertOnConflictUpdate(
                  LocalWorkoutTemplateExercisesCompanion(
                    id: Value<String>(_reqString(item['id'], 'tplEx.id')),
                    workoutTemplateId: Value<String>(entityId),
                    exerciseId: Value<String>(
                      _reqString(item['exercise_id'], 'tplEx.exercise_id'),
                    ),
                    position: Value<int>(_optInt(item['position']) ?? 0),
                    targetSets: Value<int>(_optInt(item['target_sets']) ?? 3),
                    targetRepsMin: Value<int?>(_optInt(item['target_reps_min'])),
                    targetRepsMax: Value<int?>(_optInt(item['target_reps_max'])),
                    restSeconds: Value<int>(_optInt(item['rest_seconds']) ?? 90),
                    version: Value<int>(version),
                    createdAtMs: Value<int>(createdAtMs),
                    updatedAtMs: Value<int>(updatedAtMs),
                    deletedAtMs: const Value<int?>(null),
                  ),
                );
          }
        }
      case SyncEntityTypes.workoutSession:
        await _db.into(_db.localWorkoutSessions).insertOnConflictUpdate(
              LocalWorkoutSessionsCompanion(
                id: Value<String>(entityId),
                userId: Value<String>(userId),
                title: Value<String>(_reqString(data['title'], 'title')),
                mode: Value<String>(_optString(data['mode']) ?? 'free'),
                status:
                    Value<String>(_optString(data['status']) ?? 'in_progress'),
                planId: Value<String?>(_optString(data['plan_id'])),
                workoutTemplateId: Value<String?>(
                  _optString(data['workout_template_id']),
                ),
                startedAtMs: Value<int>(
                  _reqInt(data['started_at_ms'], 'started_at_ms'),
                ),
                endedAtMs: Value<int?>(_optInt(data['ended_at_ms'])),
                durationSec: Value<int?>(_optInt(data['duration_sec'])),
                totalVolumeKg: Value<double>(
                  _optDouble(data['total_volume_kg']) ?? 0,
                ),
                estimatedKcal: Value<int?>(_optInt(data['estimated_kcal'])),
                prCount: Value<int>(_optInt(data['pr_count']) ?? 0),
                notes: Value<String?>(_optString(data['notes'])),
                version: Value<int>(version),
                createdAtMs: Value<int>(createdAtMs),
                updatedAtMs: Value<int>(updatedAtMs),
                deletedAtMs: Value<int?>(deletedAtMs),
              ),
            );
      case SyncEntityTypes.workoutSet:
        await _db.into(_db.localWorkoutSets).insertOnConflictUpdate(
              LocalWorkoutSetsCompanion(
                id: Value<String>(entityId),
                userId: Value<String>(userId),
                sessionId: Value<String>(
                  _reqString(data['session_id'], 'session_id'),
                ),
                exerciseId: Value<String>(
                  _reqString(data['exercise_id'], 'exercise_id'),
                ),
                exerciseOrder:
                    Value<int>(_optInt(data['exercise_order']) ?? 0),
                setNumber: Value<int>(_optInt(data['set_number']) ?? 1),
                weightKg: Value<double?>(_optDouble(data['weight_kg'])),
                reps: Value<int?>(_optInt(data['reps'])),
                durationSec: Value<int?>(_optInt(data['duration_sec'])),
                restPlannedSec: Value<int?>(_optInt(data['rest_planned_sec'])),
                rpe: Value<double?>(_optDouble(data['rpe'])),
                isWarmup: Value<bool>(_optBool(data['is_warmup']) ?? false),
                isCompleted:
                    Value<bool>(_optBool(data['is_completed']) ?? false),
                isPr: Value<bool>(_optBool(data['is_pr']) ?? false),
                version: Value<int>(version),
                createdAtMs: Value<int>(createdAtMs),
                updatedAtMs: Value<int>(updatedAtMs),
                deletedAtMs: Value<int?>(deletedAtMs),
              ),
            );
      case SyncEntityTypes.personalRecord:
        await _db.into(_db.localPersonalRecords).insertOnConflictUpdate(
              LocalPersonalRecordsCompanion(
                id: Value<String>(entityId),
                userId: Value<String>(userId),
                exerciseId: Value<String>(
                  _reqString(data['exercise_id'], 'exercise_id'),
                ),
                sessionId: Value<String>(
                  _reqString(data['session_id'], 'session_id'),
                ),
                recordType: Value<String>(
                  _reqString(data['record_type'], 'record_type'),
                ),
                valueKg:
                    Value<double>(_reqDouble(data['value_kg'], 'value_kg')),
                achievedAtMs: Value<int>(
                  _reqInt(data['achieved_at_ms'], 'achieved_at_ms'),
                ),
                version: Value<int>(version),
                createdAtMs: Value<int>(createdAtMs),
                updatedAtMs: Value<int>(updatedAtMs),
                deletedAtMs: Value<int?>(deletedAtMs),
              ),
            );
      case SyncEntityTypes.dailyActivityMetric:
        await _db.into(_db.localDailyActivityMetrics).insertOnConflictUpdate(
              LocalDailyActivityMetricsCompanion(
                id: Value<String>(entityId),
                userId: Value<String>(userId),
                activityDateIso: Value<String>(
                  _reqString(data['activity_date'], 'activity_date'),
                ),
                stepsCount: Value<int>(_optInt(data['steps_count']) ?? 0),
                distanceM: Value<int>(_optInt(data['distance_m']) ?? 0),
                stepsKcal: Value<int>(_optInt(data['steps_kcal']) ?? 0),
                activeMinutes:
                    Value<int>(_optInt(data['active_minutes']) ?? 0),
                externalSource: Value<String>(
                  _optString(data['external_source']) ?? 'manual',
                ),
                version: Value<int>(version),
                createdAtMs: Value<int>(createdAtMs),
                updatedAtMs: Value<int>(updatedAtMs),
                deletedAtMs: Value<int?>(deletedAtMs),
              ),
            );
    }
  }
}

String _encodeStringList(Object? raw) {
  if (raw is List<Object?>) {
    final strings = raw.whereType<String>().toList(growable: false);
    return jsonEncode(strings);
  }
  return '[]';
}

String _reqString(Object? raw, String field) {
  if (raw is String) {
    return raw;
  }
  throw FormatException('SyncEntityApplier: expected string for $field');
}

String? _optString(Object? raw) => raw is String ? raw : null;

int _reqInt(Object? raw, String field) {
  if (raw is int) {
    return raw;
  }
  if (raw is num) {
    return raw.toInt();
  }
  throw FormatException('SyncEntityApplier: expected int for $field');
}

int? _optInt(Object? raw) {
  if (raw == null) {
    return null;
  }
  if (raw is int) {
    return raw;
  }
  if (raw is num) {
    return raw.toInt();
  }
  return null;
}

double _reqDouble(Object? raw, String field) {
  if (raw is num) {
    return raw.toDouble();
  }
  throw FormatException('SyncEntityApplier: expected double for $field');
}

double? _optDouble(Object? raw) => raw is num ? raw.toDouble() : null;

bool? _optBool(Object? raw) => raw is bool ? raw : null;
