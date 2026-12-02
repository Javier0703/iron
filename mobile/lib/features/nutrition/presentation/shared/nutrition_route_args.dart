import 'package:iron_mobile/features/nutrition/domain/entities/nutrition_entities.dart';

/// Route extra payload for opening the food & recipe picker for a diary meal slot.
final class FoodPickerArgs {
  const FoodPickerArgs({
    required this.diaryDateIso,
    required this.mealSlotId,
    required this.mealSlotName,
  });

  final String diaryDateIso;
  final String mealSlotId;
  final String mealSlotName;
}

/// Mode for [FoodDetailScreen].
enum FoodDetailMode {
  addFood,
  addRecipe,
  editEntry,
}

/// Route extra payload for viewing, scaling, adding, or editing a food/recipe diary entry.
final class FoodDetailArgs {
  const FoodDetailArgs._({
    required this.mode,
    required this.mealSlotName,
    this.food,
    this.recipe,
    this.entry,
    this.diaryDateIso,
    this.mealSlotId,
  });

  const FoodDetailArgs.addFood({
    required Food food,
    required String diaryDateIso,
    required String mealSlotId,
    required String mealSlotName,
  }) : this._(
          mode: FoodDetailMode.addFood,
          food: food,
          diaryDateIso: diaryDateIso,
          mealSlotId: mealSlotId,
          mealSlotName: mealSlotName,
        );

  const FoodDetailArgs.addRecipe({
    required Recipe recipe,
    required String diaryDateIso,
    required String mealSlotId,
    required String mealSlotName,
  }) : this._(
          mode: FoodDetailMode.addRecipe,
          recipe: recipe,
          diaryDateIso: diaryDateIso,
          mealSlotId: mealSlotId,
          mealSlotName: mealSlotName,
        );

  FoodDetailArgs.editEntry({
    required DiaryEntry entry,
    required String mealSlotName,
  }) : this._(
          mode: FoodDetailMode.editEntry,
          entry: entry,
          diaryDateIso: entry.diaryDateIso,
          mealSlotId: entry.mealSlotId,
          mealSlotName: mealSlotName,
        );

  final FoodDetailMode mode;
  final String mealSlotName;
  final Food? food;
  final Recipe? recipe;
  final DiaryEntry? entry;
  final String? diaryDateIso;
  final String? mealSlotId;
}

/// Route extra payload for creating or editing a custom food.
final class CreateEditFoodArgs {
  const CreateEditFoodArgs({
    this.existingFood,
    this.initialBarcode,
    this.diaryDateIso,
    this.mealSlotId,
    this.mealSlotName,
  });

  final Food? existingFood;
  final String? initialBarcode;
  final String? diaryDateIso;
  final String? mealSlotId;
  final String? mealSlotName;
}

/// Outcome returned when closing [BarcodeScannerScreen].
final class BarcodeScanOutcome {
  const BarcodeScanOutcome.found({
    required Food food,
    required bool fromRemote,
  }) : this._(
          foundFood: food,
          fromRemote: fromRemote,
          manualBarcode: null,
        );

  const BarcodeScanOutcome.createManual(String barcode)
      : this._(
          foundFood: null,
          fromRemote: false,
          manualBarcode: barcode,
        );

  const BarcodeScanOutcome._({
    required this.foundFood,
    required this.fromRemote,
    required this.manualBarcode,
  });

  final Food? foundFood;
  final bool fromRemote;
  final String? manualBarcode;
}

/// Route extra payload for creating or editing a composite recipe.
final class RecipeEditorArgs {
  const RecipeEditorArgs({
    this.existingRecipe,
  });

  final Recipe? existingRecipe;
}
