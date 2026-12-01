/// Domain validation failure raised when business invariants are violated.
final class DomainValidationFailure implements Exception {
  const DomainValidationFailure({
    required this.field,
    required this.message,
  });

  final String field;
  final String message;

  @override
  String toString() => 'DomainValidationFailure($field): $message';
}

enum PlanTier {
  free('free'),
  vip('vip');

  const PlanTier(this.wireValue);
  final String wireValue;

  static PlanTier fromWire(String raw) {
    return values.firstWhere(
      (PlanTier v) => v.wireValue == raw,
      orElse: () => PlanTier.free,
    );
  }
}

enum BiologicalSex {
  male('male'),
  female('female');

  const BiologicalSex(this.wireValue);
  final String wireValue;

  static BiologicalSex? tryFromWire(String? raw) {
    if (raw == null) {
      return null;
    }
    for (final v in values) {
      if (v.wireValue == raw) {
        return v;
      }
    }
    return null;
  }
}

enum AthleteSpecialty {
  hypertrophy('hypertrophy'),
  strength('strength'),
  hybrid('hybrid'),
  general('general');

  const AthleteSpecialty(this.wireValue);
  final String wireValue;

  static AthleteSpecialty fromWire(String raw) {
    return values.firstWhere(
      (AthleteSpecialty v) => v.wireValue == raw,
      orElse: () => AthleteSpecialty.general,
    );
  }
}

enum WeightUnit {
  kg('kg'),
  lb('lb');

  const WeightUnit(this.wireValue);
  final String wireValue;

  static WeightUnit fromWire(String raw) {
    return values.firstWhere(
      (WeightUnit v) => v.wireValue == raw,
      orElse: () => WeightUnit.kg,
    );
  }
}

enum HeightUnit {
  cm('cm'),
  ftIn('ft_in');

  const HeightUnit(this.wireValue);
  final String wireValue;

  static HeightUnit fromWire(String raw) {
    return values.firstWhere(
      (HeightUnit v) => v.wireValue == raw,
      orElse: () => HeightUnit.cm,
    );
  }
}

enum FoodUnit {
  g('g'),
  oz('oz');

  const FoodUnit(this.wireValue);
  final String wireValue;

  static FoodUnit fromWire(String raw) {
    return values.firstWhere(
      (FoodUnit v) => v.wireValue == raw,
      orElse: () => FoodUnit.g,
    );
  }
}

enum EnergyUnit {
  kcal('kcal'),
  kj('kj');

  const EnergyUnit(this.wireValue);
  final String wireValue;

  static EnergyUnit fromWire(String raw) {
    return values.firstWhere(
      (EnergyUnit v) => v.wireValue == raw,
      orElse: () => EnergyUnit.kcal,
    );
  }
}

enum WaterUnit {
  ml('ml'),
  flOz('fl_oz');

  const WaterUnit(this.wireValue);
  final String wireValue;

  static WaterUnit fromWire(String raw) {
    return values.firstWhere(
      (WaterUnit v) => v.wireValue == raw,
      orElse: () => WaterUnit.ml,
    );
  }
}

enum TimeFormat {
  h24('24h'),
  h12('12h');

  const TimeFormat(this.wireValue);
  final String wireValue;

  static TimeFormat fromWire(String raw) {
    return values.firstWhere(
      (TimeFormat v) => v.wireValue == raw,
      orElse: () => TimeFormat.h24,
    );
  }
}

enum WeekStart {
  monday('monday'),
  sunday('sunday');

  const WeekStart(this.wireValue);
  final String wireValue;

  static WeekStart fromWire(String raw) {
    return values.firstWhere(
      (WeekStart v) => v.wireValue == raw,
      orElse: () => WeekStart.monday,
    );
  }
}

enum DecimalSeparator {
  comma('comma'),
  dot('dot');

  const DecimalSeparator(this.wireValue);
  final String wireValue;

  static DecimalSeparator fromWire(String raw) {
    return values.firstWhere(
      (DecimalSeparator v) => v.wireValue == raw,
      orElse: () => DecimalSeparator.comma,
    );
  }
}

enum DietType {
  balanced('balanced'),
  highProtein('high_protein'),
  ketogenic('ketogenic'),
  lowCarb('low_carb'),
  custom('custom');

  const DietType(this.wireValue);
  final String wireValue;

  static DietType fromWire(String raw) {
    return values.firstWhere(
      (DietType v) => v.wireValue == raw,
      orElse: () => DietType.balanced,
    );
  }
}

enum MacroType {
  protein('protein'),
  carbs('carbs'),
  fats('fats');

  const MacroType(this.wireValue);
  final String wireValue;

  static MacroType? tryFromWire(String? raw) {
    if (raw == null) {
      return null;
    }
    for (final v in values) {
      if (v.wireValue == raw) {
        return v;
      }
    }
    return null;
  }
}

enum WeightContextTag {
  fasted('fasted'),
  postWorkout('post_workout'),
  morning('morning'),
  evening('evening'),
  other('other');

  const WeightContextTag(this.wireValue);
  final String wireValue;

  static WeightContextTag fromWire(String raw) {
    return values.firstWhere(
      (WeightContextTag v) => v.wireValue == raw,
      orElse: () => WeightContextTag.fasted,
    );
  }
}

enum ExternalSource {
  manual('manual'),
  appleHealth('apple_health'),
  healthConnect('health_connect');

  const ExternalSource(this.wireValue);
  final String wireValue;

  static ExternalSource fromWire(String raw) {
    return values.firstWhere(
      (ExternalSource v) => v.wireValue == raw,
      orElse: () => ExternalSource.manual,
    );
  }
}

/// Read-only server-managed plan entitlements (`free` vs `vip`).
final class UserEntitlementsEntity {
  const UserEntitlementsEntity({
    required this.planTier,
    this.maxCustomExercises,
    this.maxCustomWorkouts,
    this.validUntilMs,
  });

  final PlanTier planTier;
  final int? maxCustomExercises;
  final int? maxCustomWorkouts;
  final int? validUntilMs;

  bool get isVip => planTier == PlanTier.vip;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is UserEntitlementsEntity &&
            other.planTier == planTier &&
            other.maxCustomExercises == maxCustomExercises &&
            other.maxCustomWorkouts == maxCustomWorkouts &&
            other.validUntilMs == validUntilMs;
  }

  @override
  int get hashCode => Object.hash(
        planTier,
        maxCustomExercises,
        maxCustomWorkouts,
        validUntilMs,
      );
}

/// Authenticated user profile with SI metrics and read-only [entitlements].
final class UserProfileEntity {
  const UserProfileEntity({
    required this.id,
    required this.email,
    required this.displayName,
    required this.handle,
    required this.bio,
    required this.specialty,
    required this.entitlements,
    required this.version,
    required this.createdAtMs,
    required this.updatedAtMs,
    this.avatarPreset,
    this.avatarUrl,
    this.birthDateIso,
    this.ageYears,
    this.biologicalSex,
    this.heightCm,
    this.startWeightKg,
    this.goalWeightKg,
    this.currentWeightKg,
    this.bmi,
  });

  final String id;
  final String email;
  final String displayName;
  final String handle;
  final String bio;
  final AthleteSpecialty specialty;
  final String? avatarPreset;
  final String? avatarUrl;
  final String? birthDateIso;
  final int? ageYears;
  final BiologicalSex? biologicalSex;
  final double? heightCm;
  final double? startWeightKg;
  final double? goalWeightKg;
  final double? currentWeightKg;
  final double? bmi;
  final UserEntitlementsEntity entitlements;
  final int version;
  final int createdAtMs;
  final int updatedAtMs;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is UserProfileEntity &&
            other.id == id &&
            other.email == email &&
            other.displayName == displayName &&
            other.handle == handle &&
            other.bio == bio &&
            other.specialty == specialty &&
            other.avatarPreset == avatarPreset &&
            other.avatarUrl == avatarUrl &&
            other.birthDateIso == birthDateIso &&
            other.ageYears == ageYears &&
            other.biologicalSex == biologicalSex &&
            other.heightCm == heightCm &&
            other.startWeightKg == startWeightKg &&
            other.goalWeightKg == goalWeightKg &&
            other.currentWeightKg == currentWeightKg &&
            other.bmi == bmi &&
            other.entitlements == entitlements &&
            other.version == version &&
            other.createdAtMs == createdAtMs &&
            other.updatedAtMs == updatedAtMs;
  }

  @override
  int get hashCode => Object.hashAll(<Object?>[
        id,
        email,
        displayName,
        handle,
        bio,
        specialty,
        avatarPreset,
        avatarUrl,
        birthDateIso,
        ageYears,
        biologicalSex,
        heightCm,
        startWeightKg,
        goalWeightKg,
        currentWeightKg,
        bmi,
        entitlements,
        version,
        createdAtMs,
        updatedAtMs,
      ]);
}

/// Live `@handle` availability check result.
final class HandleAvailabilityEntity {
  const HandleAvailabilityEntity({
    required this.handle,
    required this.normalizedHandle,
    required this.available,
    this.reason,
  });

  final String handle;
  final String normalizedHandle;
  final bool available;
  final String? reason;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is HandleAvailabilityEntity &&
            other.handle == handle &&
            other.normalizedHandle == normalizedHandle &&
            other.available == available &&
            other.reason == reason;
  }

  @override
  int get hashCode =>
      Object.hash(handle, normalizedHandle, available, reason);
}

/// UI presentation unit and reminder preferences (persistence remains strictly SI).
final class UserPreferencesEntity {
  const UserPreferencesEntity({
    required this.id,
    required this.userId,
    required this.weightUnit,
    required this.heightUnit,
    required this.foodUnit,
    required this.energyUnit,
    required this.waterUnit,
    required this.timeFormat,
    required this.weekStart,
    required this.decimalSeparator,
    required this.defaultWaterStepMl,
    required this.mealReminderEnabled,
    required this.mealReminderTime,
    required this.waterReminderEnabled,
    required this.healthSyncEnabled,
    required this.version,
    required this.createdAtMs,
    required this.updatedAtMs,
  });

  final String id;
  final String userId;
  final WeightUnit weightUnit;
  final HeightUnit heightUnit;
  final FoodUnit foodUnit;
  final EnergyUnit energyUnit;
  final WaterUnit waterUnit;
  final TimeFormat timeFormat;
  final WeekStart weekStart;
  final DecimalSeparator decimalSeparator;
  final int defaultWaterStepMl;
  final bool mealReminderEnabled;
  final String mealReminderTime;
  final bool waterReminderEnabled;
  final bool healthSyncEnabled;
  final int version;
  final int createdAtMs;
  final int updatedAtMs;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is UserPreferencesEntity &&
            other.id == id &&
            other.userId == userId &&
            other.weightUnit == weightUnit &&
            other.heightUnit == heightUnit &&
            other.foodUnit == foodUnit &&
            other.energyUnit == energyUnit &&
            other.waterUnit == waterUnit &&
            other.timeFormat == timeFormat &&
            other.weekStart == weekStart &&
            other.decimalSeparator == decimalSeparator &&
            other.defaultWaterStepMl == defaultWaterStepMl &&
            other.mealReminderEnabled == mealReminderEnabled &&
            other.mealReminderTime == mealReminderTime &&
            other.waterReminderEnabled == waterReminderEnabled &&
            other.healthSyncEnabled == healthSyncEnabled &&
            other.version == version &&
            other.createdAtMs == createdAtMs &&
            other.updatedAtMs == updatedAtMs;
  }

  @override
  int get hashCode => Object.hashAll(<Object?>[
        id,
        userId,
        weightUnit,
        heightUnit,
        foodUnit,
        energyUnit,
        waterUnit,
        timeFormat,
        weekStart,
        decimalSeparator,
        defaultWaterStepMl,
        mealReminderEnabled,
        mealReminderTime,
        waterReminderEnabled,
        healthSyncEnabled,
        version,
        createdAtMs,
        updatedAtMs,
      ]);
}

/// Configurable daily meal slot (2..8 slots per user).
final class UserMealSlotEntity {
  const UserMealSlotEntity({
    required this.id,
    required this.userId,
    required this.slotIndex,
    required this.name,
    required this.version,
    required this.createdAtMs,
    required this.updatedAtMs,
  });

  final String id;
  final String userId;
  final int slotIndex;
  final String name;
  final int version;
  final int createdAtMs;
  final int updatedAtMs;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is UserMealSlotEntity &&
            other.id == id &&
            other.userId == userId &&
            other.slotIndex == slotIndex &&
            other.name == name &&
            other.version == version &&
            other.createdAtMs == createdAtMs &&
            other.updatedAtMs == updatedAtMs;
  }

  @override
  int get hashCode =>
      Object.hash(id, userId, slotIndex, name, version, createdAtMs, updatedAtMs);
}

/// Active caloric, macro, hydration, and Mifflin-St Jeor goals.
final class NutritionGoalsEntity {
  const NutritionGoalsEntity({
    required this.id,
    required this.userId,
    required this.targetKcal,
    required this.maintenanceKcal,
    required this.dietType,
    required this.proteinPct,
    required this.carbsPct,
    required this.fatsPct,
    required this.exerciseDaysPerWeek,
    required this.goalDeltaPct,
    required this.waterGoalMl,
    required this.version,
    required this.createdAtMs,
    required this.updatedAtMs,
    this.lockedMacro,
    this.bmrKcal,
  });

  final String id;
  final String userId;
  final int targetKcal;
  final int maintenanceKcal;
  final DietType dietType;
  final int proteinPct;
  final int carbsPct;
  final int fatsPct;
  final MacroType? lockedMacro;
  final int exerciseDaysPerWeek;
  final double goalDeltaPct;
  final int waterGoalMl;
  final int? bmrKcal;
  final int version;
  final int createdAtMs;
  final int updatedAtMs;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is NutritionGoalsEntity &&
            other.id == id &&
            other.userId == userId &&
            other.targetKcal == targetKcal &&
            other.maintenanceKcal == maintenanceKcal &&
            other.dietType == dietType &&
            other.proteinPct == proteinPct &&
            other.carbsPct == carbsPct &&
            other.fatsPct == fatsPct &&
            other.lockedMacro == lockedMacro &&
            other.exerciseDaysPerWeek == exerciseDaysPerWeek &&
            other.goalDeltaPct == goalDeltaPct &&
            other.waterGoalMl == waterGoalMl &&
            other.bmrKcal == bmrKcal &&
            other.version == version &&
            other.createdAtMs == createdAtMs &&
            other.updatedAtMs == updatedAtMs;
  }

  @override
  int get hashCode => Object.hashAll(<Object?>[
        id,
        userId,
        targetKcal,
        maintenanceKcal,
        dietType,
        proteinPct,
        carbsPct,
        fatsPct,
        lockedMacro,
        exerciseDaysPerWeek,
        goalDeltaPct,
        waterGoalMl,
        bmrKcal,
        version,
        createdAtMs,
        updatedAtMs,
      ]);
}

/// Body weight log entry stored strictly in SI `kg`.
final class WeightEntryEntity {
  const WeightEntryEntity({
    required this.id,
    required this.userId,
    required this.weightKg,
    required this.loggedDateIso,
    required this.recordedAtMs,
    required this.contextTag,
    required this.externalSource,
    required this.version,
    required this.createdAtMs,
    required this.updatedAtMs,
    this.note,
  });

  final String id;
  final String userId;
  final double weightKg;
  final String loggedDateIso;
  final int recordedAtMs;
  final WeightContextTag contextTag;
  final String? note;
  final ExternalSource externalSource;
  final int version;
  final int createdAtMs;
  final int updatedAtMs;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is WeightEntryEntity &&
            other.id == id &&
            other.userId == userId &&
            other.weightKg == weightKg &&
            other.loggedDateIso == loggedDateIso &&
            other.recordedAtMs == recordedAtMs &&
            other.contextTag == contextTag &&
            other.note == note &&
            other.externalSource == externalSource &&
            other.version == version &&
            other.createdAtMs == createdAtMs &&
            other.updatedAtMs == updatedAtMs;
  }

  @override
  int get hashCode => Object.hashAll(<Object?>[
        id,
        userId,
        weightKg,
        loggedDateIso,
        recordedAtMs,
        contextTag,
        note,
        externalSource,
        version,
        createdAtMs,
        updatedAtMs,
      ]);
}

/// Reactive summary projection of a user's weight entries.
final class WeightHistorySummary {
  const WeightHistorySummary({
    required this.items,
    this.minKg,
    this.avgKg,
    this.maxKg,
    this.latestKg,
  });

  final List<WeightEntryEntity> items;
  final double? minKg;
  final double? avgKg;
  final double? maxKg;
  final double? latestKg;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is WeightHistorySummary &&
            _listsEqual(other.items, items) &&
            other.minKg == minKg &&
            other.avgKg == avgKg &&
            other.maxKg == maxKg &&
            other.latestKg == latestKg;
  }

  @override
  int get hashCode => Object.hash(
        Object.hashAll(items),
        minKg,
        avgKg,
        maxKg,
        latestKg,
      );
}

bool _listsEqual<T>(List<T> a, List<T> b) {
  if (identical(a, b)) {
    return true;
  }
  if (a.length != b.length) {
    return false;
  }
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) {
      return false;
    }
  }
  return true;
}
