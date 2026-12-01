import 'dart:async';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:iron_mobile/core/database/app_database.dart';
import 'package:iron_mobile/core/providers/core_providers.dart';
import 'package:iron_mobile/features/users/domain/entities/user_entities.dart';
import 'package:iron_mobile/features/users/domain/usecases/user_preferences_defaults.dart';

/// Aggregated offline-first Hub snapshot derived strictly from Drift tables.
final class HubOverviewData {
  const HubOverviewData({
    required this.profile,
    required this.preferences,
    required this.consumedKcal,
    required this.targetKcal,
    required this.consumedProteinG,
    required this.consumedCarbsG,
    required this.consumedFatsG,
    required this.waterMl,
    required this.waterGoalMl,
    required this.weeklyWorkoutCount,
    required this.weeklyWorkoutTarget,
    required this.completedWorkoutToday,
    this.latestWorkoutTitle,
    this.latestWorkoutDurationMin,
    this.weightDeltaKg,
    required this.pendingOutboxCount,
  });

  final UserProfileEntity profile;
  final UserPreferencesEntity preferences;
  final int consumedKcal;
  final int targetKcal;
  final double consumedProteinG;
  final double consumedCarbsG;
  final double consumedFatsG;
  final int waterMl;
  final int waterGoalMl;
  final int weeklyWorkoutCount;
  final int weeklyWorkoutTarget;
  final bool completedWorkoutToday;
  final String? latestWorkoutTitle;
  final int? latestWorkoutDurationMin;
  final double? weightDeltaKg;
  final int pendingOutboxCount;
}

/// Reactive Drift-only stream powering `IronHubScreen` without any remote HTTP calls.
final StreamProvider<HubOverviewData?> hubOverviewStreamProvider =
    StreamProvider<HubOverviewData?>((Ref ref) {
  final db = ref.watch(appDatabaseProvider);
  final clock = ref.watch(ironClockProvider);
  final userAsync = ref.watch(primaryUserStreamProvider);
  final userRow = userAsync.valueOrNull;
  if (userRow == null) {
    return Stream<HubOverviewData?>.value(null);
  }

  final userId = userRow.id;
  final nowUtc = clock.nowUtc();
  final todayIso = _formatIsoDateUtc(nowUtc);
  final weekStartDate = nowUtc.subtract(Duration(days: nowUtc.weekday - 1));
  final weekStartMs = DateTime.utc(
    weekStartDate.year,
    weekStartDate.month,
    weekStartDate.day,
  ).millisecondsSinceEpoch;

  final profileStream = ref.watch(userProfileRepositoryProvider).watchProfile(userId);
  final prefsStream =
      ref.watch(userPreferencesRepositoryProvider).watchPreferences(userId);
  final goalsStream =
      ref.watch(nutritionGoalsRepositoryProvider).watchNutritionGoals(userId);
  final weightsStream =
      ref.watch(weightEntriesRepositoryProvider).watchWeightEntries(userId);

  final diaryStream = (db.select(db.localDiaryEntries)
        ..where(
          ($LocalDiaryEntriesTable t) =>
              t.userId.equals(userId) &
              t.diaryDateIso.equals(todayIso) &
              t.deletedAtMs.isNull(),
        ))
      .watch();

  final waterStream = (db.select(db.localWaterLogs)
        ..where(
          ($LocalWaterLogsTable t) =>
              t.userId.equals(userId) &
              t.diaryDateIso.equals(todayIso) &
              t.deletedAtMs.isNull(),
        ))
      .watch();

  final sessionsStream = (db.select(db.localWorkoutSessions)
        ..where(
          ($LocalWorkoutSessionsTable t) =>
              t.userId.equals(userId) &
              t.startedAtMs.isBiggerOrEqualValue(weekStartMs) &
              t.deletedAtMs.isNull(),
        )
        ..orderBy(<OrderingTerm Function($LocalWorkoutSessionsTable)>[
          ($LocalWorkoutSessionsTable t) => OrderingTerm.desc(t.startedAtMs),
        ]))
      .watch();

  final outboxStream = db.watchPendingOutboxCount();

  return _combineHubStreams(
    profileStream: profileStream,
    prefsStream: prefsStream,
    goalsStream: goalsStream,
    weightsStream: weightsStream,
    diaryStream: diaryStream,
    waterStream: waterStream,
    sessionsStream: sessionsStream,
    outboxStream: outboxStream,
    userId: userId,
    todayIso: todayIso,
  );
});

Stream<HubOverviewData?> _combineHubStreams({
  required Stream<UserProfileEntity?> profileStream,
  required Stream<UserPreferencesEntity?> prefsStream,
  required Stream<NutritionGoalsEntity?> goalsStream,
  required Stream<List<WeightEntryEntity>> weightsStream,
  required Stream<List<LocalDiaryEntry>> diaryStream,
  required Stream<List<LocalWaterLog>> waterStream,
  required Stream<List<LocalWorkoutSession>> sessionsStream,
  required Stream<int> outboxStream,
  required String userId,
  required String todayIso,
}) {
  late StreamController<HubOverviewData?> controller;
  final subs = <StreamSubscription<Object?>>[];

  UserProfileEntity? profile;
  UserPreferencesEntity? prefs;
  NutritionGoalsEntity? goals;
  var weights = const <WeightEntryEntity>[];
  var diary = const <LocalDiaryEntry>[];
  var water = const <LocalWaterLog>[];
  var sessions = const <LocalWorkoutSession>[];
  var pendingOutbox = 0;

  var hasProfile = false;
  var hasPrefs = false;
  var hasGoals = false;
  var hasWeights = false;
  var hasDiary = false;
  var hasWater = false;
  var hasSessions = false;
  var hasOutbox = false;
  var doneCount = 0;

  void handleUpstreamDone() {
    doneCount++;
    if (doneCount >= 8 && !controller.isClosed) {
      unawaited(controller.close());
    }
  }

  void emit() {
    if (controller.isClosed ||
        !(hasProfile &&
            hasPrefs &&
            hasGoals &&
            hasWeights &&
            hasDiary &&
            hasWater &&
            hasSessions &&
            hasOutbox)) {
      return;
    }

    final activeProfile = profile;
    if (activeProfile == null) {
      controller.add(null);
      return;
    }

    var consumedKcal = 0.0;
    var proteinG = 0.0;
    var carbsG = 0.0;
    var fatsG = 0.0;
    for (final entry in diary) {
      consumedKcal += entry.kcal;
      proteinG += entry.proteinG;
      carbsG += entry.carbsG;
      fatsG += entry.fatsG;
    }

    var totalWaterMl = 0;
    for (final log in water) {
      totalWaterMl += log.amountMl;
    }

    double? weightDelta;
    if (weights.length >= 2) {
      weightDelta = weights.first.weightKg - weights[1].weightKg;
    } else if (weights.length == 1 && activeProfile.startWeightKg != null) {
      weightDelta = weights.first.weightKg - activeProfile.startWeightKg!;
    }

    final completedSessions = sessions
        .where((LocalWorkoutSession s) => s.status == 'completed')
        .toList(growable: false);
    final latestSession = sessions.isNotEmpty ? sessions.first : null;
    final completedToday = completedSessions.any((LocalWorkoutSession s) {
      final dt = DateTime.fromMillisecondsSinceEpoch(s.startedAtMs, isUtc: true);
      return _formatIsoDateUtc(dt) == todayIso;
    });

    final int? durationMin;
    if (latestSession == null) {
      durationMin = null;
    } else if (latestSession.durationSec != null) {
      durationMin = (latestSession.durationSec! / 60).round().clamp(1, 300);
    } else if (latestSession.endedAtMs != null) {
      durationMin = ((latestSession.endedAtMs! - latestSession.startedAtMs) / 60000)
          .round()
          .clamp(1, 300);
    } else {
      durationMin = null;
    }

    controller.add(
      HubOverviewData(
        profile: activeProfile,
        preferences: prefs ?? defaultUserPreferences(userId),
        consumedKcal: consumedKcal.round(),
        targetKcal: goals?.targetKcal ?? 2200,
        consumedProteinG: proteinG,
        consumedCarbsG: carbsG,
        consumedFatsG: fatsG,
        waterMl: totalWaterMl,
        waterGoalMl: goals?.waterGoalMl ?? 2500,
        weeklyWorkoutCount: completedSessions.length,
        weeklyWorkoutTarget: goals?.exerciseDaysPerWeek ?? 5,
        completedWorkoutToday: completedToday,
        latestWorkoutTitle: latestSession?.title,
        latestWorkoutDurationMin: durationMin,
        weightDeltaKg: weightDelta,
        pendingOutboxCount: pendingOutbox,
      ),
    );
  }

  controller = StreamController<HubOverviewData?>.broadcast(
    onListen: () {
      doneCount = 0;
      subs
        ..add(
          profileStream.listen(
            (UserProfileEntity? v) {
              profile = v;
              hasProfile = true;
              emit();
            },
            onError: controller.addError,
            onDone: handleUpstreamDone,
          ),
        )
        ..add(
          prefsStream.listen(
            (UserPreferencesEntity? v) {
              prefs = v;
              hasPrefs = true;
              emit();
            },
            onError: controller.addError,
            onDone: handleUpstreamDone,
          ),
        )
        ..add(
          goalsStream.listen(
            (NutritionGoalsEntity? v) {
              goals = v;
              hasGoals = true;
              emit();
            },
            onError: controller.addError,
            onDone: handleUpstreamDone,
          ),
        )
        ..add(
          weightsStream.listen(
            (List<WeightEntryEntity> v) {
              weights = v;
              hasWeights = true;
              emit();
            },
            onError: controller.addError,
            onDone: handleUpstreamDone,
          ),
        )
        ..add(
          diaryStream.listen(
            (List<LocalDiaryEntry> v) {
              diary = v;
              hasDiary = true;
              emit();
            },
            onError: controller.addError,
            onDone: handleUpstreamDone,
          ),
        )
        ..add(
          waterStream.listen(
            (List<LocalWaterLog> v) {
              water = v;
              hasWater = true;
              emit();
            },
            onError: controller.addError,
            onDone: handleUpstreamDone,
          ),
        )
        ..add(
          sessionsStream.listen(
            (List<LocalWorkoutSession> v) {
              sessions = v;
              hasSessions = true;
              emit();
            },
            onError: controller.addError,
            onDone: handleUpstreamDone,
          ),
        )
        ..add(
          outboxStream.listen(
            (int v) {
              pendingOutbox = v;
              hasOutbox = true;
              emit();
            },
            onError: controller.addError,
            onDone: handleUpstreamDone,
          ),
        );
    },
    onCancel: () {
      for (final sub in subs) {
        unawaited(sub.cancel());
      }
      subs.clear();
      hasProfile = false;
      hasPrefs = false;
      hasGoals = false;
      hasWeights = false;
      hasDiary = false;
      hasWater = false;
      hasSessions = false;
      hasOutbox = false;
      profile = null;
      prefs = null;
      goals = null;
      weights = const <WeightEntryEntity>[];
      diary = const <LocalDiaryEntry>[];
      water = const <LocalWaterLog>[];
      sessions = const <LocalWorkoutSession>[];
      pendingOutbox = 0;
    },
  );

  return controller.stream;
}

String _formatIsoDateUtc(DateTime utc) {
  final y = utc.year.toString().padLeft(4, '0');
  final m = utc.month.toString().padLeft(2, '0');
  final d = utc.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}
