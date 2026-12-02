import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:iron_mobile/core/database/tables.dart';
import 'package:iron_mobile/core/sync/sync_constants.dart';

export 'package:iron_mobile/core/database/tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: <Type>[
    LocalUsers,
    LocalUserPreferences,
    LocalUserMealSlots,
    LocalNutritionGoals,
    LocalWeightEntries,
    LocalFoods,
    LocalRecipes,
    LocalRecipeIngredients,
    LocalDiaryEntries,
    LocalWaterLogs,
    LocalExercises,
    LocalTrainingPlans,
    LocalTrainingPlanDays,
    LocalWorkoutTemplates,
    LocalWorkoutTemplateExercises,
    LocalWorkoutSessions,
    LocalWorkoutSets,
    LocalPersonalRecords,
    LocalDailyActivityMetrics,
    SyncOutbox,
    SyncMetadata,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openDefaultConnection());

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (Migrator m) async {
          await m.createAll();
          await _createSecondaryIndexes();
        },
        onUpgrade: (Migrator m, int from, int to) async {
          if (from < 2) {
            await m.addColumn(localUsers, localUsers.entitlementValidUntilMs);
            await m.addColumn(localNutritionGoals, localNutritionGoals.bmrKcal);
            await m.addColumn(localExercises, localExercises.nameEs);
            await m.addColumn(localExercises, localExercises.nameEn);
            await m.addColumn(localExercises, localExercises.category);
            await m.addColumn(localExercises, localExercises.visualRefs);
            await m.addColumn(syncMetadata, syncMetadata.exercisesCatalogEtag);
          }
          if (from < 3) {
            await m.addColumn(syncMetadata, syncMetadata.foodsCatalogEtag);
            await _createSecondaryIndexes();
          }
        },
        beforeOpen: (OpeningDetails details) async {
          await customStatement('PRAGMA foreign_keys = ON;');
        },
      );

  Future<void> _createSecondaryIndexes() async {
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_local_foods_barcode ON local_foods (barcode) WHERE deleted_at_ms IS NULL;',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_local_foods_public_catalog ON local_foods (updated_at_ms, id) WHERE owner_user_id IS NULL AND deleted_at_ms IS NULL;',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_local_foods_owner_name ON local_foods (owner_user_id, name) WHERE deleted_at_ms IS NULL;',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_local_recipes_user_active ON local_recipes (user_id, updated_at_ms DESC) WHERE deleted_at_ms IS NULL;',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_local_recipe_ingredients_recipe ON local_recipe_ingredients (recipe_id, position) WHERE deleted_at_ms IS NULL;',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_local_diary_date ON local_diary_entries (user_id, diary_date_iso) WHERE deleted_at_ms IS NULL;',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_local_diary_user_date_slot ON local_diary_entries (user_id, diary_date_iso, meal_slot_id) WHERE deleted_at_ms IS NULL;',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_local_water_logs_user_date ON local_water_logs (user_id, diary_date_iso) WHERE deleted_at_ms IS NULL;',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_local_sessions_started ON local_workout_sessions (user_id, started_at_ms DESC) WHERE deleted_at_ms IS NULL;',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_local_pr_user_exercise ON local_personal_records (user_id, exercise_id) WHERE deleted_at_ms IS NULL;',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_local_exercises_category ON local_exercises (category) WHERE deleted_at_ms IS NULL;',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_local_weight_entries_user_date ON local_weight_entries (user_id, logged_date_iso DESC) WHERE deleted_at_ms IS NULL;',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_sync_outbox_pending ON sync_outbox (status, client_updated_at_ms ASC);',
    );
  }

  /// Reactive stream of pending outbox mutations count (Single Source of Truth for sync indicator).
  Stream<int> watchPendingOutboxCount() {
    final countExp = syncOutbox.operationId.count();
    final query = selectOnly(syncOutbox)
      ..addColumns(<Expression<Object>>[countExp])
      ..where(syncOutbox.status.equals('PENDING'));
    return query.map((TypedResult row) => row.read(countExp) ?? 0).watchSingle();
  }

  /// Reactive stream of the active local user profile (`deleted_at_ms IS NULL`).
  Stream<LocalUser?> watchPrimaryUser() {
    final query = select(localUsers)
      ..where(($LocalUsersTable t) => t.deletedAtMs.isNull())
      ..limit(1);
    return query.watchSingleOrNull();
  }

  /// Purges all user-scoped tables and pending outbox items upon logout (Rule 03-sync-and-security),
  /// while retaining shared read-only catalog rows (`owner_user_id IS NULL`) and catalog ETag metadata
  /// for offline readiness.
  Future<void> purgeUserSessionData() async {
    await transaction(() async {
      await delete(syncOutbox).go();
      await (delete(syncMetadata)
            ..where(
              ($SyncMetadataTable t) => t.streamKey.isNotIn(<String>[
                SyncStreamKeys.exercisesCatalog,
                SyncStreamKeys.foodsCatalog,
              ]),
            ))
          .go();
      await delete(localPersonalRecords).go();
      await delete(localWorkoutSets).go();
      await delete(localWorkoutSessions).go();
      await delete(localWorkoutTemplateExercises).go();
      await delete(localWorkoutTemplates).go();
      final publicPlanIds = selectOnly(localTrainingPlans)
        ..addColumns(<Expression<Object>>[localTrainingPlans.id])
        ..where(localTrainingPlans.ownerUserId.isNull());
      await (delete(localTrainingPlanDays)
            ..where(($LocalTrainingPlanDaysTable t) => t.planId.isNotInQuery(publicPlanIds)))
          .go();
      await (delete(localTrainingPlans)
            ..where(($LocalTrainingPlansTable t) => t.ownerUserId.isNotNull()))
          .go();
      await (delete(localExercises)
            ..where(($LocalExercisesTable t) => t.ownerUserId.isNotNull()))
          .go();
      await delete(localWaterLogs).go();
      await delete(localDiaryEntries).go();
      await delete(localRecipeIngredients).go();
      await delete(localRecipes).go();
      await (delete(localFoods)..where(($LocalFoodsTable t) => t.ownerUserId.isNotNull())).go();
      await delete(localWeightEntries).go();
      await delete(localNutritionGoals).go();
      await delete(localUserMealSlots).go();
      await delete(localUserPreferences).go();
      await delete(localDailyActivityMetrics).go();
      await delete(localUsers).go();
    });
  }

  static QueryExecutor _openDefaultConnection() {
    return driftDatabase(name: 'iron_offline_v1');
  }
}

final Provider<AppDatabase> appDatabaseProvider = Provider<AppDatabase>((Ref ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final StreamProvider<int> pendingOutboxCountProvider = StreamProvider<int>((Ref ref) {
  return ref.watch(appDatabaseProvider).watchPendingOutboxCount();
});

final StreamProvider<LocalUser?> primaryUserStreamProvider = StreamProvider<LocalUser?>((Ref ref) {
  return ref.watch(appDatabaseProvider).watchPrimaryUser();
});
