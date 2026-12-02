import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:iron_mobile/core/database/app_database.dart';
import 'package:iron_mobile/core/design_system/design_system.dart';
import 'package:iron_mobile/core/errors/error_message.dart';
import 'package:iron_mobile/core/providers/core_providers.dart';
import 'package:iron_mobile/features/nutrition/data/diary_repository.dart';
import 'package:iron_mobile/features/nutrition/data/nutrition_providers.dart';
import 'package:iron_mobile/features/nutrition/domain/entities/nutrition_entities.dart';
import 'package:iron_mobile/features/nutrition/domain/usecases/energy_auto_calculator.dart';
import 'package:iron_mobile/features/nutrition/domain/usecases/food_scaling_engine.dart';
import 'package:iron_mobile/features/nutrition/domain/usecases/recipe_nutrition_aggregator.dart';
import 'package:iron_mobile/features/nutrition/presentation/shared/nutrition_display_formatter.dart';
import 'package:iron_mobile/features/nutrition/presentation/shared/nutrition_route_args.dart';
import 'package:iron_mobile/features/nutrition/presentation/shared/nutrition_subview_topbar.dart';
import 'package:iron_mobile/features/users/domain/entities/user_entities.dart';
import 'package:iron_mobile/features/users/domain/usecases/unit_converter.dart';
import 'package:iron_mobile/features/users/domain/usecases/user_preferences_defaults.dart';

/// Full-screen Food/Recipe Detail & Live Scaling (`×factor`) view matching Vista 3
/// of `nutricion.html`. Supports adding, editing, and deleting diary entries offline.
class FoodDetailScreen extends ConsumerStatefulWidget {
  const FoodDetailScreen({
    required this.args,
    super.key,
  });

  final FoodDetailArgs args;

  @override
  ConsumerState<FoodDetailScreen> createState() => _FoodDetailScreenState();
}

class _FoodDetailScreenState extends ConsumerState<FoodDetailScreen> {
  final TextEditingController _qtyController = TextEditingController();

  Food? _loadedFood;
  Recipe? _loadedRecipe;
  bool _initializedAmount = false;
  bool _loadingSource = false;
  bool _submitting = false;
  String? _qtyError;

  double _currentDisplayQty = 100.0;
  double _currentFactor = 1.0;

  @override
  void initState() {
    super.initState();
    _initSource();
  }

  void _initSource() {
    switch (widget.args.mode) {
      case FoodDetailMode.addFood:
        _loadedFood = widget.args.food;
        break;
      case FoodDetailMode.addRecipe:
        _loadedRecipe = widget.args.recipe;
        break;
      case FoodDetailMode.editEntry:
        _loadingSource = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          unawaited(_loadEntrySource());
        });
        break;
    }
  }

  Future<void> _loadEntrySource() async {
    final user = ref.read(primaryUserStreamProvider).valueOrNull;
    final entry = widget.args.entry;
    if (!mounted || user == null || entry == null) {
      return;
    }

    Food? food;
    Recipe? recipe;
    if (entry.foodId != null) {
      food = await ref
          .read(foodsRepositoryProvider)
          .getFoodById(user.id, entry.foodId!);
    } else if (entry.recipeId != null) {
      recipe = await ref
          .read(recipesRepositoryProvider)
          .getRecipeById(user.id, entry.recipeId!);
    }

    if (!mounted) {
      return;
    }

    setState(() {
      _loadedFood = food ??
          (entry.isRecipeEntry
              ? null
              : _synthesizeFallbackFoodFromEntry(entry));
      _loadedRecipe = recipe;
      _loadingSource = false;
    });
  }

  Food _synthesizeFallbackFoodFromEntry(DiaryEntry entry) {
    final baseG = entry.quantityG > 0 ? entry.quantityG : 100.0;
    return Food(
      id: entry.foodId ?? entry.id,
      ownerUserId: entry.userId,
      name: entry.itemNameSnapshot,
      source: FoodSource.user,
      baseAmountG: baseG,
      defaultServingG: baseG,
      servingLabel: ServingLabel.g,
      kcal: entry.kcal,
      proteinG: entry.proteinG,
      carbsG: entry.carbsG,
      fatsG: entry.fatsG,
      micronutrients: entry.micronutrients,
      version: 1,
      createdAtMs: entry.createdAtMs,
      updatedAtMs: entry.updatedAtMs,
    );
  }

  void _ensureInitialQtySynced(UserPreferencesEntity prefs) {
    if (_initializedAmount) {
      return;
    }
    if (_loadedRecipe != null) {
      final breakdown = RecipeNutritionAggregator.aggregate(_loadedRecipe!);
      final entry = widget.args.entry;
      final initialServings = entry != null
          ? RecipeNutritionAggregator.resolveRecipeEntryFactor(
              breakdown,
              quantityG: entry.quantityG,
              servingsCount: entry.servingsCount,
            )
          : 1.0;
      _currentDisplayQty = initialServings;
      _currentFactor = initialServings;
      _qtyController.text = NutritionDisplayFormatter.formatDecimalCompact(
        initialServings,
        prefs,
        maxDecimals: 2,
      );
      _initializedAmount = true;
      return;
    }

    final food = _loadedFood;
    if (food != null) {
      final entry = widget.args.entry;
      final siAmount = entry != null
          ? entry.quantityG
          : (food.defaultServingG > 0 ? food.defaultServingG : food.baseAmountG);
      final displayQty = NutritionDisplayFormatter.toDisplayQuantity(
        siAmount,
        food.servingLabel,
        prefs,
      );
      _currentDisplayQty = displayQty;
      _currentFactor = food.baseAmountG > 0 ? siAmount / food.baseAmountG : 1.0;
      _qtyController.text = NutritionDisplayFormatter.formatDecimalCompact(
        displayQty,
        prefs,
        maxDecimals: 1,
      );
      _initializedAmount = true;
    }
  }

  @override
  void dispose() {
    _qtyController.dispose();
    super.dispose();
  }

  void _setDisplayQty(
    double nextDisplayQty,
    UserPreferencesEntity prefs,
  ) {
    final safe = nextDisplayQty < 0 ? 0.0 : nextDisplayQty;
    setState(() {
      _qtyError = null;
      _currentDisplayQty = safe;
      if (_loadedRecipe != null) {
        _currentFactor = safe;
      } else if (_loadedFood != null && _loadedFood!.baseAmountG > 0) {
        final si = NutritionDisplayFormatter.fromDisplayQuantity(
          safe,
          _loadedFood!.servingLabel,
          prefs,
        );
        _currentFactor = si / _loadedFood!.baseAmountG;
      }
      _qtyController.text = NutritionDisplayFormatter.formatDecimalCompact(
        safe,
        prefs,
        maxDecimals: _loadedRecipe != null ? 2 : 1,
      );
    });
  }

  void _applyMultiplierFactor(double factor, UserPreferencesEntity prefs) {
    if (_loadedRecipe != null) {
      _setDisplayQty(factor, prefs);
      return;
    }
    final food = _loadedFood;
    if (food == null) {
      return;
    }
    final scaled = FoodScalingEngine.scaleByFactor(food, factor);
    final display = NutritionDisplayFormatter.toDisplayQuantity(
      scaled.quantityG,
      food.servingLabel,
      prefs,
    );
    setState(() {
      _qtyError = null;
      _currentFactor = factor;
      _currentDisplayQty = display;
      _qtyController.text = NutritionDisplayFormatter.formatDecimalCompact(
        display,
        prefs,
        maxDecimals: 1,
      );
    });
  }

  void _onQtyInputChanged(String raw, UserPreferencesEntity prefs) {
    final parsed = NutritionDisplayFormatter.parseFlexibleDouble(raw);
    final safe = (parsed == null || parsed < 0) ? 0.0 : parsed;
    setState(() {
      _qtyError = null;
      _currentDisplayQty = safe;
      if (_loadedRecipe != null) {
        _currentFactor = safe;
      } else if (_loadedFood != null && _loadedFood!.baseAmountG > 0) {
        final si = NutritionDisplayFormatter.fromDisplayQuantity(
          safe,
          _loadedFood!.servingLabel,
          prefs,
        );
        _currentFactor = si / _loadedFood!.baseAmountG;
      }
    });
  }

  double _stepAmount(UserPreferencesEntity prefs) {
    if (_loadedRecipe != null) {
      return 0.5;
    }
    final food = _loadedFood;
    if (food == null) {
      return 10;
    }
    if (food.servingLabel == ServingLabel.g && prefs.foodUnit == FoodUnit.oz) {
      return _currentDisplayQty <= 1.5 ? 0.25 : 0.5;
    }
    if (food.servingLabel == ServingLabel.ml &&
        prefs.waterUnit == WaterUnit.flOz) {
      return _currentDisplayQty <= 2 ? 0.5 : 1.0;
    }
    if (food.servingLabel == ServingLabel.g ||
        food.servingLabel == ServingLabel.ml) {
      return _currentDisplayQty <= 25 ? 5 : 10;
    }
    return 0.5;
  }

  List<double> _presetDisplayValues(UserPreferencesEntity prefs) {
    if (_loadedRecipe != null) {
      return const <double>[0.5, 1, 1.5, 2, 3];
    }
    final food = _loadedFood!;
    if (food.servingLabel == ServingLabel.g) {
      if (prefs.foodUnit == FoodUnit.oz) {
        return const <double>[1, 2, 3.5, 5, 8];
      }
      return _mergePresets(
        const <double>[50, 100, 150, 200, 250],
        food.defaultServingG,
      );
    }
    if (food.servingLabel == ServingLabel.ml) {
      if (prefs.waterUnit == WaterUnit.flOz) {
        return const <double>[2, 4, 6, 8, 12];
      }
      return _mergePresets(
        const <double>[50, 100, 150, 200, 250],
        food.defaultServingG,
      );
    }
    return _mergePresets(
      const <double>[0.5, 1, 1.5, 2, 3],
      food.defaultServingG,
    );
  }

  List<double> _mergePresets(List<double> base, double defaultVal) {
    if (defaultVal <= 0 || base.any((double v) => (v - defaultVal).abs() < 0.01)) {
      return base;
    }
    final merged = <double>[defaultVal, ...base.take(4)]..sort();
    return merged;
  }

  NutritionTotals _computeLiveTotals(UserPreferencesEntity prefs) {
    if (_loadedRecipe != null) {
      final breakdown = RecipeNutritionAggregator.aggregate(_loadedRecipe!);
      final servings = _currentDisplayQty;
      return NutritionTotals(
        quantityG:
            UnitConverter.roundTo(breakdown.weightPerServingG * servings, 3),
        scaleFactor: servings,
        kcal: UnitConverter.roundTo(breakdown.perServing.kcal * servings, 2),
        proteinG: UnitConverter.roundTo(
          breakdown.perServing.proteinG * servings,
          3,
        ),
        carbsG:
            UnitConverter.roundTo(breakdown.perServing.carbsG * servings, 3),
        fatsG: UnitConverter.roundTo(breakdown.perServing.fatsG * servings, 3),
        micronutrients: FoodScalingEngine.scaleMicronutrients(
          breakdown.perServing.micronutrients,
          servings,
        ),
      );
    }
    final food = _loadedFood;
    if (food == null) {
      return const NutritionTotals.zero();
    }
    final siAmount = NutritionDisplayFormatter.fromDisplayQuantity(
      _currentDisplayQty,
      food.servingLabel,
      prefs,
    );
    return FoodScalingEngine.scaleByAmount(food, siAmount);
  }

  Future<void> _confirmAction(
    String userId,
    UserPreferencesEntity prefs,
    NutritionTotals liveTotals,
  ) async {
    final parsed = NutritionDisplayFormatter.parseFlexibleDouble(
      _qtyController.text,
    );
    if (parsed == null || parsed <= 0) {
      setState(() => _qtyError = 'Introduce una cantidad mayor que 0.');
      return;
    }
    setState(() {
      _qtyError = null;
      _submitting = true;
    });

    try {
      final diaryRepo = ref.read(diaryRepositoryProvider);
      if (widget.args.mode == FoodDetailMode.editEntry) {
        final entry = widget.args.entry!;
        await diaryRepo.updateEntry(
          userId,
          entry.id,
          UpdateDiaryEntryInput(
            quantityG: liveTotals.quantityG,
            servingsCount: entry.isRecipeEntry ? parsed : null,
          ),
        );
        if (mounted) {
          showIronToast(context, '${entry.itemNameSnapshot} actualizado');
          context.pop(true);
        }
      } else if (widget.args.mode == FoodDetailMode.addRecipe) {
        final recipe = _loadedRecipe!;
        await diaryRepo.logRecipeEntry(
          userId,
          LogDiaryRecipeInput(
            diaryDateIso: widget.args.diaryDateIso!,
            mealSlotId: widget.args.mealSlotId!,
            recipeId: recipe.id,
            servingsCount: parsed,
            quantityG: liveTotals.quantityG,
          ),
        );
        if (mounted) {
          final eText = NutritionDisplayFormatter.formatEnergy(
            liveTotals.kcal,
            prefs,
          );
          showIronToast(
            context,
            'Añadido a ${widget.args.mealSlotName} (+$eText)',
          );
          context.pop(true);
        }
      } else {
        final food = _loadedFood!;
        final siQty = NutritionDisplayFormatter.fromDisplayQuantity(
          parsed,
          food.servingLabel,
          prefs,
        );
        await diaryRepo.logFoodEntry(
          userId,
          LogDiaryFoodInput(
            diaryDateIso: widget.args.diaryDateIso!,
            mealSlotId: widget.args.mealSlotId!,
            foodId: food.id,
            quantityG: siQty,
          ),
        );
        if (mounted) {
          final eText = NutritionDisplayFormatter.formatEnergy(
            liveTotals.kcal,
            prefs,
          );
          showIronToast(
            context,
            'Añadido a ${widget.args.mealSlotName} (+$eText)',
          );
          context.pop(true);
        }
      }
    } catch (err) {
      if (mounted) {
        setState(() {
          _submitting = false;
          _qtyError = describeUiError(err);
        });
      }
    }
  }

  Future<void> _deleteEntry(String userId) async {
    final entry = widget.args.entry;
    if (entry == null) {
      return;
    }
    setState(() => _submitting = true);
    try {
      await ref.read(diaryRepositoryProvider).deleteEntry(userId, entry.id);
      if (mounted) {
        showIronToast(context, 'Eliminado: ${entry.itemNameSnapshot}');
        context.pop(true);
      }
    } catch (err) {
      if (mounted) {
        setState(() => _submitting = false);
        showIronToast(context, describeUiError(err));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final primaryUser = ref.watch(primaryUserStreamProvider).valueOrNull;
    if (primaryUser == null || _loadingSource) {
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
    _ensureInitialQtySynced(prefs);

    if (_loadedFood == null && _loadedRecipe == null) {
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const Text(
                  'No se pudo cargar este producto.',
                  style: IronTypography.bodySecondary,
                ),
                const SizedBox(height: 12),
                IronOutlineButton(
                  label: 'Volver',
                  onPressed: () => context.pop(),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final isEdit = widget.args.mode == FoodDetailMode.editEntry;
    final isRecipe = _loadedRecipe != null;
    final liveTotals = _computeLiveTotals(prefs);

    final chipText = isRecipe
        ? 'Mi receta'
        : (_loadedFood!.brand?.trim().isNotEmpty == true
            ? _loadedFood!.brand!
            : 'Alimento');
    final displayUnit = isRecipe
        ? ((_currentDisplayQty - 1.0).abs() < 0.001 ? 'ración' : 'raciones')
        : NutritionDisplayFormatter.displayUnitForServing(
            _loadedFood!.servingLabel,
            prefs,
          );
    final baseHint = isRecipe
        ? 'Base: 1 ración (${NutritionDisplayFormatter.formatFoodQuantity(RecipeNutritionAggregator.aggregate(_loadedRecipe!).weightPerServingG, ServingLabel.g, prefs)})'
        : 'Base: ${NutritionDisplayFormatter.formatFoodQuantity(_loadedFood!.baseAmountG, _loadedFood!.servingLabel, prefs)}';
    final titleName = isRecipe ? _loadedRecipe!.name : _loadedFood!.name;
    final recipeIngPreview = isRecipe
        ? _loadedRecipe!.ingredients
            .map(
              (RecipeIngredient ing) =>
                  '${ing.foodName} ${NutritionDisplayFormatter.formatFoodQuantity(ing.amountG, ing.food?.servingLabel ?? ServingLabel.g, prefs)}',
            )
            .join(' · ')
        : null;

    final currentQtyBadge =
        '${NutritionDisplayFormatter.formatDecimalCompact(_currentDisplayQty, prefs, maxDecimals: isRecipe ? 2 : 1)} $displayUnit';

    final kcalFromP = liveTotals.proteinG * EnergyAutoCalculator.kcalPerGramProtein;
    final kcalFromC = liveTotals.carbsG * EnergyAutoCalculator.kcalPerGramCarbs;
    final kcalFromF = liveTotals.fatsG * EnergyAutoCalculator.kcalPerGramFats;
    final totalMacroKcal = kcalFromP + kcalFromC + kcalFromF;
    final pctP =
        totalMacroKcal > 0 ? ((kcalFromP / totalMacroKcal) * 100).round() : 0;
    final pctC =
        totalMacroKcal > 0 ? ((kcalFromC / totalMacroKcal) * 100).round() : 0;
    final pctF = totalMacroKcal > 0 ? (100 - pctP - pctC).clamp(0, 100) : 0;

    final factorLabel =
        '×${NutritionDisplayFormatter.formatDecimalCompact(_currentFactor, prefs, maxDecimals: 2)} base';
    final presets = _presetDisplayValues(prefs);

    final energyFormatted = NutritionDisplayFormatter.formatEnergy(
      liveTotals.kcal,
      prefs,
    );

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            IronSpacing.screenHorizontal,
            10,
            IronSpacing.screenHorizontal,
            28,
          ),
          children: <Widget>[
            NutritionSubviewTopbar(
              title: isEdit ? 'Editar cantidad' : 'Detalle del producto',
              subtitle: isEdit
                  ? 'En ${widget.args.mealSlotName}'
                  : 'Añadir a ${widget.args.mealSlotName}',
              onBack: () => context.pop(),
            ),
            const SizedBox(height: 14),
            IronHeroCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: const BoxDecoration(
                            color: IronColors.heroSub,
                            borderRadius: IronRadii.pillBorder,
                          ),
                          child: Text(
                            chipText,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: IronTypography.labelCompact.copyWith(
                              fontSize: 11,
                              color: IronColors.accentLime,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          baseHint,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: IronTypography.bodySecondary.tabular.copyWith(
                            fontSize: 11,
                            color: IronColors.textDarkMuted,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    titleName,
                    style: IronTypography.heroCardTitle.copyWith(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: IronColors.card,
                    ),
                  ),
                  if (recipeIngPreview != null &&
                      recipeIngPreview.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 5),
                    Text(
                      recipeIngPreview,
                      style: IronTypography.bodySecondary.tabular.copyWith(
                        fontSize: 12,
                        color: IronColors.textDarkMuted,
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: <Widget>[
                      Expanded(
                        child: Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 5,
                          children: <Widget>[
                            Text(
                              NutritionDisplayFormatter.formatEnergyNumber(
                                liveTotals.kcal,
                                prefs,
                              ),
                              style: IronTypography.displayHeroMetric.tabular
                                  .copyWith(fontSize: 36),
                            ),
                            Text(
                              NutritionDisplayFormatter.energyUnitLabel(prefs),
                              style: IronTypography.labelCompact.copyWith(
                                fontSize: 14,
                                color: IronColors.textDarkMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: const BoxDecoration(
                          color: IronColors.heroSub,
                          borderRadius: BorderRadius.all(Radius.circular(9)),
                        ),
                        child: Text(
                          currentQtyBadge,
                          style: IronTypography.labelCompact.tabular.copyWith(
                            fontSize: 12,
                            color: IronColors.card,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _MacroSplitBar(pctP: pctP, pctC: pctC, pctF: pctF),
                  const SizedBox(height: 14),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: _DetailMacroBox(
                          dotColor: IronColors.macroProteinDot,
                          label: 'Proteínas',
                          grams: liveTotals.proteinG,
                          pct: pctP,
                          prefs: prefs,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _DetailMacroBox(
                          dotColor: IronColors.macroCarbs,
                          label: 'Carbos',
                          grams: liveTotals.carbsG,
                          pct: pctC,
                          prefs: prefs,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _DetailMacroBox(
                          dotColor: IronColors.macroFats,
                          label: 'Grasas',
                          grams: liveTotals.fatsG,
                          pct: pctF,
                          prefs: prefs,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            IronSurfaceCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      const Flexible(
                        child: Text(
                          'Cantidad deseada',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: IronTypography.cardTitle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: const BoxDecoration(
                          color: IronColors.tintOlive,
                          borderRadius: IronRadii.pillBorder,
                        ),
                        child: Text(
                          factorLabel,
                          style: IronTypography.labelCompact.tabular.copyWith(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: IronColors.accentOlive,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: <Widget>[
                      _QtyStepperButton(
                        key: const Key('detail_qty_minus_btn'),
                        icon: Icons.remove_rounded,
                        tooltip: 'Reducir cantidad',
                        onTap: () {
                          final step = _stepAmount(prefs);
                          final minVal = step >= 5 ? 5.0 : 0.25;
                          final next = (_currentDisplayQty - step)
                              .clamp(minVal, 100000.0);
                          _setDisplayQty(next, prefs);
                        },
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Container(
                          height: 48,
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          decoration: BoxDecoration(
                            color: IronColors.canvas,
                            borderRadius: IronRadii.inputBorder,
                            border: Border.all(
                              color: _qtyError != null
                                  ? IronColors.formError
                                  : IronColors.borderCard,
                              width: 1.5,
                            ),
                          ),
                          child: Row(
                            children: <Widget>[
                              Expanded(
                                child: TextField(
                                  key: const Key('detail_qty_input'),
                                  controller: _qtyController,
                                  textAlign: TextAlign.center,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                                  onChanged: (String v) =>
                                      _onQtyInputChanged(v, prefs),
                                  style: IronTypography.heroCardTitle.tabular
                                      .copyWith(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                    color: IronColors.textPrimary,
                                  ),
                                  decoration: const InputDecoration(
                                    border: InputBorder.none,
                                    enabledBorder: InputBorder.none,
                                    focusedBorder: InputBorder.none,
                                    filled: false,
                                    isDense: true,
                                    contentPadding: EdgeInsets.zero,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                displayUnit,
                                style: IronTypography.labelCompact.copyWith(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: IronColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      _QtyStepperButton(
                        key: const Key('detail_qty_plus_btn'),
                        icon: Icons.add_rounded,
                        tooltip: 'Aumentar cantidad',
                        onTap: () {
                          final step = _stepAmount(prefs);
                          _setDisplayQty(_currentDisplayQty + step, prefs);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 7,
                    runSpacing: 7,
                    children: <Widget>[
                      for (final val in presets)
                        _DetailChip(
                          label:
                              '${NutritionDisplayFormatter.formatDecimalCompact(val, prefs)} $displayUnit',
                          isActive: (_currentDisplayQty - val).abs() < 0.05,
                          onTap: () => _setDisplayQty(val, prefs),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 7,
                    runSpacing: 7,
                    children: <Widget>[
                      for (final factor in const <double>[0.5, 1.0, 1.5, 2.0])
                        _DetailChip(
                          key: Key('detail_factor_$factor'),
                          label:
                              '×${NutritionDisplayFormatter.formatDecimalCompact(factor, prefs)}',
                          isActive: (_currentFactor - factor).abs() < 0.02,
                          onTap: () => _applyMultiplierFactor(factor, prefs),
                        ),
                    ],
                  ),
                  if (_qtyError != null) ...<Widget>[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 9,
                      ),
                      decoration: const BoxDecoration(
                        color: IronColors.dangerBg,
                        borderRadius: BorderRadius.all(Radius.circular(11)),
                      ),
                      child: Text(
                        _qtyError!,
                        style: IronTypography.labelCompact.copyWith(
                          color: IronColors.danger,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),
            IronSurfaceCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      const Flexible(
                        child: Text(
                          'Información nutricional',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: IronTypography.cardTitle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: const BoxDecoration(
                          color: IronColors.canvas,
                          borderRadius: IronRadii.pillBorder,
                        ),
                        child: Text(
                          'Para $currentQtyBadge',
                          style: IronTypography.labelCompact.tabular.copyWith(
                            fontSize: 10.5,
                            color: IronColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _NutritionTable(totals: liveTotals, prefs: prefs),
                ],
              ),
            ),
            const SizedBox(height: 16),
            IronPrimaryCtaButton(
              key: const Key('detail_confirm_btn'),
              label: isEdit
                  ? 'Guardar cambios ($energyFormatted)'
                  : 'Añadir a ${widget.args.mealSlotName} ($energyFormatted)',
              leadingIcon: Icons.check_rounded,
              isLoading: _submitting,
              onPressed: _submitting
                  ? null
                  : () => unawaited(_confirmAction(userId, prefs, liveTotals)),
            ),
            if (isEdit) ...<Widget>[
              const SizedBox(height: 10),
              IronDangerSoftButton(
                key: const Key('detail_delete_btn'),
                label: 'Eliminar de ${widget.args.mealSlotName}',
                icon: Icons.delete_outline_rounded,
                onPressed:
                    _submitting ? null : () => unawaited(_deleteEntry(userId)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MacroSplitBar extends StatelessWidget {
  const _MacroSplitBar({
    required this.pctP,
    required this.pctC,
    required this.pctF,
  });

  final int pctP;
  final int pctC;
  final int pctF;

  @override
  Widget build(BuildContext context) {
    final total = pctP + pctC + pctF;
    return ClipRRect(
      borderRadius: IronRadii.pillBorder,
      child: Container(
        height: 6,
        color: IronColors.trackDark,
        child: total <= 0
            ? const SizedBox.shrink()
            : Row(
                children: <Widget>[
                  if (pctP > 0)
                    Expanded(
                      flex: pctP,
                      child: Container(color: IronColors.macroProteinBar),
                    ),
                  if (pctC > 0)
                    Expanded(
                      flex: pctC,
                      child: Container(color: IronColors.macroCarbs),
                    ),
                  if (pctF > 0)
                    Expanded(
                      flex: pctF,
                      child: Container(color: IronColors.macroFats),
                    ),
                ],
              ),
      ),
    );
  }
}

class _DetailMacroBox extends StatelessWidget {
  const _DetailMacroBox({
    required this.dotColor,
    required this.label,
    required this.grams,
    required this.pct,
    required this.prefs,
  });

  final Color dotColor;
  final String label;
  final double grams;
  final int pct;
  final UserPreferencesEntity prefs;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 9),
      decoration: const BoxDecoration(
        color: IronColors.heroSub,
        borderRadius: BorderRadius.all(Radius.circular(14)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: IronTypography.bodySecondary.copyWith(
                    fontSize: 11,
                    color: IronColors.textDarkMuted,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              NutritionDisplayFormatter.formatMacroGrams(
                grams,
                prefs,
                maxDecimals: 1,
              ),
              style: IronTypography.cardTitle.tabular.copyWith(
                fontSize: 15.5,
                fontWeight: FontWeight.w800,
                color: IronColors.card,
              ),
            ),
          ),
          const SizedBox(height: 1),
          Text(
            '$pct%',
            style: IronTypography.labelCompact.tabular.copyWith(
              fontSize: 10.5,
              color: IronColors.textDarkMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _QtyStepperButton extends StatelessWidget {
  const _QtyStepperButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    super.key,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: IronColors.tintOlive,
      borderRadius: IronRadii.inputBorder,
      child: InkWell(
        borderRadius: IronRadii.inputBorder,
        onTap: onTap,
        child: Tooltip(
          message: tooltip,
          child: SizedBox(
            width: 46,
            height: 48,
            child: Icon(icon, size: 20, color: IronColors.textPrimary),
          ),
        ),
      ),
    );
  }
}

class _DetailChip extends StatelessWidget {
  const _DetailChip({
    required this.label,
    required this.isActive,
    required this.onTap,
    super.key,
  });

  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isActive ? IronColors.hero : IronColors.canvas,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.all(Radius.circular(10)),
        side: BorderSide(
          color: isActive ? IronColors.hero : IronColors.borderCard,
        ),
      ),
      child: InkWell(
        borderRadius: const BorderRadius.all(Radius.circular(10)),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
          child: Text(
            label,
            style: IronTypography.labelCompact.tabular.copyWith(
              fontSize: 12,
              color: isActive ? IronColors.accentLime : IronColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _NutritionTable extends StatelessWidget {
  const _NutritionTable({
    required this.totals,
    required this.prefs,
  });

  final NutritionTotals totals;
  final UserPreferencesEntity prefs;

  @override
  Widget build(BuildContext context) {
    final ex = totals.micronutrients;
    final rows = <({String label, String value, Color? dot, bool isSub})>[
      (
        label: 'Valor energético',
        value: NutritionDisplayFormatter.formatEnergy(totals.kcal, prefs),
        dot: null,
        isSub: false,
      ),
      (
        label: 'Proteínas',
        value: NutritionDisplayFormatter.formatMacroGrams(
          totals.proteinG,
          prefs,
          maxDecimals: 1,
        ),
        dot: IronColors.macroProteinDot,
        isSub: false,
      ),
      (
        label: 'Carbohidratos',
        value: NutritionDisplayFormatter.formatMacroGrams(
          totals.carbsG,
          prefs,
          maxDecimals: 1,
        ),
        dot: IronColors.macroCarbs,
        isSub: false,
      ),
      if (ex.sugarsG != null)
        (
          label: 'de los cuales azúcares',
          value: NutritionDisplayFormatter.formatMacroGrams(
            ex.sugarsG!,
            prefs,
            maxDecimals: 1,
          ),
          dot: null,
          isSub: true,
        ),
      if (ex.fiberG != null)
        (
          label: 'Fibra alimentaria',
          value: NutritionDisplayFormatter.formatMacroGrams(
            ex.fiberG!,
            prefs,
            maxDecimals: 1,
          ),
          dot: null,
          isSub: false,
        ),
      (
        label: 'Grasas totales',
        value: NutritionDisplayFormatter.formatMacroGrams(
          totals.fatsG,
          prefs,
          maxDecimals: 1,
        ),
        dot: IronColors.macroFats,
        isSub: false,
      ),
      if (ex.saturatedFatG != null)
        (
          label: 'Saturadas',
          value: NutritionDisplayFormatter.formatMacroGrams(
            ex.saturatedFatG!,
            prefs,
            maxDecimals: 1,
          ),
          dot: null,
          isSub: true,
        ),
      if (ex.monounsaturatedFatG != null)
        (
          label: 'Monoinsaturadas',
          value: NutritionDisplayFormatter.formatMacroGrams(
            ex.monounsaturatedFatG!,
            prefs,
            maxDecimals: 1,
          ),
          dot: null,
          isSub: true,
        ),
      if (ex.polyunsaturatedFatG != null)
        (
          label: 'Poliinsaturadas',
          value: NutritionDisplayFormatter.formatMacroGrams(
            ex.polyunsaturatedFatG!,
            prefs,
            maxDecimals: 1,
          ),
          dot: null,
          isSub: true,
        ),
      if (ex.transFatG != null)
        (
          label: 'Grasas trans',
          value: NutritionDisplayFormatter.formatMacroGrams(
            ex.transFatG!,
            prefs,
            maxDecimals: 1,
          ),
          dot: null,
          isSub: true,
        ),
      if (ex.saltG != null)
        (
          label: 'Sal',
          value: NutritionDisplayFormatter.formatMacroGrams(
            ex.saltG!,
            prefs,
            maxDecimals: 2,
          ),
          dot: null,
          isSub: false,
        ),
      if (ex.sodiumMg != null)
        (
          label: 'Sodio',
          value:
              '${NutritionDisplayFormatter.formatDecimalCompact(ex.sodiumMg!, prefs, maxDecimals: 0)} mg',
          dot: null,
          isSub: false,
        ),
      if (ex.cholesterolMg != null)
        (
          label: 'Colesterol',
          value:
              '${NutritionDisplayFormatter.formatDecimalCompact(ex.cholesterolMg!, prefs, maxDecimals: 0)} mg',
          dot: null,
          isSub: false,
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (var i = 0; i < rows.length; i++)
          Container(
            padding: EdgeInsets.fromLTRB(
              rows[i].isSub ? 16 : 2,
              rows[i].isSub ? 7 : 9,
              2,
              rows[i].isSub ? 7 : 9,
            ),
            decoration: BoxDecoration(
              border: i == rows.length - 1
                  ? null
                  : const Border(
                      bottom: BorderSide(color: IronColors.dividerSubtle),
                    ),
            ),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Row(
                    children: <Widget>[
                      if (rows[i].dot != null) ...<Widget>[
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: rows[i].dot,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 7),
                      ],
                      Flexible(
                        child: Text(
                          rows[i].label,
                          style: IronTypography.bodySecondary.copyWith(
                            fontSize: rows[i].isSub ? 12 : 13,
                            fontWeight: rows[i].isSub
                                ? FontWeight.w500
                                : FontWeight.w600,
                            color: rows[i].isSub
                                ? IronColors.textSecondary
                                : IronColors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  rows[i].value,
                  style: IronTypography.labelCompact.tabular.copyWith(
                    fontSize: rows[i].isSub ? 12 : 13,
                    fontWeight:
                        rows[i].isSub ? FontWeight.w600 : FontWeight.w700,
                    color: rows[i].isSub
                        ? IronColors.bodyChipText
                        : IronColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        if (!ex.hasAny) ...<Widget>[
          const SizedBox(height: 6),
          Text(
            'Solo macros principales registrados para este alimento.',
            style: IronTypography.bodySecondary.copyWith(fontSize: 11.5),
          ),
        ],
      ],
    );
  }
}
