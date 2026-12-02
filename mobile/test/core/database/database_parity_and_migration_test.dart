import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iron_mobile/core/database/app_database.dart';
import 'package:iron_mobile/core/sync/sync_constants.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;

void main() {
  test(
    'Drift v2 schema exposes Sprint 1A parity columns, category index, and SyncMetadata ETag',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      final nowMs =
          DateTime.utc(2026, 11, 30, 21, 0, 0, 789).millisecondsSinceEpoch;

      // Verify idx_local_exercises_category exists
      final indexRows = await db
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type = 'index' AND name = 'idx_local_exercises_category';",
          )
          .get();
      expect(indexRows.length, 1);

      // Verify LocalExercises parity with 00005_exercise_catalog_metadata.sql
      await db.into(db.localExercises).insert(
            LocalExercisesCompanion.insert(
              id: '01937e50-0000-7000-8000-000000000101',
              name: 'Press militar con barra',
              nameEs: const Value<String?>('Press militar con barra'),
              nameEn: const Value<String?>('Barbell overhead press'),
              category: const Value<String>('shoulders'),
              source: 'wger',
              equipment: 'barbell',
              primaryMuscle: 'shoulders',
              visualRefs: const Value<String>(
                '["https://wger.de/media/exercise-images/119/1.png"]',
              ),
              createdAtMs: nowMs,
              updatedAtMs: nowMs,
            ),
          );

      final ex = await (db.select(db.localExercises)
            ..where(($LocalExercisesTable t) => t.category.equals('shoulders')))
          .getSingle();
      expect(ex.nameEs, 'Press militar con barra');
      expect(ex.nameEn, 'Barbell overhead press');
      expect(ex.category, 'shoulders');
      expect(ex.visualRefs, contains('119/1.png'));

      // Verify LocalNutritionGoals bmr_kcal & LocalUsers start_weight_kg + entitlementValidUntilMs
      await db.into(db.localUsers).insert(
            LocalUsersCompanion.insert(
              id: '01937e50-0000-7000-8000-000000000001',
              email: 'elena@iron.app',
              handle: 'elena456',
              displayName: 'Elena Morales',
              startWeightKg: const Value<double?>(64.5),
              entitlementValidUntilMs: Value<int?>(nowMs + 86400000),
              createdAtMs: nowMs,
              updatedAtMs: nowMs,
            ),
          );

      await db.into(db.localNutritionGoals).insert(
            LocalNutritionGoalsCompanion.insert(
              id: '01937e50-0000-7000-8000-000000000201',
              userId: '01937e50-0000-7000-8000-000000000001',
              targetKcal: 2100,
              maintenanceKcal: 2300,
              proteinPct: 30,
              carbsPct: 40,
              fatsPct: 30,
              bmrKcal: const Value<int?>(1420),
              createdAtMs: nowMs,
              updatedAtMs: nowMs,
            ),
          );

      final goal = await db.select(db.localNutritionGoals).getSingle();
      expect(goal.bmrKcal, 1420);

      // Verify SyncMetadata stores cursor_ts, cursor_id, and exercises_catalog_etag
      await db.into(db.syncMetadata).insert(
            SyncMetadataCompanion.insert(
              streamKey: SyncStreamKeys.exercisesCatalog,
              cursorTs: const Value<String?>('2026-11-30T21:00:00.789Z'),
              cursorId: const Value<String?>(
                '01937e50-0000-7000-8000-000000000101',
              ),
              exercisesCatalogEtag: const Value<String?>('"etag-v2-abc"'),
            ),
          );

      final meta = await (db.select(db.syncMetadata)
            ..where(
              ($SyncMetadataTable t) =>
                  t.streamKey.equals(SyncStreamKeys.exercisesCatalog),
            ))
          .getSingle();
      expect(meta.exercisesCatalogEtag, '"etag-v2-abc"');
      expect(meta.cursorTs, '2026-11-30T21:00:00.789Z');
    },
  );

  test(
    'Real SQLite v1 -> v2 migration preserves existing rows and adds Sprint 1A parity columns',
    () async {
      final tempDir = Directory.systemTemp.createTempSync('iron_drift_mig_');
      addTearDown(() => tempDir.deleteSync(recursive: true));
      final dbFile = File('${tempDir.path}/legacy_v1.sqlite');

      // Seed a real v1 SQLite database manually before opening AppDatabase (schemaVersion=2).
      final rawDb = sqlite.sqlite3.open(dbFile.path);
      rawDb.execute('''
        CREATE TABLE local_users (
          id TEXT PRIMARY KEY,
          created_at_ms INTEGER NOT NULL,
          updated_at_ms INTEGER NOT NULL,
          deleted_at_ms INTEGER,
          version INTEGER NOT NULL DEFAULT 1,
          email TEXT NOT NULL,
          handle TEXT NOT NULL,
          display_name TEXT NOT NULL,
          bio TEXT NOT NULL DEFAULT '',
          specialty TEXT NOT NULL DEFAULT 'general',
          avatar_preset TEXT,
          avatar_url TEXT,
          birth_date_iso TEXT,
          biological_sex TEXT,
          height_cm REAL,
          start_weight_kg REAL,
          goal_weight_kg REAL,
          plan_tier TEXT NOT NULL DEFAULT 'free',
          max_custom_exercises INTEGER DEFAULT 6,
          max_custom_workouts INTEGER DEFAULT 4
        );
        CREATE TABLE local_nutrition_goals (
          id TEXT PRIMARY KEY,
          created_at_ms INTEGER NOT NULL,
          updated_at_ms INTEGER NOT NULL,
          deleted_at_ms INTEGER,
          version INTEGER NOT NULL DEFAULT 1,
          user_id TEXT NOT NULL,
          target_kcal INTEGER NOT NULL,
          maintenance_kcal INTEGER NOT NULL,
          diet_type TEXT NOT NULL DEFAULT 'balanced',
          protein_pct INTEGER NOT NULL,
          carbs_pct INTEGER NOT NULL,
          fats_pct INTEGER NOT NULL,
          locked_macro TEXT,
          exercise_days_per_week INTEGER NOT NULL DEFAULT 4,
          goal_delta_pct REAL NOT NULL DEFAULT 0,
          water_goal_ml INTEGER NOT NULL DEFAULT 2500
        );
        CREATE TABLE local_exercises (
          id TEXT PRIMARY KEY,
          created_at_ms INTEGER NOT NULL,
          updated_at_ms INTEGER NOT NULL,
          deleted_at_ms INTEGER,
          version INTEGER NOT NULL DEFAULT 1,
          owner_user_id TEXT,
          wger_id INTEGER,
          name TEXT NOT NULL,
          source TEXT NOT NULL,
          equipment TEXT NOT NULL,
          primary_muscle TEXT NOT NULL,
          secondary_muscles_json TEXT NOT NULL DEFAULT '[]',
          front_anatomy_zones_json TEXT NOT NULL DEFAULT '[]',
          back_anatomy_zones_json TEXT NOT NULL DEFAULT '[]',
          tracking_type TEXT NOT NULL DEFAULT 'weight_reps',
          notes TEXT,
          cached_image_path TEXT
        );
        CREATE TABLE local_weight_entries (
          id TEXT PRIMARY KEY,
          created_at_ms INTEGER NOT NULL,
          updated_at_ms INTEGER NOT NULL,
          deleted_at_ms INTEGER,
          version INTEGER NOT NULL DEFAULT 1,
          user_id TEXT NOT NULL,
          weight_kg REAL NOT NULL,
          logged_date_iso TEXT NOT NULL,
          recorded_at_ms INTEGER NOT NULL,
          context_tag TEXT NOT NULL DEFAULT 'fasted',
          note TEXT,
          external_source TEXT NOT NULL DEFAULT 'manual'
        );
        CREATE TABLE local_foods (
          id TEXT PRIMARY KEY,
          created_at_ms INTEGER NOT NULL,
          updated_at_ms INTEGER NOT NULL,
          deleted_at_ms INTEGER,
          version INTEGER NOT NULL DEFAULT 1,
          owner_user_id TEXT,
          name TEXT NOT NULL,
          brand TEXT,
          barcode TEXT,
          source TEXT NOT NULL,
          base_amount_g REAL NOT NULL DEFAULT 100,
          default_serving_g REAL NOT NULL DEFAULT 100,
          serving_label TEXT NOT NULL DEFAULT 'g',
          kcal REAL NOT NULL,
          protein_g REAL NOT NULL,
          carbs_g REAL NOT NULL,
          fats_g REAL NOT NULL,
          sugars_g REAL,
          fiber_g REAL,
          saturated_fat_g REAL,
          monounsaturated_fat_g REAL,
          polyunsaturated_fat_g REAL,
          trans_fat_g REAL,
          salt_g REAL,
          sodium_mg REAL,
          cholesterol_mg REAL
        );
        CREATE TABLE local_recipes (
          id TEXT PRIMARY KEY,
          created_at_ms INTEGER NOT NULL,
          updated_at_ms INTEGER NOT NULL,
          deleted_at_ms INTEGER,
          version INTEGER NOT NULL DEFAULT 1,
          user_id TEXT NOT NULL,
          name TEXT NOT NULL,
          servings_yield REAL NOT NULL DEFAULT 1
        );
        CREATE TABLE local_recipe_ingredients (
          id TEXT PRIMARY KEY,
          created_at_ms INTEGER NOT NULL,
          updated_at_ms INTEGER NOT NULL,
          deleted_at_ms INTEGER,
          version INTEGER NOT NULL DEFAULT 1,
          recipe_id TEXT NOT NULL,
          food_id TEXT NOT NULL,
          amount_g REAL NOT NULL,
          position INTEGER NOT NULL DEFAULT 0
        );
        CREATE TABLE local_diary_entries (
          id TEXT PRIMARY KEY,
          created_at_ms INTEGER NOT NULL,
          updated_at_ms INTEGER NOT NULL,
          deleted_at_ms INTEGER,
          version INTEGER NOT NULL DEFAULT 1,
          user_id TEXT NOT NULL,
          diary_date_iso TEXT NOT NULL,
          meal_slot_id TEXT NOT NULL,
          food_id TEXT,
          recipe_id TEXT,
          item_name_snapshot TEXT NOT NULL,
          quantity_g REAL NOT NULL,
          servings_count REAL,
          kcal REAL NOT NULL,
          protein_g REAL NOT NULL,
          carbs_g REAL NOT NULL,
          fats_g REAL NOT NULL
        );
        CREATE TABLE local_water_logs (
          id TEXT PRIMARY KEY,
          created_at_ms INTEGER NOT NULL,
          updated_at_ms INTEGER NOT NULL,
          deleted_at_ms INTEGER,
          version INTEGER NOT NULL DEFAULT 1,
          user_id TEXT NOT NULL,
          diary_date_iso TEXT NOT NULL,
          amount_ml INTEGER NOT NULL,
          step_used_ml INTEGER NOT NULL DEFAULT 250
        );
        CREATE TABLE local_workout_sessions (
          id TEXT PRIMARY KEY,
          created_at_ms INTEGER NOT NULL,
          updated_at_ms INTEGER NOT NULL,
          deleted_at_ms INTEGER,
          version INTEGER NOT NULL DEFAULT 1,
          user_id TEXT NOT NULL,
          title TEXT NOT NULL,
          mode TEXT NOT NULL,
          status TEXT NOT NULL,
          plan_id TEXT,
          workout_template_id TEXT,
          started_at_ms INTEGER NOT NULL,
          ended_at_ms INTEGER,
          duration_sec INTEGER,
          total_volume_kg REAL NOT NULL DEFAULT 0,
          estimated_kcal INTEGER,
          pr_count INTEGER NOT NULL DEFAULT 0,
          notes TEXT
        );
        CREATE TABLE local_personal_records (
          id TEXT PRIMARY KEY,
          created_at_ms INTEGER NOT NULL,
          updated_at_ms INTEGER NOT NULL,
          deleted_at_ms INTEGER,
          version INTEGER NOT NULL DEFAULT 1,
          user_id TEXT NOT NULL,
          exercise_id TEXT NOT NULL,
          session_id TEXT NOT NULL,
          record_type TEXT NOT NULL,
          value_kg REAL NOT NULL,
          achieved_at_ms INTEGER NOT NULL
        );
        CREATE TABLE sync_outbox (
          operation_id TEXT PRIMARY KEY,
          entity_type TEXT NOT NULL,
          entity_id TEXT NOT NULL,
          op_type TEXT NOT NULL,
          depends_on_entity_id TEXT,
          payload_json TEXT NOT NULL,
          base_version INTEGER NOT NULL DEFAULT 0,
          client_updated_at_ms INTEGER NOT NULL,
          retry_count INTEGER NOT NULL DEFAULT 0,
          status TEXT NOT NULL DEFAULT 'PENDING',
          last_error TEXT
        );
        CREATE TABLE sync_metadata (
          stream_key TEXT PRIMARY KEY,
          cursor_ts TEXT,
          cursor_id TEXT,
          last_pulled_at_ms INTEGER,
          last_pushed_at_ms INTEGER
        );
        INSERT INTO local_exercises (
          id, created_at_ms, updated_at_ms, version, name, source, equipment, primary_muscle
        ) VALUES (
          'ex-legacy-1', 1764500000000, 1764500000000, 1, 'Sentadilla trasera', 'wger', 'barbell', 'quads'
        );
        PRAGMA user_version = 1;
      ''');
      rawDb.dispose();

      final migratedDb = AppDatabase(NativeDatabase(dbFile));
      addTearDown(migratedDb.close);

      final exercises = await migratedDb.select(migratedDb.localExercises).get();
      expect(exercises.length, 1);
      expect(exercises.first.name, 'Sentadilla trasera');
      expect(exercises.first.category, 'other');
      expect(exercises.first.visualRefs, '[]');

      final idxRows = await migratedDb
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type = 'index' AND name = 'idx_local_exercises_category';",
          )
          .get();
      expect(idxRows.length, 1);
    },
  );

  test(
    'Real SQLite v2 -> v3 migration preserves nutrition data, adds foods_catalog_etag, and creates Sprint 2A indexes',
    () async {
      final tempDir = Directory.systemTemp.createTempSync('iron_drift_mig_v3_');
      addTearDown(() => tempDir.deleteSync(recursive: true));
      final dbFile = File('${tempDir.path}/legacy_v2.sqlite');

      final rawDb = sqlite.sqlite3.open(dbFile.path);
      rawDb.execute('''
        CREATE TABLE local_users (
          id TEXT PRIMARY KEY,
          created_at_ms INTEGER NOT NULL,
          updated_at_ms INTEGER NOT NULL,
          deleted_at_ms INTEGER,
          version INTEGER NOT NULL DEFAULT 1,
          email TEXT NOT NULL,
          handle TEXT NOT NULL,
          display_name TEXT NOT NULL,
          bio TEXT NOT NULL DEFAULT '',
          specialty TEXT NOT NULL DEFAULT 'general',
          avatar_preset TEXT,
          avatar_url TEXT,
          birth_date_iso TEXT,
          biological_sex TEXT,
          height_cm REAL,
          start_weight_kg REAL,
          goal_weight_kg REAL,
          plan_tier TEXT NOT NULL DEFAULT 'free',
          max_custom_exercises INTEGER DEFAULT 6,
          max_custom_workouts INTEGER DEFAULT 4,
          entitlement_valid_until_ms INTEGER
        );
        CREATE TABLE local_nutrition_goals (
          id TEXT PRIMARY KEY,
          created_at_ms INTEGER NOT NULL,
          updated_at_ms INTEGER NOT NULL,
          deleted_at_ms INTEGER,
          version INTEGER NOT NULL DEFAULT 1,
          user_id TEXT NOT NULL,
          target_kcal INTEGER NOT NULL,
          maintenance_kcal INTEGER NOT NULL,
          diet_type TEXT NOT NULL DEFAULT 'balanced',
          protein_pct INTEGER NOT NULL,
          carbs_pct INTEGER NOT NULL,
          fats_pct INTEGER NOT NULL,
          locked_macro TEXT,
          exercise_days_per_week INTEGER NOT NULL DEFAULT 4,
          goal_delta_pct REAL NOT NULL DEFAULT 0,
          water_goal_ml INTEGER NOT NULL DEFAULT 2500,
          bmr_kcal INTEGER
        );
        CREATE TABLE local_exercises (
          id TEXT PRIMARY KEY,
          created_at_ms INTEGER NOT NULL,
          updated_at_ms INTEGER NOT NULL,
          deleted_at_ms INTEGER,
          version INTEGER NOT NULL DEFAULT 1,
          owner_user_id TEXT,
          wger_id INTEGER,
          name TEXT NOT NULL,
          name_es TEXT,
          name_en TEXT,
          category TEXT NOT NULL DEFAULT 'other',
          source TEXT NOT NULL,
          equipment TEXT NOT NULL,
          primary_muscle TEXT NOT NULL,
          secondary_muscles_json TEXT NOT NULL DEFAULT '[]',
          front_anatomy_zones_json TEXT NOT NULL DEFAULT '[]',
          back_anatomy_zones_json TEXT NOT NULL DEFAULT '[]',
          tracking_type TEXT NOT NULL DEFAULT 'weight_reps',
          notes TEXT,
          cached_image_path TEXT,
          visual_refs TEXT NOT NULL DEFAULT '[]'
        );
        CREATE TABLE local_weight_entries (
          id TEXT PRIMARY KEY,
          created_at_ms INTEGER NOT NULL,
          updated_at_ms INTEGER NOT NULL,
          deleted_at_ms INTEGER,
          version INTEGER NOT NULL DEFAULT 1,
          user_id TEXT NOT NULL,
          weight_kg REAL NOT NULL,
          logged_date_iso TEXT NOT NULL,
          recorded_at_ms INTEGER NOT NULL,
          context_tag TEXT NOT NULL DEFAULT 'fasted',
          note TEXT,
          external_source TEXT NOT NULL DEFAULT 'manual'
        );
        CREATE TABLE local_foods (
          id TEXT PRIMARY KEY,
          created_at_ms INTEGER NOT NULL,
          updated_at_ms INTEGER NOT NULL,
          deleted_at_ms INTEGER,
          version INTEGER NOT NULL DEFAULT 1,
          owner_user_id TEXT,
          name TEXT NOT NULL,
          brand TEXT,
          barcode TEXT,
          source TEXT NOT NULL,
          base_amount_g REAL NOT NULL DEFAULT 100,
          default_serving_g REAL NOT NULL DEFAULT 100,
          serving_label TEXT NOT NULL DEFAULT 'g',
          kcal REAL NOT NULL,
          protein_g REAL NOT NULL,
          carbs_g REAL NOT NULL,
          fats_g REAL NOT NULL,
          sugars_g REAL,
          fiber_g REAL,
          saturated_fat_g REAL,
          monounsaturated_fat_g REAL,
          polyunsaturated_fat_g REAL,
          trans_fat_g REAL,
          salt_g REAL,
          sodium_mg REAL,
          cholesterol_mg REAL
        );
        CREATE TABLE local_recipes (
          id TEXT PRIMARY KEY,
          created_at_ms INTEGER NOT NULL,
          updated_at_ms INTEGER NOT NULL,
          deleted_at_ms INTEGER,
          version INTEGER NOT NULL DEFAULT 1,
          user_id TEXT NOT NULL,
          name TEXT NOT NULL,
          servings_yield REAL NOT NULL DEFAULT 1
        );
        CREATE TABLE local_recipe_ingredients (
          id TEXT PRIMARY KEY,
          created_at_ms INTEGER NOT NULL,
          updated_at_ms INTEGER NOT NULL,
          deleted_at_ms INTEGER,
          version INTEGER NOT NULL DEFAULT 1,
          recipe_id TEXT NOT NULL,
          food_id TEXT NOT NULL,
          amount_g REAL NOT NULL,
          position INTEGER NOT NULL DEFAULT 0
        );
        CREATE TABLE local_diary_entries (
          id TEXT PRIMARY KEY,
          created_at_ms INTEGER NOT NULL,
          updated_at_ms INTEGER NOT NULL,
          deleted_at_ms INTEGER,
          version INTEGER NOT NULL DEFAULT 1,
          user_id TEXT NOT NULL,
          diary_date_iso TEXT NOT NULL,
          meal_slot_id TEXT NOT NULL,
          food_id TEXT,
          recipe_id TEXT,
          item_name_snapshot TEXT NOT NULL,
          quantity_g REAL NOT NULL,
          servings_count REAL,
          kcal REAL NOT NULL,
          protein_g REAL NOT NULL,
          carbs_g REAL NOT NULL,
          fats_g REAL NOT NULL
        );
        CREATE TABLE local_water_logs (
          id TEXT PRIMARY KEY,
          created_at_ms INTEGER NOT NULL,
          updated_at_ms INTEGER NOT NULL,
          deleted_at_ms INTEGER,
          version INTEGER NOT NULL DEFAULT 1,
          user_id TEXT NOT NULL,
          diary_date_iso TEXT NOT NULL,
          amount_ml INTEGER NOT NULL,
          step_used_ml INTEGER NOT NULL DEFAULT 250
        );
        CREATE TABLE local_workout_sessions (
          id TEXT PRIMARY KEY,
          created_at_ms INTEGER NOT NULL,
          updated_at_ms INTEGER NOT NULL,
          deleted_at_ms INTEGER,
          version INTEGER NOT NULL DEFAULT 1,
          user_id TEXT NOT NULL,
          title TEXT NOT NULL,
          mode TEXT NOT NULL,
          status TEXT NOT NULL,
          plan_id TEXT,
          workout_template_id TEXT,
          started_at_ms INTEGER NOT NULL,
          ended_at_ms INTEGER,
          duration_sec INTEGER,
          total_volume_kg REAL NOT NULL DEFAULT 0,
          estimated_kcal INTEGER,
          pr_count INTEGER NOT NULL DEFAULT 0,
          notes TEXT
        );
        CREATE TABLE local_personal_records (
          id TEXT PRIMARY KEY,
          created_at_ms INTEGER NOT NULL,
          updated_at_ms INTEGER NOT NULL,
          deleted_at_ms INTEGER,
          version INTEGER NOT NULL DEFAULT 1,
          user_id TEXT NOT NULL,
          exercise_id TEXT NOT NULL,
          session_id TEXT NOT NULL,
          record_type TEXT NOT NULL,
          value_kg REAL NOT NULL,
          achieved_at_ms INTEGER NOT NULL
        );
        CREATE TABLE sync_outbox (
          operation_id TEXT PRIMARY KEY,
          entity_type TEXT NOT NULL,
          entity_id TEXT NOT NULL,
          op_type TEXT NOT NULL,
          depends_on_entity_id TEXT,
          payload_json TEXT NOT NULL,
          base_version INTEGER NOT NULL DEFAULT 0,
          client_updated_at_ms INTEGER NOT NULL,
          retry_count INTEGER NOT NULL DEFAULT 0,
          status TEXT NOT NULL DEFAULT 'PENDING',
          last_error TEXT
        );
        CREATE TABLE sync_metadata (
          stream_key TEXT PRIMARY KEY,
          cursor_ts TEXT,
          cursor_id TEXT,
          exercises_catalog_etag TEXT,
          last_pulled_at_ms INTEGER,
          last_pushed_at_ms INTEGER
        );
        INSERT INTO local_foods (
          id, created_at_ms, updated_at_ms, version, owner_user_id, name, source, kcal, protein_g, carbs_g, fats_g
        ) VALUES (
          'food-v2-1', 1764500000000, 1764500000000, 1, NULL, 'Avena integral', 'system', 370, 13.5, 58.7, 7.0
        );
        INSERT INTO sync_metadata (
          stream_key, exercises_catalog_etag
        ) VALUES (
          'exercises_catalog', '"ex-etag-v2"'
        );
        PRAGMA user_version = 2;
      ''');
      rawDb.dispose();

      final migratedDb = AppDatabase(NativeDatabase(dbFile));
      addTearDown(migratedDb.close);

      final foods = await migratedDb.select(migratedDb.localFoods).get();
      expect(foods, hasLength(1));
      expect(foods.single.name, 'Avena integral');

      // Write foods_catalog_etag in migrated v3 table
      await migratedDb.into(migratedDb.syncMetadata).insert(
            SyncMetadataCompanion.insert(
              streamKey: SyncStreamKeys.foodsCatalog,
              foodsCatalogEtag: const Value<String?>('"foods-etag-v3"'),
            ),
          );

      final metaRows = await migratedDb.select(migratedDb.syncMetadata).get();
      expect(metaRows, hasLength(2));
      expect(
        metaRows
            .firstWhere(
              (SyncMetadataData r) =>
                  r.streamKey == SyncStreamKeys.exercisesCatalog,
            )
            .exercisesCatalogEtag,
        '"ex-etag-v2"',
      );
      expect(
        metaRows
            .firstWhere(
              (SyncMetadataData r) =>
                  r.streamKey == SyncStreamKeys.foodsCatalog,
            )
            .foodsCatalogEtag,
        '"foods-etag-v3"',
      );

      final nutritionIdx = await migratedDb
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type = 'index' AND name IN ("
            "'idx_local_foods_public_catalog',"
            "'idx_local_foods_owner_name',"
            "'idx_local_recipes_user_active',"
            "'idx_local_recipe_ingredients_recipe',"
            "'idx_local_diary_user_date_slot',"
            "'idx_local_water_logs_user_date'"
            ');',
          )
          .get();
      expect(nutritionIdx, hasLength(6));
    },
  );

  test(
    'purgeUserSessionData preserves public foods & catalog ETags while wiping private nutrition data',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final nowMs =
          DateTime.utc(2026, 12, 2, 10, 0, 0).millisecondsSinceEpoch;
      const userId = '01937e50-0000-7000-8000-000000000001';

      await db.into(db.localFoods).insert(
            LocalFoodsCompanion.insert(
              id: 'public-food-1',
              name: 'Arroz basmati',
              source: 'system',
              kcal: 350,
              proteinG: 8,
              carbsG: 78,
              fatsG: 0.9,
              createdAtMs: nowMs,
              updatedAtMs: nowMs,
            ),
          );
      await db.into(db.localFoods).insert(
            LocalFoodsCompanion.insert(
              id: 'private-food-1',
              ownerUserId: const Value<String?>(userId),
              name: 'Mi batido secreto',
              source: 'user',
              kcal: 220,
              proteinG: 30,
              carbsG: 12,
              fatsG: 5,
              createdAtMs: nowMs,
              updatedAtMs: nowMs,
            ),
          );
      await db.into(db.localRecipes).insert(
            LocalRecipesCompanion.insert(
              id: 'rec-1',
              userId: userId,
              name: 'Porridge proteico',
              createdAtMs: nowMs,
              updatedAtMs: nowMs,
            ),
          );
      await db.into(db.localRecipeIngredients).insert(
            LocalRecipeIngredientsCompanion.insert(
              id: 'ing-1',
              recipeId: 'rec-1',
              foodId: 'public-food-1',
              amountG: 60,
              createdAtMs: nowMs,
              updatedAtMs: nowMs,
            ),
          );
      await db.into(db.localDiaryEntries).insert(
            LocalDiaryEntriesCompanion.insert(
              id: 'diary-1',
              userId: userId,
              diaryDateIso: '2026-12-02',
              mealSlotId: 'slot-1',
              foodId: const Value<String?>('public-food-1'),
              itemNameSnapshot: 'Arroz basmati',
              quantityG: 100,
              kcal: 350,
              proteinG: 8,
              carbsG: 78,
              fatsG: 0.9,
              createdAtMs: nowMs,
              updatedAtMs: nowMs,
            ),
          );
      await db.into(db.localWaterLogs).insert(
            LocalWaterLogsCompanion.insert(
              id: 'water-1',
              userId: userId,
              diaryDateIso: '2026-12-02',
              amountMl: 250,
              createdAtMs: nowMs,
              updatedAtMs: nowMs,
            ),
          );
      await db.into(db.syncMetadata).insert(
            SyncMetadataCompanion.insert(
              streamKey: SyncStreamKeys.foodsCatalog,
              foodsCatalogEtag: const Value<String?>('"foods-etag-keep"'),
            ),
          );
      await db.into(db.syncMetadata).insert(
            SyncMetadataCompanion.insert(
              streamKey: SyncStreamKeys.exercisesCatalog,
              exercisesCatalogEtag: const Value<String?>('"ex-etag-keep"'),
            ),
          );
      await db.into(db.syncMetadata).insert(
            SyncMetadataCompanion.insert(
              streamKey: SyncStreamKeys.userSync,
              cursorTs: const Value<String?>('2026-12-02T10:00:00.000Z'),
            ),
          );

      await db.purgeUserSessionData();

      final remainingFoods = await db.select(db.localFoods).get();
      expect(remainingFoods.map((LocalFood f) => f.id), <String>[
        'public-food-1',
      ]);
      expect(await db.select(db.localRecipes).get(), isEmpty);
      expect(await db.select(db.localRecipeIngredients).get(), isEmpty);
      expect(await db.select(db.localDiaryEntries).get(), isEmpty);
      expect(await db.select(db.localWaterLogs).get(), isEmpty);

      final remainingMeta = await db.select(db.syncMetadata).get();
      expect(
        remainingMeta.map((SyncMetadataData m) => m.streamKey).toSet(),
        equals(<String>{
          SyncStreamKeys.foodsCatalog,
          SyncStreamKeys.exercisesCatalog,
        }),
      );
    },
  );
}
