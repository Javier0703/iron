import 'package:iron_mobile/features/users/domain/entities/user_entities.dart';

/// Canonical SI Metric defaults returned when a user has not yet persisted
/// custom `LocalUserPreferences` rows in Drift.
UserPreferencesEntity defaultUserPreferences(String userId) {
  return UserPreferencesEntity(
    id: 'default-prefs-$userId',
    userId: userId,
    weightUnit: WeightUnit.kg,
    heightUnit: HeightUnit.cm,
    foodUnit: FoodUnit.g,
    energyUnit: EnergyUnit.kcal,
    waterUnit: WaterUnit.ml,
    timeFormat: TimeFormat.h24,
    weekStart: WeekStart.monday,
    decimalSeparator: DecimalSeparator.comma,
    defaultWaterStepMl: 250,
    mealReminderEnabled: true,
    mealReminderTime: '14:00',
    waterReminderEnabled: true,
    healthSyncEnabled: true,
    version: 0,
    createdAtMs: 0,
    updatedAtMs: 0,
  );
}
