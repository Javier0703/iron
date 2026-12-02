/// Canonical synchronization constants aligned with `/contracts/openapi.yaml`.
abstract final class SyncEntityTypes {
  static const String userProfile = 'user_profile';
  static const String userPreferences = 'user_preferences';
  static const String userMealSlot = 'user_meal_slot';
  static const String nutritionGoal = 'nutrition_goal';
  static const String weightEntry = 'weight_entry';
  static const String foodItem = 'food_item';
  static const String recipe = 'recipe';
  static const String diaryEntry = 'diary_entry';
  static const String waterLog = 'water_log';
  static const String exercise = 'exercise';
  static const String trainingPlan = 'training_plan';
  static const String workoutTemplate = 'workout_template';
  static const String workoutSession = 'workout_session';
  static const String workoutSet = 'workout_set';
  static const String personalRecord = 'personal_record';
  static const String dailyActivityMetric = 'daily_activity_metric';

  static const Set<String> all = <String>{
    userProfile,
    userPreferences,
    userMealSlot,
    nutritionGoal,
    weightEntry,
    foodItem,
    recipe,
    diaryEntry,
    waterLog,
    exercise,
    trainingPlan,
    workoutTemplate,
    workoutSession,
    workoutSet,
    personalRecord,
    dailyActivityMetric,
  };

  /// Topological foreign-key rank for UPSERT ordering (parents before children).
  static int upsertRank(String entityType) {
    return switch (entityType) {
      userProfile => 0,
      userPreferences ||
      userMealSlot ||
      nutritionGoal ||
      weightEntry ||
      dailyActivityMetric =>
        1,
      foodItem || exercise => 2,
      recipe || workoutTemplate => 3,
      diaryEntry || waterLog || trainingPlan => 4,
      workoutSession => 5,
      workoutSet || personalRecord => 6,
      _ => 99,
    };
  }
}

abstract final class SyncOpTypes {
  static const String upsert = 'UPSERT';
  static const String delete = 'DELETE';
}

abstract final class SyncOutboxStatus {
  static const String pending = 'PENDING';
  static const String inFlight = 'IN_FLIGHT';
  static const String failedPermanent = 'FAILED_PERMANENT';
}

abstract final class SyncPushResultStatus {
  static const String applied = 'applied';
  static const String duplicateIgnored = 'duplicate_ignored';
  static const String staleConflict = 'stale_conflict';
  static const String rejected = 'rejected';
}

abstract final class SyncStreamKeys {
  static const String userSync = 'user_sync';
  static const String exercisesCatalog = 'exercises_catalog';
  static const String foodsCatalog = 'foods_catalog';
}
