import 'package:drift/drift.dart';

/// Shared mixin for synchronizable offline-first entities.
/// All timestamps are stored as UTC epoch milliseconds (`INTEGER`) matching PostgreSQL `TIMESTAMPTZ(3)`.
mixin SyncEntityColumns on Table {
  TextColumn get id => text()();
  IntColumn get createdAtMs => integer()();
  IntColumn get updatedAtMs => integer()();
  IntColumn get deletedAtMs => integer().nullable()();
  IntColumn get version => integer().withDefault(const Constant<int>(1))();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

class LocalUsers extends Table with SyncEntityColumns {
  TextColumn get email => text()();
  TextColumn get handle => text()();
  TextColumn get displayName => text()();
  TextColumn get bio => text().withDefault(const Constant<String>(''))();
  TextColumn get specialty => text().withDefault(const Constant<String>('general'))();
  TextColumn get avatarPreset => text().nullable()();
  TextColumn get avatarUrl => text().nullable()();
  TextColumn get birthDateIso => text().nullable()();
  TextColumn get biologicalSex => text().nullable()();

  // Strictly SI units (cm, kg)
  RealColumn get heightCm => real().nullable()();
  RealColumn get startWeightKg => real().nullable()();
  RealColumn get goalWeightKg => real().nullable()();

  // Cached server entitlements (`free` vs `vip`)
  TextColumn get planTier => text().withDefault(const Constant<String>('free'))();
  IntColumn get maxCustomExercises => integer().nullable().withDefault(const Constant<int>(6))();
  IntColumn get maxCustomWorkouts => integer().nullable().withDefault(const Constant<int>(4))();
  IntColumn get entitlementValidUntilMs => integer().nullable()();
}

class LocalUserPreferences extends Table with SyncEntityColumns {
  TextColumn get userId => text()();
  TextColumn get weightUnit => text().withDefault(const Constant<String>('kg'))();
  TextColumn get heightUnit => text().withDefault(const Constant<String>('cm'))();
  TextColumn get foodUnit => text().withDefault(const Constant<String>('g'))();
  TextColumn get energyUnit => text().withDefault(const Constant<String>('kcal'))();
  TextColumn get waterUnit => text().withDefault(const Constant<String>('ml'))();
  TextColumn get timeFormat => text().withDefault(const Constant<String>('24h'))();
  TextColumn get weekStart => text().withDefault(const Constant<String>('monday'))();
  TextColumn get decimalSeparator => text().withDefault(const Constant<String>('comma'))();
  IntColumn get defaultWaterStepMl => integer().withDefault(const Constant<int>(250))();
  BoolColumn get mealReminderEnabled => boolean().withDefault(const Constant<bool>(false))();
  TextColumn get mealReminderTime => text().withDefault(const Constant<String>('14:00'))();
  BoolColumn get waterReminderEnabled => boolean().withDefault(const Constant<bool>(false))();
  BoolColumn get healthSyncEnabled => boolean().withDefault(const Constant<bool>(false))();
}

class LocalUserMealSlots extends Table with SyncEntityColumns {
  TextColumn get userId => text()();
  IntColumn get slotIndex => integer()();
  TextColumn get name => text()();
}

class LocalNutritionGoals extends Table with SyncEntityColumns {
  TextColumn get userId => text()();
  IntColumn get targetKcal => integer()();
  IntColumn get maintenanceKcal => integer()();
  TextColumn get dietType => text().withDefault(const Constant<String>('balanced'))();
  IntColumn get proteinPct => integer()();
  IntColumn get carbsPct => integer()();
  IntColumn get fatsPct => integer()();
  TextColumn get lockedMacro => text().nullable()();
  IntColumn get exerciseDaysPerWeek => integer().withDefault(const Constant<int>(4))();
  RealColumn get goalDeltaPct => real().withDefault(const Constant<double>(0))();
  IntColumn get waterGoalMl => integer().withDefault(const Constant<int>(2500))();
  IntColumn get bmrKcal => integer().nullable()();
}

class LocalWeightEntries extends Table with SyncEntityColumns {
  TextColumn get userId => text()();
  RealColumn get weightKg => real()();
  TextColumn get loggedDateIso => text()();
  IntColumn get recordedAtMs => integer()();
  TextColumn get contextTag => text().withDefault(const Constant<String>('fasted'))();
  TextColumn get note => text().nullable()();
  TextColumn get externalSource => text().withDefault(const Constant<String>('manual'))();
}

class LocalFoods extends Table with SyncEntityColumns {
  TextColumn get ownerUserId => text().nullable()();
  TextColumn get name => text()();
  TextColumn get brand => text().nullable()();
  TextColumn get barcode => text().nullable()();
  TextColumn get source => text()();
  RealColumn get baseAmountG => real().withDefault(const Constant<double>(100))();
  RealColumn get defaultServingG => real().withDefault(const Constant<double>(100))();
  TextColumn get servingLabel => text().withDefault(const Constant<String>('g'))();
  RealColumn get kcal => real()();
  RealColumn get proteinG => real()();
  RealColumn get carbsG => real()();
  RealColumn get fatsG => real()();

  // 9 optional micronutrients (SI: g / mg)
  RealColumn get sugarsG => real().nullable()();
  RealColumn get fiberG => real().nullable()();
  RealColumn get saturatedFatG => real().nullable()();
  RealColumn get monounsaturatedFatG => real().nullable()();
  RealColumn get polyunsaturatedFatG => real().nullable()();
  RealColumn get transFatG => real().nullable()();
  RealColumn get saltG => real().nullable()();
  RealColumn get sodiumMg => real().nullable()();
  RealColumn get cholesterolMg => real().nullable()();
}

class LocalRecipes extends Table with SyncEntityColumns {
  TextColumn get userId => text()();
  TextColumn get name => text()();
  RealColumn get servingsYield => real().withDefault(const Constant<double>(1))();
}

class LocalRecipeIngredients extends Table with SyncEntityColumns {
  TextColumn get recipeId => text()();
  TextColumn get foodId => text()();
  RealColumn get amountG => real()();
  IntColumn get position => integer().withDefault(const Constant<int>(0))();
}

class LocalDiaryEntries extends Table with SyncEntityColumns {
  TextColumn get userId => text()();
  TextColumn get diaryDateIso => text()();
  TextColumn get mealSlotId => text()();
  TextColumn get foodId => text().nullable()();
  TextColumn get recipeId => text().nullable()();
  TextColumn get itemNameSnapshot => text()();
  RealColumn get quantityG => real()();
  RealColumn get servingsCount => real().nullable()();
  RealColumn get kcal => real()();
  RealColumn get proteinG => real()();
  RealColumn get carbsG => real()();
  RealColumn get fatsG => real()();
}

class LocalWaterLogs extends Table with SyncEntityColumns {
  TextColumn get userId => text()();
  TextColumn get diaryDateIso => text()();
  IntColumn get amountMl => integer()();
  IntColumn get stepUsedMl => integer().withDefault(const Constant<int>(250))();
}

class LocalExercises extends Table with SyncEntityColumns {
  TextColumn get ownerUserId => text().nullable()();
  IntColumn get wgerId => integer().nullable()();
  TextColumn get name => text()();
  TextColumn get nameEs => text().nullable()();
  TextColumn get nameEn => text().nullable()();
  TextColumn get category => text().withDefault(const Constant<String>('other'))();
  TextColumn get source => text()();
  TextColumn get equipment => text()();
  TextColumn get primaryMuscle => text()();
  TextColumn get secondaryMusclesJson => text().withDefault(const Constant<String>('[]'))();
  TextColumn get frontAnatomyZonesJson => text().withDefault(const Constant<String>('[]'))();
  TextColumn get backAnatomyZonesJson => text().withDefault(const Constant<String>('[]'))();
  TextColumn get trackingType => text().withDefault(const Constant<String>('weight_reps'))();
  TextColumn get notes => text().nullable()();
  TextColumn get cachedImagePath => text().nullable()();
  TextColumn get visualRefs => text().withDefault(const Constant<String>('[]'))();
}

class LocalTrainingPlans extends Table with SyncEntityColumns {
  TextColumn get ownerUserId => text().nullable()();
  TextColumn get name => text()();
  TextColumn get source => text()();
  TextColumn get goal => text()();
  TextColumn get level => text()();
  BoolColumn get isActive => boolean().withDefault(const Constant<bool>(false))();
}

class LocalTrainingPlanDays extends Table with SyncEntityColumns {
  TextColumn get planId => text()();
  IntColumn get dayOfWeek => integer()();
  BoolColumn get isRestDay => boolean().withDefault(const Constant<bool>(false))();
  TextColumn get focusTitle => text().nullable()();
  IntColumn get estimatedDurationMin => integer().nullable()();
  TextColumn get workoutTemplateId => text().nullable()();
}

class LocalWorkoutTemplates extends Table with SyncEntityColumns {
  TextColumn get userId => text()();
  TextColumn get name => text()();
  TextColumn get focus => text().withDefault(const Constant<String>('general'))();
  IntColumn get estimatedDurationMin => integer().withDefault(const Constant<int>(55))();
  TextColumn get clonedFromPostId => text().nullable()();
}

class LocalWorkoutTemplateExercises extends Table with SyncEntityColumns {
  TextColumn get workoutTemplateId => text()();
  TextColumn get exerciseId => text()();
  IntColumn get position => integer().withDefault(const Constant<int>(0))();
  IntColumn get targetSets => integer().withDefault(const Constant<int>(3))();
  IntColumn get targetRepsMin => integer().nullable()();
  IntColumn get targetRepsMax => integer().nullable()();
  IntColumn get restSeconds => integer().withDefault(const Constant<int>(90))();
}

class LocalWorkoutSessions extends Table with SyncEntityColumns {
  TextColumn get userId => text()();
  TextColumn get title => text()();
  TextColumn get mode => text()();
  TextColumn get status => text()();
  TextColumn get planId => text().nullable()();
  TextColumn get workoutTemplateId => text().nullable()();
  IntColumn get startedAtMs => integer()();
  IntColumn get endedAtMs => integer().nullable()();
  IntColumn get durationSec => integer().nullable()();
  RealColumn get totalVolumeKg => real().withDefault(const Constant<double>(0))();
  IntColumn get estimatedKcal => integer().nullable()();
  IntColumn get prCount => integer().withDefault(const Constant<int>(0))();
  TextColumn get notes => text().nullable()();
}

class LocalWorkoutSets extends Table with SyncEntityColumns {
  TextColumn get userId => text()();
  TextColumn get sessionId => text()();
  TextColumn get exerciseId => text()();
  IntColumn get exerciseOrder => integer().withDefault(const Constant<int>(0))();
  IntColumn get setNumber => integer().withDefault(const Constant<int>(1))();
  RealColumn get weightKg => real().nullable()();
  IntColumn get reps => integer().nullable()();
  IntColumn get durationSec => integer().nullable()();
  IntColumn get restPlannedSec => integer().nullable()();
  RealColumn get rpe => real().nullable()();
  BoolColumn get isWarmup => boolean().withDefault(const Constant<bool>(false))();
  BoolColumn get isCompleted => boolean().withDefault(const Constant<bool>(false))();
  BoolColumn get isPr => boolean().withDefault(const Constant<bool>(false))();
}

class LocalPersonalRecords extends Table with SyncEntityColumns {
  TextColumn get userId => text()();
  TextColumn get exerciseId => text()();
  TextColumn get sessionId => text()();
  TextColumn get recordType => text()();
  RealColumn get valueKg => real()();
  IntColumn get achievedAtMs => integer()();
}

class LocalDailyActivityMetrics extends Table with SyncEntityColumns {
  TextColumn get userId => text()();
  TextColumn get activityDateIso => text()();
  IntColumn get stepsCount => integer().withDefault(const Constant<int>(0))();
  IntColumn get distanceM => integer().withDefault(const Constant<int>(0))();
  IntColumn get stepsKcal => integer().withDefault(const Constant<int>(0))();
  IntColumn get activeMinutes => integer().withDefault(const Constant<int>(0))();
  TextColumn get externalSource => text().withDefault(const Constant<String>('manual'))();
}

/// Transactional outbox queuing offline client mutations for `/api/v1/sync/push`.
class SyncOutbox extends Table {
  TextColumn get operationId => text()();
  TextColumn get entityType => text()();
  TextColumn get entityId => text()();
  TextColumn get opType => text()();
  TextColumn get dependsOnEntityId => text().nullable()();
  TextColumn get payloadJson => text()();
  IntColumn get baseVersion => integer().withDefault(const Constant<int>(0))();
  IntColumn get clientUpdatedAtMs => integer()();
  IntColumn get retryCount => integer().withDefault(const Constant<int>(0))();
  TextColumn get status => text().withDefault(const Constant<String>('PENDING'))();
  TextColumn get lastError => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{operationId};
}

/// Persists `/api/v1/sync/pull` TIMESTAMPTZ(3) cursors, watermarks, and public catalog ETags.
class SyncMetadata extends Table {
  TextColumn get streamKey => text()();
  TextColumn get cursorTs => text().nullable()();
  TextColumn get cursorId => text().nullable()();
  TextColumn get exercisesCatalogEtag => text().nullable()();
  TextColumn get foodsCatalogEtag => text().nullable()();
  IntColumn get lastPulledAtMs => integer().nullable()();
  IntColumn get lastPushedAtMs => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{streamKey};
}
