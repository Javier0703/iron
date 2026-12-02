import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:iron_mobile/core/auth/auth_models.dart';
import 'package:iron_mobile/core/auth/auth_repository.dart';
import 'package:iron_mobile/core/auth/oauth_providers.dart';
import 'package:iron_mobile/core/auth/session_lifecycle_manager.dart';
import 'package:iron_mobile/core/auth/token_storage.dart';
import 'package:iron_mobile/core/database/app_database.dart';
import 'package:iron_mobile/core/network/dio_client.dart';
import 'package:iron_mobile/core/sync/connectivity_monitor.dart';
import 'package:iron_mobile/core/sync/outbox_manager.dart';
import 'package:iron_mobile/core/sync/sync_engine.dart';
import 'package:iron_mobile/core/time/iron_clock.dart';
import 'package:iron_mobile/features/nutrition/data/food_catalog_sync_service.dart';
import 'package:iron_mobile/features/training/data/exercise_catalog_sync_service.dart';
import 'package:iron_mobile/features/training/domain/entities/exercise_entity.dart';
import 'package:iron_mobile/features/users/data/nutrition_goals_repository.dart';
import 'package:iron_mobile/features/users/data/user_meal_slots_repository.dart';
import 'package:iron_mobile/features/users/data/user_preferences_repository.dart';
import 'package:iron_mobile/features/users/data/user_profile_repository.dart';
import 'package:iron_mobile/features/users/data/weight_entries_repository.dart';
import 'package:iron_mobile/features/users/domain/entities/user_entities.dart';

final Provider<IronClock> ironClockProvider = Provider<IronClock>((Ref ref) {
  return const SystemIronClock();
});

final Provider<TokenStorage> tokenStorageProvider = Provider<TokenStorage>(
  (Ref ref) => SecureTokenStorage(),
);

final Provider<SessionLifecycleManager> sessionLifecycleManagerProvider =
    Provider<SessionLifecycleManager>((Ref ref) {
  final manager = SessionLifecycleManager(
    tokenStorage: ref.watch(tokenStorageProvider),
    db: ref.watch(appDatabaseProvider),
  );
  ref.onDispose(() {
    unawaited(manager.dispose());
  });
  return manager;
});

final StreamProvider<AuthSessionState> authSessionStateProvider =
    StreamProvider<AuthSessionState>((Ref ref) async* {
  final manager = ref.watch(sessionLifecycleManagerProvider);
  yield await manager.restoreSession();
  yield* manager.onStateChanged;
});

final Provider<ConnectivityMonitor> connectivityMonitorProvider =
    Provider<ConnectivityMonitor>((Ref ref) {
  final monitor = NetworkConnectivityMonitor();
  ref.onDispose(monitor.dispose);
  return monitor;
});

final Provider<Dio> authenticatedDioProvider = Provider<Dio>((Ref ref) {
  final db = ref.watch(appDatabaseProvider);
  final tokenStorage = ref.watch(tokenStorageProvider);
  final sessionLifecycle = ref.watch(sessionLifecycleManagerProvider);

  final dio = createIronDioClient(
    tokenStorage: tokenStorage,
    sessionLifecycle: sessionLifecycle,
    onSessionRefreshed: (AuthSessionDto session) async {
      await db
          .into(db.localUsers)
          .insertOnConflictUpdate(session.user.toLocalUserCompanion());
    },
  );
  ref.onDispose(dio.close);
  return dio;
});

final Provider<GoogleOAuthProvider> googleOAuthProvider =
    Provider<GoogleOAuthProvider>(
  (Ref ref) => const UnavailableGoogleOAuthProvider(),
);

final Provider<AppleOAuthProvider> appleOAuthProvider =
    Provider<AppleOAuthProvider>(
  (Ref ref) => const UnavailableAppleOAuthProvider(),
);

final Provider<AuthRepository> authRepositoryProvider = Provider<AuthRepository>(
  (Ref ref) => IronAuthRepository(
    dio: ref.watch(authenticatedDioProvider),
    db: ref.watch(appDatabaseProvider),
    tokenStorage: ref.watch(tokenStorageProvider),
    sessionLifecycle: ref.watch(sessionLifecycleManagerProvider),
    googleOAuthProvider: ref.watch(googleOAuthProvider),
    appleOAuthProvider: ref.watch(appleOAuthProvider),
  ),
);

final Provider<OutboxManager> outboxManagerProvider = Provider<OutboxManager>(
  (Ref ref) => OutboxManager(ref.watch(appDatabaseProvider)),
);

final Provider<SyncEngine> syncEngineProvider = Provider<SyncEngine>((Ref ref) {
  final engine = SyncEngine(
    db: ref.watch(appDatabaseProvider),
    dio: ref.watch(authenticatedDioProvider),
    tokenStorage: ref.watch(tokenStorageProvider),
    connectivity: ref.watch(connectivityMonitorProvider),
    clock: ref.watch(ironClockProvider),
    sessionLifecycle: ref.watch(sessionLifecycleManagerProvider),
    outboxManager: ref.watch(outboxManagerProvider),
  );
  ref.onDispose(() {
    unawaited(engine.dispose());
  });
  return engine;
});

final Provider<ExerciseCatalogSyncService> exerciseCatalogSyncServiceProvider =
    Provider<ExerciseCatalogSyncService>(
  (Ref ref) => ExerciseCatalogSyncService(
    db: ref.watch(appDatabaseProvider),
    dio: ref.watch(authenticatedDioProvider),
    clock: ref.watch(ironClockProvider),
  ),
);

final Provider<FoodCatalogSyncService> foodCatalogSyncServiceProvider =
    Provider<FoodCatalogSyncService>(
  (Ref ref) => FoodCatalogSyncService(
    db: ref.watch(appDatabaseProvider),
    dio: ref.watch(authenticatedDioProvider),
    clock: ref.watch(ironClockProvider),
  ),
);

/// Coordinates background [SyncEngine] and public catalog ETag synchronization
/// automatically whenever the authenticated user session starts or switches.
final Provider<void> sessionSyncCoordinatorProvider = Provider<void>((Ref ref) {
  final lifecycle = ref.watch(sessionLifecycleManagerProvider);
  final syncEngine = ref.watch(syncEngineProvider);
  final exerciseCatalogSync = ref.watch(exerciseCatalogSyncServiceProvider);
  final foodCatalogSync = ref.watch(foodCatalogSyncServiceProvider);

  String? activeBootstrappedUserId;
  var disposed = false;

  Future<void> onSessionState(AuthSessionState state) async {
    if (disposed) {
      return;
    }
    if (state.isAuthenticated && state.userId != null) {
      if (activeBootstrappedUserId == state.userId) {
        return;
      }
      activeBootstrappedUserId = state.userId;
      await syncEngine.start();
      if (disposed || activeBootstrappedUserId != state.userId) {
        return;
      }
      unawaited(
        syncEngine
            .syncNow()
            .then<void>((_) {})
            .catchError((Object _) {}),
      );
      unawaited(
        exerciseCatalogSync
            .syncCatalog()
            .then<void>((_) {})
            .catchError((Object _) {}),
      );
      unawaited(
        foodCatalogSync
            .syncCatalog()
            .then<void>((_) {})
            .catchError((Object _) {}),
      );
    } else if (state.status == AuthSessionStatus.unauthenticated) {
      activeBootstrappedUserId = null;
    }
  }

  final sub = lifecycle.onStateChanged.listen(
    (AuthSessionState s) => unawaited(onSessionState(s)),
  );
  if (lifecycle.currentState.status == AuthSessionStatus.unknown) {
    unawaited(
      lifecycle.restoreSession().catchError(
            (Object _) => const AuthSessionState.unauthenticated(),
          ),
    );
  } else {
    unawaited(onSessionState(lifecycle.currentState));
  }

  ref.onDispose(() {
    disposed = true;
    unawaited(sub.cancel());
  });
});

final StreamProvider<List<ExerciseEntity>> publicExercisesCatalogProvider =
    StreamProvider<List<ExerciseEntity>>((Ref ref) {
  return ref.watch(exerciseCatalogSyncServiceProvider).watchPublicExercises();
});

final Provider<UserProfileRepository> userProfileRepositoryProvider =
    Provider<UserProfileRepository>(
  (Ref ref) => UserProfileRepository(
    db: ref.watch(appDatabaseProvider),
    outbox: ref.watch(outboxManagerProvider),
    dio: ref.watch(authenticatedDioProvider),
    clock: ref.watch(ironClockProvider),
  ),
);

final Provider<UserPreferencesRepository> userPreferencesRepositoryProvider =
    Provider<UserPreferencesRepository>(
  (Ref ref) => UserPreferencesRepository(
    db: ref.watch(appDatabaseProvider),
    outbox: ref.watch(outboxManagerProvider),
    clock: ref.watch(ironClockProvider),
  ),
);

final Provider<UserMealSlotsRepository> userMealSlotsRepositoryProvider =
    Provider<UserMealSlotsRepository>(
  (Ref ref) => UserMealSlotsRepository(
    db: ref.watch(appDatabaseProvider),
    outbox: ref.watch(outboxManagerProvider),
    clock: ref.watch(ironClockProvider),
  ),
);

final Provider<NutritionGoalsRepository> nutritionGoalsRepositoryProvider =
    Provider<NutritionGoalsRepository>(
  (Ref ref) => NutritionGoalsRepository(
    db: ref.watch(appDatabaseProvider),
    outbox: ref.watch(outboxManagerProvider),
    clock: ref.watch(ironClockProvider),
  ),
);

final Provider<WeightEntriesRepository> weightEntriesRepositoryProvider =
    Provider<WeightEntriesRepository>(
  (Ref ref) => WeightEntriesRepository(
    db: ref.watch(appDatabaseProvider),
    outbox: ref.watch(outboxManagerProvider),
    clock: ref.watch(ironClockProvider),
  ),
);

final StreamProviderFamily<UserProfileEntity?, String> userProfileStreamProvider =
    StreamProvider.family<UserProfileEntity?, String>(
  (Ref ref, String userId) =>
      ref.watch(userProfileRepositoryProvider).watchProfile(userId),
);

final StreamProviderFamily<UserPreferencesEntity?, String>
    userPreferencesStreamProvider =
    StreamProvider.family<UserPreferencesEntity?, String>(
  (Ref ref, String userId) =>
      ref.watch(userPreferencesRepositoryProvider).watchPreferences(userId),
);

final StreamProviderFamily<List<UserMealSlotEntity>, String>
    userMealSlotsStreamProvider =
    StreamProvider.family<List<UserMealSlotEntity>, String>(
  (Ref ref, String userId) =>
      ref.watch(userMealSlotsRepositoryProvider).watchMealSlots(userId),
);

final StreamProviderFamily<NutritionGoalsEntity?, String>
    nutritionGoalsStreamProvider =
    StreamProvider.family<NutritionGoalsEntity?, String>(
  (Ref ref, String userId) =>
      ref.watch(nutritionGoalsRepositoryProvider).watchNutritionGoals(userId),
);

final StreamProviderFamily<WeightHistorySummary, String>
    weightHistorySummaryStreamProvider =
    StreamProvider.family<WeightHistorySummary, String>(
  (Ref ref, String userId) => ref
      .watch(weightEntriesRepositoryProvider)
      .watchWeightHistorySummary(userId),
);
