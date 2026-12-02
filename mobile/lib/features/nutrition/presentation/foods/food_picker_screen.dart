import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:iron_mobile/core/database/app_database.dart';
import 'package:iron_mobile/core/design_system/design_system.dart';
import 'package:iron_mobile/core/providers/core_providers.dart';
import 'package:iron_mobile/core/router/iron_routes.dart';
import 'package:iron_mobile/features/nutrition/data/food_json_mapper.dart';
import 'package:iron_mobile/features/nutrition/data/nutrition_providers.dart';
import 'package:iron_mobile/features/nutrition/domain/entities/nutrition_entities.dart';
import 'package:iron_mobile/features/nutrition/domain/usecases/food_scaling_engine.dart';
import 'package:iron_mobile/features/nutrition/domain/usecases/recipe_nutrition_aggregator.dart';
import 'package:iron_mobile/features/nutrition/presentation/shared/nutrition_display_formatter.dart';
import 'package:iron_mobile/features/nutrition/presentation/shared/nutrition_route_args.dart';
import 'package:iron_mobile/features/nutrition/presentation/shared/nutrition_subview_topbar.dart';
import 'package:iron_mobile/features/users/domain/entities/user_entities.dart';
import 'package:iron_mobile/features/users/domain/usecases/user_preferences_defaults.dart';

enum _PickerTab {
  myFoods,
  myRecipes,
  library,
}

/// Full-screen Food & Recipe Picker matching Vista 2 of `nutricion.html`:
/// reactive Drift search, EAN/QR barcode scanner trigger, and 3 tabs
/// (`Mis Alimentos`, `Mis Recetas`, `Biblioteca`).
class FoodPickerScreen extends ConsumerStatefulWidget {
  const FoodPickerScreen({
    required this.args,
    super.key,
  });

  final FoodPickerArgs args;

  @override
  ConsumerState<FoodPickerScreen> createState() => _FoodPickerScreenState();
}

class _FoodPickerScreenState extends ConsumerState<FoodPickerScreen> {
  final TextEditingController _searchController = TextEditingController();
  _PickerTab _activeTab = _PickerTab.myFoods;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openCreateFood({String? initialBarcode}) async {
    final added = await context.push<bool>(
      IronRoutes.nutritionCreateFood,
      extra: CreateEditFoodArgs(
        initialBarcode: initialBarcode,
        diaryDateIso: widget.args.diaryDateIso,
        mealSlotId: widget.args.mealSlotId,
        mealSlotName: widget.args.mealSlotName,
      ),
    );
    if (added == true && mounted) {
      context.pop(true);
    }
  }

  Future<void> _openBarcodeScanner() async {
    final outcome = await context.push<BarcodeScanOutcome>(
      IronRoutes.nutritionBarcodeScanner,
    );
    if (!mounted || outcome == null) {
      return;
    }

    if (outcome.foundFood != null) {
      showIronToast(
        context,
        outcome.fromRemote
            ? 'Producto encontrado en OpenFoodFacts'
            : 'Producto encontrado en tu catálogo',
      );
      await _openFoodDetail(outcome.foundFood!);
      return;
    }

    if (outcome.manualBarcode != null) {
      await _openCreateFood(initialBarcode: outcome.manualBarcode);
    }
  }

  Future<void> _openFoodDetail(Food food) async {
    final changed = await context.push<bool>(
      IronRoutes.nutritionFoodDetail,
      extra: FoodDetailArgs.addFood(
        food: food,
        diaryDateIso: widget.args.diaryDateIso,
        mealSlotId: widget.args.mealSlotId,
        mealSlotName: widget.args.mealSlotName,
      ),
    );
    if (changed == true && mounted) {
      context.pop(true);
    }
  }

  Future<void> _openRecipeDetail(Recipe recipe) async {
    final changed = await context.push<bool>(
      IronRoutes.nutritionFoodDetail,
      extra: FoodDetailArgs.addRecipe(
        recipe: recipe,
        diaryDateIso: widget.args.diaryDateIso,
        mealSlotId: widget.args.mealSlotId,
        mealSlotName: widget.args.mealSlotName,
      ),
    );
    if (changed == true && mounted) {
      context.pop(true);
    }
  }

  List<Food> _filterFoods(List<Food> items) {
    final normalized = normalizeNutritionSearchText(_query);
    if (normalized.isEmpty) {
      return items;
    }
    return items.where((Food f) {
      final name = normalizeNutritionSearchText(f.name);
      final brand = normalizeNutritionSearchText(f.brand ?? '');
      final barcode = (f.barcode ?? '').toLowerCase();
      return name.contains(normalized) ||
          brand.contains(normalized) ||
          barcode.contains(normalized);
    }).toList(growable: false);
  }

  List<Recipe> _filterRecipes(List<Recipe> items) {
    final normalized = normalizeNutritionSearchText(_query);
    if (normalized.isEmpty) {
      return items;
    }
    return items.where((Recipe r) {
      if (normalizeNutritionSearchText(r.name).contains(normalized)) {
        return true;
      }
      return r.ingredients.any(
        (RecipeIngredient ing) =>
            normalizeNutritionSearchText(ing.foodName).contains(normalized),
      );
    }).toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final primaryUser = ref.watch(primaryUserStreamProvider).valueOrNull;
    if (primaryUser == null) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: IronColors.hero),
        ),
      );
    }

    final userId = primaryUser.id;
    final prefs =
        ref.watch(userPreferencesStreamProvider(userId)).valueOrNull ??
            defaultUserPreferences(userId);
    final summary = ref
        .watch(
          dailyNutritionSummaryStreamProvider(
            (userId: userId, diaryDateIso: widget.args.diaryDateIso),
          ),
        )
        .valueOrNull;

    final currentSlot = summary?.mealSlots.cast<MealSlotNutritionSummary?>().firstWhere(
          (MealSlotNutritionSummary? s) =>
              s?.mealSlotId == widget.args.mealSlotId,
          orElse: () => null,
        );
    final slotEnergy = NutritionDisplayFormatter.formatEnergy(
      currentSlot?.totalKcal ?? 0,
      prefs,
    );
    final slotCount = currentSlot?.entries.length ?? 0;

    final myFoods = _filterFoods(
      ref.watch(myFoodsStreamProvider(userId)).valueOrNull ?? const <Food>[],
    );
    final myRecipes = _filterRecipes(
      ref.watch(myRecipesStreamProvider(userId)).valueOrNull ??
          const <Recipe>[],
    );
    final libraryFoods = _filterFoods(
      ref.watch(publicFoodsCatalogProvider).valueOrNull ?? const <Food>[],
    );

    final sectionDesc = switch (_activeTab) {
      _PickerTab.myFoods => 'Tus alimentos guardados',
      _PickerTab.myRecipes => 'Tus conjuntos de alimentos',
      _PickerTab.library => 'Base de datos general IRON',
    };
    final resultCount = switch (_activeTab) {
      _PickerTab.myFoods => myFoods.length,
      _PickerTab.myRecipes => myRecipes.length,
      _PickerTab.library => libraryFoods.length,
    };

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(
                IronSpacing.screenHorizontal,
                10,
                IronSpacing.screenHorizontal,
                14,
              ),
              child: NutritionSubviewTopbar(
                title: 'Añadir a ${widget.args.mealSlotName}',
                subtitle: 'Total actual: $slotEnergy · $slotCount elem.',
                onBack: () => context.pop(),
                trailingAction: NutritionLimePlusButton(
                  key: const Key('picker_create_food_btn'),
                  tooltip: 'Crear nuevo alimento',
                  onTap: () => _openCreateFood(),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: IronSpacing.screenHorizontal,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: DecoratedBox(
                          decoration: const BoxDecoration(
                            borderRadius: BorderRadius.all(Radius.circular(15)),
                            boxShadow: IronShadows.cardSubtle,
                          ),
                          child: TextField(
                            key: const Key('picker_search_input'),
                            controller: _searchController,
                            onChanged: (String v) => setState(() => _query = v),
                            style: IronTypography.bodyInput,
                            decoration: InputDecoration(
                              hintText: 'Buscar alimento, marca o receta...',
                              prefixIcon: const Icon(
                                Icons.search_rounded,
                                size: 18,
                                color: IronColors.textSecondary,
                              ),
                              suffixIcon: _query.isNotEmpty
                                  ? IconButton(
                                      tooltip: 'Limpiar',
                                      onPressed: () {
                                        _searchController.clear();
                                        setState(() => _query = '');
                                      },
                                      icon: const Icon(
                                        Icons.close_rounded,
                                        size: 16,
                                        color: IronColors.textSecondary,
                                      ),
                                    )
                                  : null,
                              border: const OutlineInputBorder(
                                borderRadius: BorderRadius.all(
                                  Radius.circular(15),
                                ),
                                borderSide: BorderSide(
                                  color: IronColors.borderCard,
                                ),
                              ),
                              enabledBorder: const OutlineInputBorder(
                                borderRadius: BorderRadius.all(
                                  Radius.circular(15),
                                ),
                                borderSide: BorderSide(
                                  color: IronColors.borderCard,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Material(
                        color: IronColors.hero,
                        borderRadius: const BorderRadius.all(
                          Radius.circular(15),
                        ),
                        child: InkWell(
                          key: const Key('picker_scan_btn'),
                          borderRadius: const BorderRadius.all(
                            Radius.circular(15),
                          ),
                          onTap: () => unawaited(_openBarcodeScanner()),
                          child: const Tooltip(
                            message: 'Escanear código de barras',
                            child: SizedBox(
                              width: 48,
                              height: 48,
                              child: Icon(
                                Icons.qr_code_scanner_rounded,
                                size: 22,
                                color: IronColors.accentLime,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _PickerTabsBar(
                    activeTab: _activeTab,
                    onChanged: (_PickerTab t) =>
                        setState(() => _activeTab = t),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          sectionDesc,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: IronTypography.labelCompact.copyWith(
                            color: IronColors.textSecondary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '$resultCount ${resultCount == 1 ? 'resultado' : 'resultados'}',
                        style: IronTypography.labelCompact.tabular.copyWith(
                          color: IronColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  IronSpacing.screenHorizontal,
                  0,
                  IronSpacing.screenHorizontal,
                  18,
                ),
                children: <Widget>[
                  if (resultCount == 0)
                    _EmptyPickerCard(
                      isRecipeTab: _activeTab == _PickerTab.myRecipes,
                      onCreateFood: () => unawaited(_openCreateFood()),
                      onCreateRecipe: () =>
                          context.push(IronRoutes.nutritionRecipeEditor),
                    )
                  else if (_activeTab == _PickerTab.myRecipes)
                    for (final recipe in myRecipes)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _PickerRecipeCard(
                          recipe: recipe,
                          prefs: prefs,
                          onTap: () => unawaited(_openRecipeDetail(recipe)),
                        ),
                      )
                  else
                    for (final food
                        in _activeTab == _PickerTab.myFoods
                            ? myFoods
                            : libraryFoods)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _PickerFoodCard(
                          food: food,
                          prefs: prefs,
                          onTap: () => unawaited(_openFoodDetail(food)),
                        ),
                      ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(
                IronSpacing.screenHorizontal,
                12,
                IronSpacing.screenHorizontal,
                14,
              ),
              decoration: const BoxDecoration(
                color: IronColors.card,
                border: Border(
                  top: BorderSide(color: IronColors.borderCard),
                ),
              ),
              child: IronSecondaryDarkButton(
                key: const Key('picker_done_btn'),
                label: 'Volver al diario',
                onPressed: () => context.pop(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PickerTabsBar extends StatelessWidget {
  const _PickerTabsBar({
    required this.activeTab,
    required this.onChanged,
  });

  final _PickerTab activeTab;
  final ValueChanged<_PickerTab> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: const BoxDecoration(
        color: IronColors.tintOlive,
        borderRadius: BorderRadius.all(Radius.circular(15)),
      ),
      child: Row(
        children: <Widget>[
          _PickerTabButton(
            label: 'Mis Alimentos',
            isActive: activeTab == _PickerTab.myFoods,
            onTap: () => onChanged(_PickerTab.myFoods),
          ),
          const SizedBox(width: 4),
          _PickerTabButton(
            label: 'Mis Recetas',
            isActive: activeTab == _PickerTab.myRecipes,
            onTap: () => onChanged(_PickerTab.myRecipes),
          ),
          const SizedBox(width: 4),
          _PickerTabButton(
            label: 'Biblioteca',
            isActive: activeTab == _PickerTab.library,
            onTap: () => onChanged(_PickerTab.library),
          ),
        ],
      ),
    );
  }
}

class _PickerTabButton extends StatelessWidget {
  const _PickerTabButton({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: IronMotion.controlTransition,
          curve: IronMotion.masterCurve,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 9),
          decoration: BoxDecoration(
            color: isActive ? IronColors.hero : IronColors.transparent,
            borderRadius: const BorderRadius.all(Radius.circular(11)),
          ),
          alignment: Alignment.center,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              maxLines: 1,
              style: IronTypography.labelCompact.copyWith(
                fontSize: 12,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w600,
                color: isActive
                    ? IronColors.accentLime
                    : IronColors.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PickerFoodCard extends StatelessWidget {
  const _PickerFoodCard({
    required this.food,
    required this.prefs,
    required this.onTap,
  });

  final Food food;
  final UserPreferencesEntity prefs;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final servingQty = food.defaultServingG > 0
        ? food.defaultServingG
        : food.baseAmountG;
    final preview = FoodScalingEngine.scaleByAmount(food, servingQty);
    final qtyText = NutritionDisplayFormatter.formatFoodQuantity(
      servingQty,
      food.servingLabel,
      prefs,
    );

    return _PickerCatalogCardShell(
      title: food.name,
      badgeText: food.brand,
      isLavenderBadge: false,
      subtitle: 'Ración habitual: $qtyText',
      energyText: NutritionDisplayFormatter.formatEnergy(preview.kcal, prefs),
      proteinG: preview.proteinG,
      carbsG: preview.carbsG,
      fatsG: preview.fatsG,
      prefs: prefs,
      onTap: onTap,
    );
  }
}

class _PickerRecipeCard extends StatelessWidget {
  const _PickerRecipeCard({
    required this.recipe,
    required this.prefs,
    required this.onTap,
  });

  final Recipe recipe;
  final UserPreferencesEntity prefs;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final breakdown = RecipeNutritionAggregator.aggregate(recipe);
    final perServing = breakdown.perServing;
    final ingCount = recipe.ingredients.length;
    final previewText = recipe.ingredients
        .map(
          (RecipeIngredient ing) =>
              '${ing.foodName} ${NutritionDisplayFormatter.formatFoodQuantity(ing.amountG, ing.food?.servingLabel ?? ServingLabel.g, prefs)}',
        )
        .join(' · ');

    return _PickerCatalogCardShell(
      title: recipe.name,
      badgeText: '$ingCount ${ingCount == 1 ? 'ingrediente' : 'ingredientes'}',
      isLavenderBadge: true,
      subtitle: previewText.isEmpty ? 'Sin ingredientes' : previewText,
      energyText:
          NutritionDisplayFormatter.formatEnergy(perServing.kcal, prefs),
      proteinG: perServing.proteinG,
      carbsG: perServing.carbsG,
      fatsG: perServing.fatsG,
      prefs: prefs,
      onTap: onTap,
    );
  }
}

class _PickerCatalogCardShell extends StatelessWidget {
  const _PickerCatalogCardShell({
    required this.title,
    required this.badgeText,
    required this.isLavenderBadge,
    required this.subtitle,
    required this.energyText,
    required this.proteinG,
    required this.carbsG,
    required this.fatsG,
    required this.prefs,
    required this.onTap,
  });

  final String title;
  final String? badgeText;
  final bool isLavenderBadge;
  final String subtitle;
  final String energyText;
  final double proteinG;
  final double carbsG;
  final double fatsG;
  final UserPreferencesEntity prefs;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pText = NutritionDisplayFormatter.formatMacroGrams(proteinG, prefs);
    final cText = NutritionDisplayFormatter.formatMacroGrams(carbsG, prefs);
    final gText = NutritionDisplayFormatter.formatMacroGrams(fatsG, prefs);

    return IronSurfaceCard(
      radius: IronRadii.cardSmall,
      padding: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 6,
                      runSpacing: 4,
                      children: <Widget>[
                        Text(
                          title,
                          style: IronTypography.labelCompact.copyWith(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (badgeText != null && badgeText!.trim().isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: isLavenderBadge
                                  ? IronColors.tintLavender
                                  : IronColors.tintOlive,
                              borderRadius: const BorderRadius.all(
                                Radius.circular(6),
                              ),
                            ),
                            child: Text(
                              badgeText!,
                              style: IronTypography.labelCompact.copyWith(
                                fontSize: 10.5,
                                color: isLavenderBadge
                                    ? IronColors.accentLavender
                                    : IronColors.accentOlive,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: IronTypography.bodySecondary.tabular.copyWith(
                        fontSize: 11.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 10,
                      runSpacing: 2,
                      children: <Widget>[
                        Text(
                          energyText,
                          style: IronTypography.labelCompact.tabular.copyWith(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'P $pText',
                          style: IronTypography.labelCompact.tabular.copyWith(
                            fontSize: 11.5,
                            color: IronColors.bodyChipText,
                          ),
                        ),
                        Text(
                          'C $cText',
                          style: IronTypography.labelCompact.tabular.copyWith(
                            fontSize: 11.5,
                            color: IronColors.bodyChipText,
                          ),
                        ),
                        Text(
                          'G $gText',
                          style: IronTypography.labelCompact.tabular.copyWith(
                            fontSize: 11.5,
                            color: IronColors.bodyChipText,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Container(
                width: 38,
                height: 38,
                decoration: const BoxDecoration(
                  color: IronColors.tintOlive,
                  borderRadius: BorderRadius.all(Radius.circular(12)),
                ),
                child: const Icon(
                  Icons.add_rounded,
                  size: 20,
                  color: IronColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyPickerCard extends StatelessWidget {
  const _EmptyPickerCard({
    required this.isRecipeTab,
    required this.onCreateFood,
    required this.onCreateRecipe,
  });

  final bool isRecipeTab;
  final VoidCallback onCreateFood;
  final VoidCallback onCreateRecipe;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      decoration: BoxDecoration(
        color: IronColors.card,
        borderRadius: const BorderRadius.all(Radius.circular(18)),
        border: Border.all(color: IronColors.borderChipOlive),
      ),
      child: Column(
        children: <Widget>[
          const Text(
            'No encontramos coincidencias en esta pestaña.',
            textAlign: TextAlign.center,
            style: IronTypography.bodySecondary,
          ),
          const SizedBox(height: 12),
          Material(
            color: IronColors.accentLime,
            borderRadius: const BorderRadius.all(Radius.circular(12)),
            child: InkWell(
              borderRadius: const BorderRadius.all(Radius.circular(12)),
              onTap: isRecipeTab ? onCreateRecipe : onCreateFood,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 9,
                ),
                child: Text(
                  isRecipeTab
                      ? '+ Crear receta nueva'
                      : '+ Crear alimento nuevo',
                  style: IronTypography.labelCompact.copyWith(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: IronColors.hero,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
