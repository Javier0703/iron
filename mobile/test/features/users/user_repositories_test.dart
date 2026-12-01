import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iron_mobile/core/database/app_database.dart';
import 'package:iron_mobile/core/network/dio_client.dart';
import 'package:iron_mobile/core/sync/outbox_manager.dart';
import 'package:iron_mobile/core/sync/sync_constants.dart';
import 'package:iron_mobile/features/users/data/nutrition_goals_repository.dart';
import 'package:iron_mobile/features/users/data/user_meal_slots_repository.dart';
import 'package:iron_mobile/features/users/data/user_preferences_repository.dart';
import 'package:iron_mobile/features/users/data/user_profile_repository.dart';
import 'package:iron_mobile/features/users/data/weight_entries_repository.dart';
import 'package:iron_mobile/features/users/domain/entities/user_entities.dart';
import 'package:iron_mobile/features/users/domain/usecases/macro_distribution_engine.dart';

import '../../support/test_fakes.dart';

void main() {
  const userId = '01937e50-0000-7000-8000-000000000001';

  test(
    'UserProfileRepository watches Drift reactively, enforces read-only entitlements, and checks/patches @handle',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final clock = FakeIronClock(DateTime.utc(2026, 11, 30, 10, 0, 0, 0));
      final outbox = OutboxManager(db);

      await db.into(db.localUsers).insert(
            LocalUsersCompanion.insert(
              id: userId,
              email: 'elena@iron.app',
              handle: 'elena456',
              displayName: 'Elena Morales',
              heightCm: const Value<double?>(168),
              startWeightKg: const Value<double?>(64.0),
              planTier: const Value<String>('free'),
              maxCustomExercises: const Value<int?>(6),
              maxCustomWorkouts: const Value<int?>(4),
              createdAtMs: clock.nowUtcMs(),
              updatedAtMs: clock.nowUtcMs(),
            ),
          );

      final adapter = FakeHttpAdapter((RequestOptions options, int _) async {
        if (options.path == '/users/handles/availability') {
          final handle = options.queryParameters['handle'] as String;
          return jsonResponseBody(<String, Object?>{
            'handle': handle,
            'normalized_handle': handle.toLowerCase(),
            'available': handle.toLowerCase() != 'taken_handle',
            'reason': handle.toLowerCase() == 'taken_handle'
                ? 'already_taken'
                : null,
          });
        }
        if (options.path == '/users/me/handle') {
          final body = options.data as Map<String, Object?>;
          return jsonResponseBody(
            sampleUserProfileMap(
              handle: (body['handle'] as String).toLowerCase(),
              version: 3,
            ),
          );
        }
        throw StateError('Unexpected path ${options.path}');
      });

      final dio = createIronDioClient(
        baseUrl: 'http://localhost:8080/api/v1',
        httpClientAdapter: adapter,
      );
      addTearDown(dio.close);

      final profileRepo = UserProfileRepository(
        db: db,
        outbox: outbox,
        dio: dio,
        clock: clock,
      );
      final weightRepo = WeightEntriesRepository(
        db: db,
        outbox: outbox,
        clock: clock,
      );

      final initial = await profileRepo.watchProfile(userId).first;
      expect(initial?.entitlements.planTier, PlanTier.free);
      expect(initial?.entitlements.maxCustomExercises, 6);
      expect(initial?.currentWeightKg, 64.0);
      expect(initial?.bmi, 22.7);

      // Logging a new weight reactively updates currentWeightKg and bmi in UserProfile stream
      await weightRepo.logWeight(
        userId,
        UpsertWeightEntryInput(
          weightKg: 62.0,
          loggedDateIso: '2026-11-30',
          recordedAtMs: clock.nowUtcMs(),
          contextTag: WeightContextTag.fasted,
        ),
      );
      final afterWeight = await profileRepo.watchProfile(userId).first;
      expect(afterWeight?.currentWeightKg, 62.0);
      expect(afterWeight?.bmi, 22.0);

      // Updating profile writes Drift + sync_outbox without mutating entitlements
      clock.advance(const Duration(seconds: 5));
      final updated = await profileRepo.updateProfile(
        userId,
        const UpdateUserProfileInput(
          displayName: 'Elena Pro',
          specialty: AthleteSpecialty.strength,
        ),
      );
      expect(updated.displayName, 'Elena Pro');
      expect(updated.specialty, AthleteSpecialty.strength);
      expect(updated.entitlements.planTier, PlanTier.free);

      // Live @handle availability check + PATCH /users/me/handle
      final availTaken =
          await profileRepo.checkHandleAvailability('@taken_handle');
      expect(availTaken.available, isFalse);
      expect(availTaken.reason, 'already_taken');

      final availFree = await profileRepo.checkHandleAvailability('elena_fit');
      expect(availFree.available, isTrue);

      final withNewHandle = await profileRepo.updateHandle('@Elena_Fit');
      expect(withNewHandle.handle, 'elena_fit');
      expect((await profileRepo.watchProfile(userId).first)?.handle, 'elena_fit');
    },
  );

  test(
    'UserPreferencesRepository, UserMealSlotsRepository, NutritionGoalsRepository, and WeightEntriesRepository persist SI values and enqueue outbox atomically',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final clock = FakeIronClock(DateTime.utc(2026, 11, 30, 12, 0, 0, 0));
      final outbox = OutboxManager(db);

      final prefsRepo = UserPreferencesRepository(
        db: db,
        outbox: outbox,
        clock: clock,
      );
      final slotsRepo = UserMealSlotsRepository(
        db: db,
        outbox: outbox,
        clock: clock,
      );
      final goalsRepo = NutritionGoalsRepository(
        db: db,
        outbox: outbox,
        clock: clock,
      );
      final weightRepo = WeightEntriesRepository(
        db: db,
        outbox: outbox,
        clock: clock,
      );

      // 1. Preferences
      final prefs = await prefsRepo.savePreferences(
        userId,
        const SaveUserPreferencesInput(
          weightUnit: WeightUnit.lb,
          heightUnit: HeightUnit.ftIn,
          foodUnit: FoodUnit.oz,
          energyUnit: EnergyUnit.kj,
          waterUnit: WaterUnit.flOz,
          timeFormat: TimeFormat.h12,
          weekStart: WeekStart.sunday,
          decimalSeparator: DecimalSeparator.dot,
          defaultWaterStepMl: 300,
          mealReminderEnabled: true,
          mealReminderTime: '13:30',
          waterReminderEnabled: true,
          healthSyncEnabled: false,
        ),
      );
      expect(prefs.weightUnit, WeightUnit.lb);
      expect((await prefsRepo.watchPreferences(userId).first)?.defaultWaterStepMl, 300);

      // 2. Meal slots (2..8 validation)
      await expectLater(
        slotsRepo.replaceMealSlots(
          userId,
          const <MealSlotDraft>[MealSlotDraft(slotIndex: 0, name: 'Única')],
        ),
        throwsA(isA<DomainValidationFailure>()),
      );
      final savedSlots = await slotsRepo.replaceMealSlots(
        userId,
        const <MealSlotDraft>[
          MealSlotDraft(slotIndex: 0, name: 'Desayuno'),
          MealSlotDraft(slotIndex: 1, name: 'Comida'),
          MealSlotDraft(slotIndex: 2, name: 'Cena'),
        ],
      );
      expect(savedSlots.length, 3);
      expect(
        (await slotsRepo.watchMealSlots(userId).first)
            .map((UserMealSlotEntity s) => s.name)
            .toList(),
        <String>['Desayuno', 'Comida', 'Cena'],
      );

      // 3. NutritionGoals (macro sum == 100% + bmrKcal)
      await expectLater(
        goalsRepo.saveNutritionGoals(
          userId,
          const SaveNutritionGoalsInput(
            targetKcal: 2100,
            maintenanceKcal: 2400,
            macroSplit: MacroSplit(
              proteinPct: 40,
              carbsPct: 40,
              fatsPct: 30,
              dietType: DietType.custom,
            ),
            exerciseDaysPerWeek: 4,
            goalDeltaPct: -12.5,
            waterGoalMl: 2500,
          ),
        ),
        throwsA(isA<DomainValidationFailure>()),
      );

      final savedGoals = await goalsRepo.saveNutritionGoals(
        userId,
        const SaveNutritionGoalsInput(
          targetKcal: 2100,
          maintenanceKcal: 2400,
          macroSplit: MacroSplit(
            proteinPct: 35,
            carbsPct: 40,
            fatsPct: 25,
            dietType: DietType.highProtein,
            lockedMacro: MacroType.protein,
          ),
          exerciseDaysPerWeek: 4,
          goalDeltaPct: -12.5,
          waterGoalMl: 2750,
          bmrKcal: 1550,
        ),
      );
      expect(savedGoals.bmrKcal, 1550);
      expect(
        (await goalsRepo.watchNutritionGoals(userId).first)?.lockedMacro,
        MacroType.protein,
      );

      // 4. Weight entries + summary + soft-delete
      final w1 = await weightRepo.logWeight(
        userId,
        UpsertWeightEntryInput(
          weightKg: 70.0,
          loggedDateIso: '2026-11-29',
          recordedAtMs: clock.nowUtcMs() - 86400000,
          contextTag: WeightContextTag.morning,
        ),
      );
      final w2 = await weightRepo.logWeight(
        userId,
        UpsertWeightEntryInput(
          weightKg: 68.0,
          loggedDateIso: '2026-11-30',
          recordedAtMs: clock.nowUtcMs(),
          contextTag: WeightContextTag.fasted,
          note: 'En ayunas',
        ),
      );
      await weightRepo.updateWeight(
        userId,
        w2.id,
        UpsertWeightEntryInput(
          weightKg: 69.0,
          loggedDateIso: '2026-11-30',
          recordedAtMs: clock.nowUtcMs(),
          contextTag: WeightContextTag.postWorkout,
        ),
      );

      final summary = await weightRepo.watchWeightHistorySummary(userId).first;
      expect(summary.items.length, 2);
      expect(summary.minKg, 69.0);
      expect(summary.maxKg, 70.0);
      expect(summary.avgKg, 69.5);
      expect(summary.latestKg, 69.0);

      await weightRepo.deleteWeight(userId, w1.id);
      final afterDelete =
          await weightRepo.watchWeightHistorySummary(userId).first;
      expect(afterDelete.items.length, 1);

      // Verify outbox contains expected entity types
      final outboxRows = await db.select(db.syncOutbox).get();
      final entityTypes =
          outboxRows.map((SyncOutboxData r) => r.entityType).toSet();
      expect(entityTypes, containsAll(<String>[
        SyncEntityTypes.userPreferences,
        SyncEntityTypes.userMealSlot,
        SyncEntityTypes.nutritionGoal,
        SyncEntityTypes.weightEntry,
      ]));
    },
  );

  test(
    'watchProfile broadcast stream survives cancel -> re-subscribe (A-04) and updateProfile emits explicit nulls on clear flags (A-03)',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final clock = FakeIronClock(DateTime.utc(2026, 11, 30, 12, 0, 0));
      final outbox = OutboxManager(db);
      final dio = createIronDioClient(
        baseUrl: 'http://localhost:8080/api/v1',
        httpClientAdapter: FakeHttpAdapter(
          (_, _) async => emptyResponseBody(statusCode: 204),
        ),
      );
      addTearDown(dio.close);

      await db.into(db.localUsers).insert(
            LocalUsersCompanion.insert(
              id: userId,
              email: 'elena@iron.app',
              handle: 'elena456',
              displayName: 'Elena Morales',
              heightCm: const Value<double?>(168.0),
              goalWeightKg: const Value<double?>(60.0),
              createdAtMs: clock.nowUtcMs(),
              updatedAtMs: clock.nowUtcMs(),
            ),
          );

      final profileRepo = UserProfileRepository(
        db: db,
        outbox: outbox,
        dio: dio,
        clock: clock,
      );

      // A-04: Listen -> cancel -> re-listen on the SAME stream instance
      final sharedStream = profileRepo.watchProfile(userId);
      final firstSnapshot = await sharedStream.first;
      expect(firstSnapshot?.heightCm, 168.0);

      final updates = <UserProfileEntity?>[];
      final sub = sharedStream.listen(updates.add);
      addTearDown(sub.cancel);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(updates, isNotEmpty);

      // A-03: Clear nullable fields -> local columns cleared & outbox carries explicit nulls
      clock.advance(const Duration(seconds: 5));
      await profileRepo.updateProfile(
        userId,
        const UpdateUserProfileInput(
          clearHeightCm: true,
          clearGoalWeightKg: true,
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(updates.last?.heightCm, isNull);
      expect(updates.last?.goalWeightKg, isNull);

      final outboxRows = await db.select(db.syncOutbox).get();
      expect(outboxRows, hasLength(1));
      final payload =
          jsonDecode(outboxRows.first.payloadJson) as Map<String, Object?>;
      expect(payload.containsKey('height_cm'), isTrue);
      expect(payload['height_cm'], isNull);
      expect(payload.containsKey('goal_weight_kg'), isTrue);
      expect(payload['goal_weight_kg'], isNull);
    },
  );
}
