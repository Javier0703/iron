import 'package:flutter/foundation.dart' show listEquals;

/// Origin of a food catalog item aligned with `/contracts/openapi.yaml`.
enum FoodSource {
  system('system'),
  openfoodfacts('openfoodfacts'),
  community('community'),
  user('user');

  const FoodSource(this.wireValue);
  final String wireValue;

  static FoodSource fromWire(String raw) {
    return values.firstWhere(
      (FoodSource v) => v.wireValue == raw,
      orElse: () => FoodSource.user,
    );
  }
}

/// Serving unit label persisted on a food item.
enum ServingLabel {
  g('g'),
  ml('ml'),
  unit('unit'),
  serving('serving'),
  tbsp('tbsp'),
  tsp('tsp');

  const ServingLabel(this.wireValue);
  final String wireValue;

  static ServingLabel fromWire(String raw) {
    return values.firstWhere(
      (ServingLabel v) => v.wireValue == raw,
      orElse: () => ServingLabel.g,
    );
  }
}

/// Resolution outcome of the 3-tier hybrid barcode lookup cascade.
enum BarcodeLookupStatus {
  foundLocal,
  foundRemoteCached,
  notFound,
  offlineMiss,
}

/// Nine optional micronutrients defined per `baseAmountG` strictly in SI (`g` / `mg`).
final class Micronutrients {
  const Micronutrients({
    this.sugarsG,
    this.fiberG,
    this.saturatedFatG,
    this.monounsaturatedFatG,
    this.polyunsaturatedFatG,
    this.transFatG,
    this.saltG,
    this.sodiumMg,
    this.cholesterolMg,
  });

  const Micronutrients.empty()
      : sugarsG = null,
        fiberG = null,
        saturatedFatG = null,
        monounsaturatedFatG = null,
        polyunsaturatedFatG = null,
        transFatG = null,
        saltG = null,
        sodiumMg = null,
        cholesterolMg = null;

  final double? sugarsG;
  final double? fiberG;
  final double? saturatedFatG;
  final double? monounsaturatedFatG;
  final double? polyunsaturatedFatG;
  final double? transFatG;
  final double? saltG;
  final double? sodiumMg;
  final double? cholesterolMg;

  bool get hasAny =>
      sugarsG != null ||
      fiberG != null ||
      saturatedFatG != null ||
      monounsaturatedFatG != null ||
      polyunsaturatedFatG != null ||
      transFatG != null ||
      saltG != null ||
      sodiumMg != null ||
      cholesterolMg != null;

  bool get isEmpty => !hasAny;

  /// Emits all 9 micronutrient keys explicitly (including `null`s) so sync
  /// payloads clear previously populated optional values deterministically.
  Map<String, Object?> toSyncJson() {
    return <String, Object?>{
      'sugars_g': sugarsG,
      'fiber_g': fiberG,
      'saturated_fat_g': saturatedFatG,
      'monounsaturated_fat_g': monounsaturatedFatG,
      'polyunsaturated_fat_g': polyunsaturatedFatG,
      'trans_fat_g': transFatG,
      'salt_g': saltG,
      'sodium_mg': sodiumMg,
      'cholesterol_mg': cholesterolMg,
    };
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is Micronutrients &&
            other.sugarsG == sugarsG &&
            other.fiberG == fiberG &&
            other.saturatedFatG == saturatedFatG &&
            other.monounsaturatedFatG == monounsaturatedFatG &&
            other.polyunsaturatedFatG == polyunsaturatedFatG &&
            other.transFatG == transFatG &&
            other.saltG == saltG &&
            other.sodiumMg == sodiumMg &&
            other.cholesterolMg == cholesterolMg;
  }

  @override
  int get hashCode => Object.hash(
        sugarsG,
        fiberG,
        saturatedFatG,
        monounsaturatedFatG,
        polyunsaturatedFatG,
        transFatG,
        saltG,
        sodiumMg,
        cholesterolMg,
      );
}

/// Immutable food domain entity stored strictly in SI units (`g`, `mg`, `kcal`).
final class Food {
  const Food({
    required this.id,
    this.ownerUserId,
    required this.name,
    this.brand,
    this.barcode,
    required this.source,
    required this.baseAmountG,
    required this.defaultServingG,
    required this.servingLabel,
    required this.kcal,
    required this.proteinG,
    required this.carbsG,
    required this.fatsG,
    this.micronutrients = const Micronutrients.empty(),
    required this.version,
    required this.createdAtMs,
    required this.updatedAtMs,
    this.deletedAtMs,
  });

  final String id;
  final String? ownerUserId;
  final String name;
  final String? brand;
  final String? barcode;
  final FoodSource source;
  final double baseAmountG;
  final double defaultServingG;
  final ServingLabel servingLabel;
  final double kcal;
  final double proteinG;
  final double carbsG;
  final double fatsG;
  final Micronutrients micronutrients;
  final int version;
  final int createdAtMs;
  final int updatedAtMs;
  final int? deletedAtMs;

  bool get isPublic => ownerUserId == null;
  bool get isOwnedByUser => ownerUserId != null;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is Food &&
            other.id == id &&
            other.ownerUserId == ownerUserId &&
            other.name == name &&
            other.brand == brand &&
            other.barcode == barcode &&
            other.source == source &&
            other.baseAmountG == baseAmountG &&
            other.defaultServingG == defaultServingG &&
            other.servingLabel == servingLabel &&
            other.kcal == kcal &&
            other.proteinG == proteinG &&
            other.carbsG == carbsG &&
            other.fatsG == fatsG &&
            other.micronutrients == micronutrients &&
            other.version == version &&
            other.createdAtMs == createdAtMs &&
            other.updatedAtMs == updatedAtMs &&
            other.deletedAtMs == deletedAtMs;
  }

  @override
  int get hashCode => Object.hashAll(<Object?>[
        id,
        ownerUserId,
        name,
        brand,
        barcode,
        source,
        baseAmountG,
        defaultServingG,
        servingLabel,
        kcal,
        proteinG,
        carbsG,
        fatsG,
        micronutrients,
        version,
        createdAtMs,
        updatedAtMs,
        deletedAtMs,
      ]);
}

/// Immutable ingredient row inside a composite [Recipe].
final class RecipeIngredient {
  const RecipeIngredient({
    required this.id,
    required this.recipeId,
    required this.foodId,
    required this.foodName,
    required this.amountG,
    required this.position,
    this.food,
    required this.version,
    required this.createdAtMs,
    required this.updatedAtMs,
  });

  final String id;
  final String recipeId;
  final String foodId;
  final String foodName;
  final double amountG;
  final int position;
  final Food? food;
  final int version;
  final int createdAtMs;
  final int updatedAtMs;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is RecipeIngredient &&
            other.id == id &&
            other.recipeId == recipeId &&
            other.foodId == foodId &&
            other.foodName == foodName &&
            other.amountG == amountG &&
            other.position == position &&
            other.food == food &&
            other.version == version &&
            other.createdAtMs == createdAtMs &&
            other.updatedAtMs == updatedAtMs;
  }

  @override
  int get hashCode => Object.hash(
        id,
        recipeId,
        foodId,
        foodName,
        amountG,
        position,
        food,
        version,
        createdAtMs,
        updatedAtMs,
      );
}

/// Immutable composite multi-ingredient recipe entity.
final class Recipe {
  const Recipe({
    required this.id,
    required this.userId,
    required this.name,
    required this.servingsYield,
    required this.ingredients,
    required this.version,
    required this.createdAtMs,
    required this.updatedAtMs,
    this.deletedAtMs,
  });

  final String id;
  final String userId;
  final String name;
  final double servingsYield;
  final List<RecipeIngredient> ingredients;
  final int version;
  final int createdAtMs;
  final int updatedAtMs;
  final int? deletedAtMs;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is Recipe &&
            other.id == id &&
            other.userId == userId &&
            other.name == name &&
            other.servingsYield == servingsYield &&
            listEquals(other.ingredients, ingredients) &&
            other.version == version &&
            other.createdAtMs == createdAtMs &&
            other.updatedAtMs == updatedAtMs &&
            other.deletedAtMs == deletedAtMs;
  }

  @override
  int get hashCode => Object.hash(
        id,
        userId,
        name,
        servingsYield,
        Object.hashAll(ingredients),
        version,
        createdAtMs,
        updatedAtMs,
        deletedAtMs,
      );
}

/// Immutable logged food or recipe intake entry for a calendar date and meal slot.
final class DiaryEntry {
  const DiaryEntry({
    required this.id,
    required this.userId,
    required this.diaryDateIso,
    required this.mealSlotId,
    this.foodId,
    this.recipeId,
    required this.itemNameSnapshot,
    required this.quantityG,
    this.servingsCount,
    required this.kcal,
    required this.proteinG,
    required this.carbsG,
    required this.fatsG,
    this.micronutrients = const Micronutrients.empty(),
    required this.version,
    required this.createdAtMs,
    required this.updatedAtMs,
    this.deletedAtMs,
  });

  final String id;
  final String userId;
  final String diaryDateIso;
  final String mealSlotId;
  final String? foodId;
  final String? recipeId;
  final String itemNameSnapshot;
  final double quantityG;
  final double? servingsCount;
  final double kcal;
  final double proteinG;
  final double carbsG;
  final double fatsG;
  final Micronutrients micronutrients;
  final int version;
  final int createdAtMs;
  final int updatedAtMs;
  final int? deletedAtMs;

  bool get isFoodEntry => foodId != null && foodId!.isNotEmpty;
  bool get isRecipeEntry => recipeId != null && recipeId!.isNotEmpty;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is DiaryEntry &&
            other.id == id &&
            other.userId == userId &&
            other.diaryDateIso == diaryDateIso &&
            other.mealSlotId == mealSlotId &&
            other.foodId == foodId &&
            other.recipeId == recipeId &&
            other.itemNameSnapshot == itemNameSnapshot &&
            other.quantityG == quantityG &&
            other.servingsCount == servingsCount &&
            other.kcal == kcal &&
            other.proteinG == proteinG &&
            other.carbsG == carbsG &&
            other.fatsG == fatsG &&
            other.micronutrients == micronutrients &&
            other.version == version &&
            other.createdAtMs == createdAtMs &&
            other.updatedAtMs == updatedAtMs &&
            other.deletedAtMs == deletedAtMs;
  }

  @override
  int get hashCode => Object.hashAll(<Object?>[
        id,
        userId,
        diaryDateIso,
        mealSlotId,
        foodId,
        recipeId,
        itemNameSnapshot,
        quantityG,
        servingsCount,
        kcal,
        proteinG,
        carbsG,
        fatsG,
        micronutrients,
        version,
        createdAtMs,
        updatedAtMs,
        deletedAtMs,
      ]);
}

/// Immutable hydration intake delta logged for a calendar date in SI `ml`.
final class WaterLog {
  const WaterLog({
    required this.id,
    required this.userId,
    required this.diaryDateIso,
    required this.amountMl,
    required this.stepUsedMl,
    required this.version,
    required this.createdAtMs,
    required this.updatedAtMs,
    this.deletedAtMs,
  });

  final String id;
  final String userId;
  final String diaryDateIso;
  final int amountMl;
  final int stepUsedMl;
  final int version;
  final int createdAtMs;
  final int updatedAtMs;
  final int? deletedAtMs;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is WaterLog &&
            other.id == id &&
            other.userId == userId &&
            other.diaryDateIso == diaryDateIso &&
            other.amountMl == amountMl &&
            other.stepUsedMl == stepUsedMl &&
            other.version == version &&
            other.createdAtMs == createdAtMs &&
            other.updatedAtMs == updatedAtMs &&
            other.deletedAtMs == deletedAtMs;
  }

  @override
  int get hashCode => Object.hash(
        id,
        userId,
        diaryDateIso,
        amountMl,
        stepUsedMl,
        version,
        createdAtMs,
        updatedAtMs,
        deletedAtMs,
      );
}

/// Scaled energy, macronutrients, and optional micronutrients in SI units.
final class NutritionTotals {
  const NutritionTotals({
    required this.quantityG,
    required this.scaleFactor,
    required this.kcal,
    required this.proteinG,
    required this.carbsG,
    required this.fatsG,
    this.micronutrients = const Micronutrients.empty(),
  });

  const NutritionTotals.zero({this.quantityG = 0, this.scaleFactor = 0})
      : kcal = 0,
        proteinG = 0,
        carbsG = 0,
        fatsG = 0,
        micronutrients = const Micronutrients.empty();

  final double quantityG;
  final double scaleFactor;
  final double kcal;
  final double proteinG;
  final double carbsG;
  final double fatsG;
  final Micronutrients micronutrients;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is NutritionTotals &&
            other.quantityG == quantityG &&
            other.scaleFactor == scaleFactor &&
            other.kcal == kcal &&
            other.proteinG == proteinG &&
            other.carbsG == carbsG &&
            other.fatsG == fatsG &&
            other.micronutrients == micronutrients;
  }

  @override
  int get hashCode => Object.hash(
        quantityG,
        scaleFactor,
        kcal,
        proteinG,
        carbsG,
        fatsG,
        micronutrients,
      );
}

/// Aggregated recipe nutrition breakdown across total batch, per serving, and per 100g.
final class RecipeNutritionBreakdown {
  const RecipeNutritionBreakdown({
    required this.totalWeightG,
    required this.servingsYield,
    required this.weightPerServingG,
    required this.total,
    required this.perServing,
    required this.per100g,
  });

  final double totalWeightG;
  final double servingsYield;
  final double weightPerServingG;
  final NutritionTotals total;
  final NutritionTotals perServing;
  final NutritionTotals per100g;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is RecipeNutritionBreakdown &&
            other.totalWeightG == totalWeightG &&
            other.servingsYield == servingsYield &&
            other.weightPerServingG == weightPerServingG &&
            other.total == total &&
            other.perServing == perServing &&
            other.per100g == per100g;
  }

  @override
  int get hashCode => Object.hash(
        totalWeightG,
        servingsYield,
        weightPerServingG,
        total,
        perServing,
        per100g,
      );
}

/// Per-meal-slot breakdown inside [DailyNutritionSummary].
final class MealSlotNutritionSummary {
  const MealSlotNutritionSummary({
    required this.mealSlotId,
    required this.mealSlotName,
    required this.slotIndex,
    required this.entries,
    required this.totalKcal,
    required this.totalProteinG,
    required this.totalCarbsG,
    required this.totalFatsG,
    this.totalMicronutrients = const Micronutrients.empty(),
  });

  final String mealSlotId;
  final String mealSlotName;
  final int slotIndex;
  final List<DiaryEntry> entries;
  final double totalKcal;
  final double totalProteinG;
  final double totalCarbsG;
  final double totalFatsG;
  final Micronutrients totalMicronutrients;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is MealSlotNutritionSummary &&
            other.mealSlotId == mealSlotId &&
            other.mealSlotName == mealSlotName &&
            other.slotIndex == slotIndex &&
            listEquals(other.entries, entries) &&
            other.totalKcal == totalKcal &&
            other.totalProteinG == totalProteinG &&
            other.totalCarbsG == totalCarbsG &&
            other.totalFatsG == totalFatsG &&
            other.totalMicronutrients == totalMicronutrients;
  }

  @override
  int get hashCode => Object.hash(
        mealSlotId,
        mealSlotName,
        slotIndex,
        Object.hashAll(entries),
        totalKcal,
        totalProteinG,
        totalCarbsG,
        totalFatsG,
        totalMicronutrients,
      );
}

/// Full daily nutrition and hydration summary compared against user targets.
final class DailyNutritionSummary {
  const DailyNutritionSummary({
    required this.diaryDateIso,
    required this.mealSlots,
    required this.allEntries,
    required this.totalKcal,
    required this.totalProteinG,
    required this.totalCarbsG,
    required this.totalFatsG,
    required this.totalMicronutrients,
    required this.totalWaterMl,
    required this.targetKcal,
    required this.targetProteinG,
    required this.targetCarbsG,
    required this.targetFatsG,
    required this.targetWaterMl,
    required this.remainingKcal,
    required this.remainingWaterMl,
    required this.kcalProgress,
    required this.kcalProgressUnclamped,
    required this.proteinProgress,
    required this.carbsProgress,
    required this.fatsProgress,
    required this.waterProgress,
  });

  final String diaryDateIso;
  final List<MealSlotNutritionSummary> mealSlots;
  final List<DiaryEntry> allEntries;
  final double totalKcal;
  final double totalProteinG;
  final double totalCarbsG;
  final double totalFatsG;
  final Micronutrients totalMicronutrients;
  final int totalWaterMl;
  final int targetKcal;
  final double targetProteinG;
  final double targetCarbsG;
  final double targetFatsG;
  final int targetWaterMl;
  final double remainingKcal;
  final int remainingWaterMl;
  final double kcalProgress;
  final double kcalProgressUnclamped;
  final double proteinProgress;
  final double carbsProgress;
  final double fatsProgress;
  final double waterProgress;

  bool get isOverKcalGoal => totalKcal > targetKcal;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is DailyNutritionSummary &&
            other.diaryDateIso == diaryDateIso &&
            listEquals(other.mealSlots, mealSlots) &&
            listEquals(other.allEntries, allEntries) &&
            other.totalKcal == totalKcal &&
            other.totalProteinG == totalProteinG &&
            other.totalCarbsG == totalCarbsG &&
            other.totalFatsG == totalFatsG &&
            other.totalMicronutrients == totalMicronutrients &&
            other.totalWaterMl == totalWaterMl &&
            other.targetKcal == targetKcal &&
            other.targetProteinG == targetProteinG &&
            other.targetCarbsG == targetCarbsG &&
            other.targetFatsG == targetFatsG &&
            other.targetWaterMl == targetWaterMl &&
            other.remainingKcal == remainingKcal &&
            other.remainingWaterMl == remainingWaterMl &&
            other.kcalProgress == kcalProgress &&
            other.kcalProgressUnclamped == kcalProgressUnclamped &&
            other.proteinProgress == proteinProgress &&
            other.carbsProgress == carbsProgress &&
            other.fatsProgress == fatsProgress &&
            other.waterProgress == waterProgress;
  }

  @override
  int get hashCode => Object.hashAll(<Object?>[
        diaryDateIso,
        Object.hashAll(mealSlots),
        Object.hashAll(allEntries),
        totalKcal,
        totalProteinG,
        totalCarbsG,
        totalFatsG,
        totalMicronutrients,
        totalWaterMl,
        targetKcal,
        targetProteinG,
        targetCarbsG,
        targetFatsG,
        targetWaterMl,
        remainingKcal,
        remainingWaterMl,
        kcalProgress,
        kcalProgressUnclamped,
        proteinProgress,
        carbsProgress,
        fatsProgress,
        waterProgress,
      ]);
}

/// Outcome of resolving a barcode through local Drift -> backend/OpenFoodFacts -> manual fallback.
final class BarcodeLookupResult {
  const BarcodeLookupResult._({
    required this.status,
    required this.barcode,
    this.food,
    this.errorMessage,
  });

  const BarcodeLookupResult.foundLocal({
    required String barcode,
    required Food food,
  }) : this._(
          status: BarcodeLookupStatus.foundLocal,
          barcode: barcode,
          food: food,
        );

  const BarcodeLookupResult.foundRemoteCached({
    required String barcode,
    required Food food,
  }) : this._(
          status: BarcodeLookupStatus.foundRemoteCached,
          barcode: barcode,
          food: food,
        );

  const BarcodeLookupResult.notFound({
    required String barcode,
  }) : this._(
          status: BarcodeLookupStatus.notFound,
          barcode: barcode,
        );

  const BarcodeLookupResult.offlineMiss({
    required String barcode,
    String? errorMessage,
  }) : this._(
          status: BarcodeLookupStatus.offlineMiss,
          barcode: barcode,
          errorMessage: errorMessage,
        );

  final BarcodeLookupStatus status;
  final String barcode;
  final Food? food;
  final String? errorMessage;

  bool get isFound =>
      status == BarcodeLookupStatus.foundLocal ||
      status == BarcodeLookupStatus.foundRemoteCached;

  bool get shouldOfferManualCreation =>
      status == BarcodeLookupStatus.notFound ||
      status == BarcodeLookupStatus.offlineMiss;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is BarcodeLookupResult &&
            other.status == status &&
            other.barcode == barcode &&
            other.food == food &&
            other.errorMessage == errorMessage;
  }

  @override
  int get hashCode => Object.hash(status, barcode, food, errorMessage);
}
