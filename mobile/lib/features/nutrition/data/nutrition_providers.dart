import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iron_mobile/core/database/app_database.dart';
import 'package:iron_mobile/core/providers/core_providers.dart';
import 'package:iron_mobile/features/nutrition/data/diary_repository.dart';
import 'package:iron_mobile/features/nutrition/data/foods_repository.dart';
import 'package:iron_mobile/features/nutrition/data/recipes_repository.dart';
import 'package:iron_mobile/features/nutrition/data/scanner/mobile_scanner_barcode_port.dart';
import 'package:iron_mobile/features/nutrition/data/water_logs_repository.dart';
import 'package:iron_mobile/features/nutrition/domain/entities/nutrition_entities.dart';
import 'package:iron_mobile/features/nutrition/domain/ports/barcode_scanner_port.dart';
import 'package:iron_mobile/features/nutrition/domain/usecases/daily_nutrition_aggregator.dart';
import 'package:iron_mobile/features/nutrition/domain/usecases/recipe_nutrition_aggregator.dart';
import 'package:iron_mobile/features/users/domain/entities/user_entities.dart';

export 'package:iron_mobile/core/providers/core_providers.dart'
    show foodCatalogSyncServiceProvider;

final Provider<FoodsRepository> foodsRepositoryProvider =
    Provider<FoodsRepository>(
  (Ref ref) => FoodsRepository(
    db: ref.watch(appDatabaseProvider),
    outbox: ref.watch(outboxManagerProvider),
    dio: ref.watch(authenticatedDioProvider),
    connectivity: ref.watch(connectivityMonitorProvider),
    clock: ref.watch(ironClockProvider),
  ),
);

final Provider<RecipesRepository> recipesRepositoryProvider =
    Provider<RecipesRepository>(
  (Ref ref) => RecipesRepository(
    db: ref.watch(appDatabaseProvider),
    outbox: ref.watch(outboxManagerProvider),
    clock: ref.watch(ironClockProvider),
  ),
);

final Provider<DiaryRepository> diaryRepositoryProvider =
    Provider<DiaryRepository>(
  (Ref ref) => DiaryRepository(
    db: ref.watch(appDatabaseProvider),
    outbox: ref.watch(outboxManagerProvider),
    recipesRepository: ref.watch(recipesRepositoryProvider),
    clock: ref.watch(ironClockProvider),
  ),
);

final Provider<WaterLogsRepository> waterLogsRepositoryProvider =
    Provider<WaterLogsRepository>(
  (Ref ref) => WaterLogsRepository(
    db: ref.watch(appDatabaseProvider),
    outbox: ref.watch(outboxManagerProvider),
    clock: ref.watch(ironClockProvider),
  ),
);

final StreamProvider<List<Food>> publicFoodsCatalogProvider =
    StreamProvider<List<Food>>((Ref ref) {
  return ref.watch(foodCatalogSyncServiceProvider).watchPublicFoods();
});

final StreamProviderFamily<List<Food>, String> myFoodsStreamProvider =
    StreamProvider.family<List<Food>, String>(
  (Ref ref, String userId) =>
      ref.watch(foodsRepositoryProvider).watchMyFoods(userId),
);

final StreamProviderFamily<List<Recipe>, String> myRecipesStreamProvider =
    StreamProvider.family<List<Recipe>, String>(
  (Ref ref, String userId) =>
      ref.watch(recipesRepositoryProvider).watchRecipes(userId),
);

/// Reactive Drift-only daily summary combining meal slots, diary entries,
/// recipes (for micronutrient resolution), water logs, and nutrition goals.
final StreamProviderFamily<DailyNutritionSummary,
        ({String userId, String diaryDateIso})>
    dailyNutritionSummaryStreamProvider = StreamProvider.family<
        DailyNutritionSummary, ({String userId, String diaryDateIso})>(
  (Ref ref, ({String userId, String diaryDateIso}) args) {
    final slotsStream = ref
        .watch(userMealSlotsRepositoryProvider)
        .watchMealSlots(args.userId);
    final entriesStream = ref
        .watch(diaryRepositoryProvider)
        .watchEntriesForDate(args.userId, args.diaryDateIso);
    final waterStream = ref
        .watch(waterLogsRepositoryProvider)
        .watchWaterLogsForDate(args.userId, args.diaryDateIso);
    final goalsStream = ref
        .watch(nutritionGoalsRepositoryProvider)
        .watchNutritionGoals(args.userId);
    final recipesStream =
        ref.watch(recipesRepositoryProvider).watchRecipes(args.userId);

    return _combineDailySummaryStreams(
      diaryDateIso: args.diaryDateIso,
      slotsStream: slotsStream,
      entriesStream: entriesStream,
      waterStream: waterStream,
      goalsStream: goalsStream,
      recipesStream: recipesStream,
    );
  },
);

/// Overridable factory for [BarcodeScannerPort] so widget and unit tests can
/// supply an in-memory fake without touching native camera channels.
final Provider<BarcodeScannerPort Function()> barcodeScannerPortFactoryProvider =
    Provider<BarcodeScannerPort Function()>(
  (Ref ref) {
    final clock = ref.watch(ironClockProvider);
    return () => MobileScannerBarcodePort(clock: clock);
  },
);

/// Auto-disposed scanner controller wired to [SessionLifecycleManager] so camera
/// resources are always released on screen exit or user logout.
final AutoDisposeProvider<BarcodeScannerController>
    barcodeScannerControllerProvider =
    Provider.autoDispose<BarcodeScannerController>((Ref ref) {
  final port = ref.watch(barcodeScannerPortFactoryProvider)();
  final controller = BarcodeScannerController(
    port: port,
    clock: ref.watch(ironClockProvider),
    sessionLifecycle: ref.watch(sessionLifecycleManagerProvider),
  );
  ref.onDispose(() {
    unawaited(controller.dispose());
  });
  return controller;
});

Stream<DailyNutritionSummary> _combineDailySummaryStreams({
  required String diaryDateIso,
  required Stream<List<UserMealSlotEntity>> slotsStream,
  required Stream<List<DiaryEntry>> entriesStream,
  required Stream<List<WaterLog>> waterStream,
  required Stream<NutritionGoalsEntity?> goalsStream,
  required Stream<List<Recipe>> recipesStream,
}) {
  late StreamController<DailyNutritionSummary> controller;
  final subs = <StreamSubscription<Object?>>[];

  var slots = const <UserMealSlotEntity>[];
  var entries = const <DiaryEntry>[];
  var waterLogs = const <WaterLog>[];
  NutritionGoalsEntity? goals;
  var recipes = const <Recipe>[];

  var hasSlots = false;
  var hasEntries = false;
  var hasWater = false;
  var hasGoals = false;
  var hasRecipes = false;
  var doneCount = 0;

  void handleDone() {
    doneCount++;
    if (doneCount >= 5 && !controller.isClosed) {
      unawaited(controller.close());
    }
  }

  void emit() {
    if (controller.isClosed ||
        !(hasSlots && hasEntries && hasWater && hasGoals && hasRecipes)) {
      return;
    }
    final recipesById = <String, RecipeNutritionBreakdown>{
      for (final recipe in recipes)
        recipe.id: RecipeNutritionAggregator.aggregate(recipe),
    };
    controller.add(
      DailyNutritionAggregator.aggregate(
        diaryDateIso: diaryDateIso,
        mealSlots: slots,
        entries: entries,
        waterLogs: waterLogs,
        goals: goals,
        recipesById: recipesById,
      ),
    );
  }

  controller = StreamController<DailyNutritionSummary>.broadcast(
    onListen: () {
      doneCount = 0;
      subs
        ..add(
          slotsStream.listen(
            (List<UserMealSlotEntity> v) {
              slots = v;
              hasSlots = true;
              emit();
            },
            onError: controller.addError,
            onDone: handleDone,
          ),
        )
        ..add(
          entriesStream.listen(
            (List<DiaryEntry> v) {
              entries = v;
              hasEntries = true;
              emit();
            },
            onError: controller.addError,
            onDone: handleDone,
          ),
        )
        ..add(
          waterStream.listen(
            (List<WaterLog> v) {
              waterLogs = v;
              hasWater = true;
              emit();
            },
            onError: controller.addError,
            onDone: handleDone,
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
            onDone: handleDone,
          ),
        )
        ..add(
          recipesStream.listen(
            (List<Recipe> v) {
              recipes = v;
              hasRecipes = true;
              emit();
            },
            onError: controller.addError,
            onDone: handleDone,
          ),
        );
    },
    onCancel: () {
      for (final sub in subs) {
        unawaited(sub.cancel());
      }
      subs.clear();
    },
  );

  return controller.stream;
}
