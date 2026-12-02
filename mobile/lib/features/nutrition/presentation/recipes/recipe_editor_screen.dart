import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:iron_mobile/core/database/app_database.dart';
import 'package:iron_mobile/core/design_system/design_system.dart';
import 'package:iron_mobile/core/errors/error_message.dart';
import 'package:iron_mobile/core/providers/core_providers.dart';
import 'package:iron_mobile/core/router/iron_routes.dart';
import 'package:iron_mobile/features/nutrition/data/food_json_mapper.dart';
import 'package:iron_mobile/features/nutrition/data/nutrition_providers.dart';
import 'package:iron_mobile/features/nutrition/data/recipes_repository.dart';
import 'package:iron_mobile/features/nutrition/domain/entities/nutrition_entities.dart';
import 'package:iron_mobile/features/nutrition/domain/usecases/food_scaling_engine.dart';
import 'package:iron_mobile/features/nutrition/domain/usecases/recipe_nutrition_aggregator.dart';
import 'package:iron_mobile/features/nutrition/presentation/shared/nutrition_display_formatter.dart';
import 'package:iron_mobile/features/nutrition/presentation/shared/nutrition_route_args.dart';
import 'package:iron_mobile/features/nutrition/presentation/shared/nutrition_subview_topbar.dart';
import 'package:iron_mobile/features/users/domain/entities/user_entities.dart';
import 'package:iron_mobile/features/users/domain/usecases/user_preferences_defaults.dart';

final class _SelectedIngredientItem {
  _SelectedIngredientItem({
    this.existingId,
    required this.food,
    required this.amountSi,
  });

  final String? existingId;
  final Food food;
  double amountSi;
}

/// Full-screen Recipe Creator / Editor matching `#view-create-recipe` in
/// `configuracion.html`: name, servings yield, ingredient search + barcode scan,
/// per-ingredient editable quantities, and live total & per-serving macro bar.
class RecipeEditorScreen extends ConsumerStatefulWidget {
  const RecipeEditorScreen({
    required this.args,
    super.key,
  });

  final RecipeEditorArgs args;

  @override
  ConsumerState<RecipeEditorScreen> createState() => _RecipeEditorScreenState();
}

class _RecipeEditorScreenState extends ConsumerState<RecipeEditorScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _servingsController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();
  final Map<String, TextEditingController> _availableQtyControllers =
      <String, TextEditingController>{};
  final Map<int, TextEditingController> _selectedQtyControllers =
      <int, TextEditingController>{};

  final List<_SelectedIngredientItem> _selected = <_SelectedIngredientItem>[];
  double _servingsYield = 1.0;
  String _searchQuery = '';
  bool _hydratedExisting = false;
  bool _submitting = false;
  String? _errorText;

  bool get _isEdit => widget.args.existingRecipe != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.args.existingRecipe;
    if (existing != null) {
      _nameController.text = existing.name;
      _servingsYield = existing.servingsYield > 0 ? existing.servingsYield : 1;
    }
  }

  void _hydrateOnce(UserPreferencesEntity prefs, Map<String, Food> foodsById) {
    if (_hydratedExisting) {
      return;
    }
    _hydratedExisting = true;
    _servingsController.text = NutritionDisplayFormatter.formatDecimalCompact(
      _servingsYield,
      prefs,
    );

    final existing = widget.args.existingRecipe;
    if (existing == null) {
      return;
    }

    for (var i = 0; i < existing.ingredients.length; i++) {
      final ing = existing.ingredients[i];
      final food = ing.food ?? foodsById[ing.foodId];
      if (food == null) {
        continue;
      }
      _selected.add(
        _SelectedIngredientItem(
          existingId: ing.id,
          food: food,
          amountSi: ing.amountG,
        ),
      );
      _selectedQtyControllers[_selected.length - 1] = TextEditingController(
        text: NutritionDisplayFormatter.formatDecimalCompact(
          NutritionDisplayFormatter.toDisplayQuantity(
            ing.amountG,
            food.servingLabel,
            prefs,
          ),
          prefs,
        ),
      );
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _servingsController.dispose();
    _searchController.dispose();
    for (final c in _availableQtyControllers.values) {
      c.dispose();
    }
    for (final c in _selectedQtyControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  TextEditingController _controllerForAvailableFood(
    Food food,
    UserPreferencesEntity prefs,
  ) {
    return _availableQtyControllers.putIfAbsent(food.id, () {
      final defaultSi =
          food.defaultServingG > 0 ? food.defaultServingG : food.baseAmountG;
      final display = NutritionDisplayFormatter.toDisplayQuantity(
        defaultSi,
        food.servingLabel,
        prefs,
      );
      return TextEditingController(
        text: NutritionDisplayFormatter.formatDecimalCompact(display, prefs),
      );
    });
  }

  void _rebuildSelectedQtyControllers(UserPreferencesEntity prefs) {
    for (final c in _selectedQtyControllers.values) {
      c.dispose();
    }
    _selectedQtyControllers.clear();
    for (var i = 0; i < _selected.length; i++) {
      final item = _selected[i];
      final display = NutritionDisplayFormatter.toDisplayQuantity(
        item.amountSi,
        item.food.servingLabel,
        prefs,
      );
      _selectedQtyControllers[i] = TextEditingController(
        text: NutritionDisplayFormatter.formatDecimalCompact(display, prefs),
      );
    }
  }

  void _addIngredient(
    Food food,
    double displayAmount,
    UserPreferencesEntity prefs,
  ) {
    if (displayAmount <= 0) {
      setState(() => _errorText = 'La cantidad del ingrediente debe ser > 0.');
      return;
    }
    final siAmount = NutritionDisplayFormatter.fromDisplayQuantity(
      displayAmount,
      food.servingLabel,
      prefs,
    );
    setState(() {
      _errorText = null;
      _selected.add(
        _SelectedIngredientItem(
          food: food,
          amountSi: siAmount,
        ),
      );
      _rebuildSelectedQtyControllers(prefs);
    });
    showIronToast(context, 'Añadido: ${food.name}');
  }

  void _removeIngredient(int index, UserPreferencesEntity prefs) {
    setState(() {
      _selected.removeAt(index);
      _rebuildSelectedQtyControllers(prefs);
    });
  }

  void _updateSelectedIngredientQty(
    int index,
    String raw,
    UserPreferencesEntity prefs,
  ) {
    final parsed = NutritionDisplayFormatter.parseFlexibleDouble(raw);
    if (parsed == null || parsed <= 0) {
      return;
    }
    final food = _selected[index].food;
    setState(() {
      _selected[index].amountSi =
          NutritionDisplayFormatter.fromDisplayQuantity(
        parsed,
        food.servingLabel,
        prefs,
      );
    });
  }

  void _setServingsYield(double next, UserPreferencesEntity prefs) {
    final clamped = next.clamp(0.5, 100.0);
    setState(() {
      _servingsYield = clamped;
      _servingsController.text =
          NutritionDisplayFormatter.formatDecimalCompact(clamped, prefs);
    });
  }

  Future<void> _scanIngredient(UserPreferencesEntity prefs) async {
    final outcome = await context.push<BarcodeScanOutcome>(
      IronRoutes.nutritionBarcodeScanner,
    );
    if (!mounted || outcome == null) {
      return;
    }

    if (outcome.foundFood != null) {
      final food = outcome.foundFood!;
      final defaultSi =
          food.defaultServingG > 0 ? food.defaultServingG : food.baseAmountG;
      final defaultDisplay = NutritionDisplayFormatter.toDisplayQuantity(
        defaultSi,
        food.servingLabel,
        prefs,
      );
      _addIngredient(food, defaultDisplay, prefs);
      return;
    }

    if (outcome.manualBarcode != null) {
      final created = await context.push<Object?>(
        IronRoutes.nutritionCreateFood,
        extra: CreateEditFoodArgs(initialBarcode: outcome.manualBarcode),
      );
      if (mounted && created is Food) {
        final defaultSi = created.defaultServingG > 0
            ? created.defaultServingG
            : created.baseAmountG;
        final defaultDisplay = NutritionDisplayFormatter.toDisplayQuantity(
          defaultSi,
          created.servingLabel,
          prefs,
        );
        _addIngredient(created, defaultDisplay, prefs);
      }
    }
  }

  Future<void> _saveRecipe(String userId) async {
    final name = _nameController.text.trim();
    if (name.isEmpty || _selected.isEmpty) {
      setState(() {
        _errorText = 'Escribe un nombre y añade al menos un ingrediente.';
      });
      return;
    }
    if (_servingsYield <= 0) {
      setState(() => _errorText = 'El número de raciones debe ser > 0.');
      return;
    }

    setState(() {
      _errorText = null;
      _submitting = true;
    });

    try {
      final repo = ref.read(recipesRepositoryProvider);
      final drafts = <RecipeIngredientDraft>[
        for (var i = 0; i < _selected.length; i++)
          RecipeIngredientDraft(
            id: _selected[i].existingId,
            foodId: _selected[i].food.id,
            amountG: _selected[i].amountSi,
            position: i,
          ),
      ];
      final input = UpsertRecipeInput(
        name: name,
        servingsYield: _servingsYield,
        ingredients: drafts,
      );
      final saved = _isEdit
          ? await repo.updateRecipe(
              userId,
              widget.args.existingRecipe!.id,
              input,
            )
          : await repo.createRecipe(userId, input);

      if (mounted) {
        showIronToast(
          context,
          _isEdit
              ? 'Receta actualizada: ${saved.name}'
              : 'Receta guardada: ${saved.name}',
        );
        context.pop(saved);
      }
    } catch (err) {
      if (mounted) {
        setState(() {
          _submitting = false;
          _errorText = describeUiError(err);
        });
      }
    }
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
    final myFoods =
        ref.watch(myFoodsStreamProvider(userId)).valueOrNull ?? const <Food>[];
    final publicFoods =
        ref.watch(publicFoodsCatalogProvider).valueOrNull ?? const <Food>[];

    final allFoods = <Food>[
      ...myFoods,
      ...publicFoods,
    ];
    final foodsById = <String, Food>{
      for (final f in allFoods) f.id: f,
    };
    _hydrateOnce(prefs, foodsById);

    final domainIngredients = <RecipeIngredient>[
      for (var i = 0; i < _selected.length; i++)
        RecipeIngredient(
          id: _selected[i].existingId ?? 'draft-$i',
          recipeId: widget.args.existingRecipe?.id ?? 'draft',
          foodId: _selected[i].food.id,
          foodName: _selected[i].food.name,
          amountG: _selected[i].amountSi,
          position: i,
          food: _selected[i].food,
          version: 1,
          createdAtMs: 0,
          updatedAtMs: 0,
        ),
    ];

    final breakdown = RecipeNutritionAggregator.aggregateIngredients(
      ingredients: domainIngredients,
      servingsYield: _servingsYield,
      foodsById: foodsById,
    );

    final normalizedSearch = normalizeNutritionSearchText(_searchQuery);
    final filteredFoods = normalizedSearch.isEmpty
        ? allFoods
        : allFoods.where((Food f) {
            final n = normalizeNutritionSearchText(f.name);
            final b = normalizeNutritionSearchText(f.brand ?? '');
            final code = (f.barcode ?? '').toLowerCase();
            return n.contains(normalizedSearch) ||
                b.contains(normalizedSearch) ||
                code.contains(normalizedSearch);
          }).toList(growable: false);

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
              title: _isEdit ? 'Editar receta' : 'Nueva receta',
              subtitle: 'Suma ingredientes de tus alimentos',
              onBack: () => context.pop(),
            ),
            const SizedBox(height: 14),
            IronHeroCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      const Expanded(
                        child: Text(
                          'TOTAL DE LA RECETA',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: IronTypography.kickerUppercase,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerRight,
                          child: Text(
                            NutritionDisplayFormatter.formatEnergy(
                              breakdown.total.kcal,
                              prefs,
                            ),
                            style: IronTypography.heroCardTitle.tabular.copyWith(
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                              color: IronColors.accentLime,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: _RecipeHeroPill(
                          label: 'Proteínas',
                          value: NutritionDisplayFormatter.formatMacroGrams(
                            breakdown.total.proteinG,
                            prefs,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _RecipeHeroPill(
                          label: 'Carbos',
                          value: NutritionDisplayFormatter.formatMacroGrams(
                            breakdown.total.carbsG,
                            prefs,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _RecipeHeroPill(
                          label: 'Grasas',
                          value: NutritionDisplayFormatter.formatMacroGrams(
                            breakdown.total.fatsG,
                            prefs,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    decoration: const BoxDecoration(
                      color: IronColors.heroSub,
                      borderRadius: BorderRadius.all(Radius.circular(11)),
                    ),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 2,
                      children: <Widget>[
                        Text(
                          'Por ración (1/${NutritionDisplayFormatter.formatDecimalCompact(_servingsYield, prefs)}):',
                          style: IronTypography.labelCompact.tabular.copyWith(
                            fontSize: 11.5,
                            color: IronColors.textDarkMuted,
                          ),
                        ),
                        Text(
                          '${NutritionDisplayFormatter.formatEnergy(breakdown.perServing.kcal, prefs)} · P ${NutritionDisplayFormatter.formatMacroGrams(breakdown.perServing.proteinG, prefs)} · C ${NutritionDisplayFormatter.formatMacroGrams(breakdown.perServing.carbsG, prefs)} · G ${NutritionDisplayFormatter.formatMacroGrams(breakdown.perServing.fatsG, prefs)}',
                          style: IronTypography.labelCompact.tabular.copyWith(
                            fontSize: 11.5,
                            color: IronColors.card,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            IronSurfaceCard(
              padding: const EdgeInsets.all(15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  IronTextField(
                    key: const Key('recipe_name_input'),
                    label: 'Nombre de la receta *',
                    controller: _nameController,
                    placeholder: 'Ej. Bol post-entreno de avena',
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'Número de raciones',
                              style: IronTypography.labelCompact.copyWith(
                                color: IronColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Para dividir los macros por ración',
                              style: IronTypography.bodySecondary.copyWith(
                                fontSize: 11.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      _MiniStepBtn(
                        key: const Key('recipe_servings_minus_btn'),
                        icon: Icons.remove_rounded,
                        onTap: () =>
                            _setServingsYield(_servingsYield - 0.5, prefs),
                      ),
                      const SizedBox(width: 6),
                      SizedBox(
                        width: 58,
                        height: 36,
                        child: TextField(
                          key: const Key('recipe_servings_input'),
                          controller: _servingsController,
                          textAlign: TextAlign.center,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          onChanged: (String v) {
                            final parsed = NutritionDisplayFormatter
                                .parseFlexibleDouble(v);
                            if (parsed != null && parsed > 0 && parsed <= 100) {
                              setState(() => _servingsYield = parsed);
                            }
                          },
                          style: IronTypography.labelCompact.tabular.copyWith(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                          ),
                          decoration: const InputDecoration(
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 6,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      _MiniStepBtn(
                        key: const Key('recipe_servings_plus_btn'),
                        icon: Icons.add_rounded,
                        onTap: () =>
                            _setServingsYield(_servingsYield + 0.5, prefs),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            IronSurfaceCard(
              padding: const EdgeInsets.all(15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      const Expanded(
                        child: Text(
                          'Ingredientes añadidos',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: IronTypography.cardTitle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: const BoxDecoration(
                          color: IronColors.tintLavender,
                          borderRadius: IronRadii.pillBorder,
                        ),
                        child: Text(
                          '${_selected.length}',
                          style: IronTypography.labelCompact.tabular.copyWith(
                            fontSize: 11,
                            color: IronColors.accentLavender,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (_selected.isEmpty)
                    Text(
                      'Añade alimentos desde la lista inferior para componer tu receta.',
                      style: IronTypography.bodySecondary.copyWith(
                        fontSize: 12,
                      ),
                    )
                  else
                    for (var i = 0; i < _selected.length; i++)
                      Padding(
                        padding: EdgeInsets.only(
                          bottom: i == _selected.length - 1 ? 0 : 8,
                        ),
                        child: _SelectedIngredientRow(
                          item: _selected[i],
                          controller: _selectedQtyControllers[i]!,
                          prefs: prefs,
                          onQtyChanged: (String v) =>
                              _updateSelectedIngredientQty(i, v, prefs),
                          onRemove: () => _removeIngredient(i, prefs),
                        ),
                      ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            IronSurfaceCard(
              padding: const EdgeInsets.all(15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  const Text(
                    'Añadir ingredientes',
                    style: IronTypography.cardTitle,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: TextField(
                          key: const Key('recipe_ingredient_search'),
                          controller: _searchController,
                          onChanged: (String v) =>
                              setState(() => _searchQuery = v),
                          style: IronTypography.bodyInput,
                          decoration: const InputDecoration(
                            hintText: 'Buscar alimento local o de catálogo...',
                            prefixIcon: Icon(
                              Icons.search_rounded,
                              size: 18,
                              color: IronColors.textSecondary,
                            ),
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Material(
                        color: IronColors.hero,
                        borderRadius: IronRadii.inputBorder,
                        child: InkWell(
                          key: const Key('recipe_scan_ingredient_btn'),
                          borderRadius: IronRadii.inputBorder,
                          onTap: () => unawaited(_scanIngredient(prefs)),
                          child: const Tooltip(
                            message: 'Escanear código',
                            child: SizedBox(
                              width: 44,
                              height: 44,
                              child: Icon(
                                Icons.qr_code_scanner_rounded,
                                size: 20,
                                color: IronColors.accentLime,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (filteredFoods.isEmpty)
                    Text(
                      allFoods.isEmpty
                          ? 'Primero crea o descarga alimentos para añadir ingredientes.'
                          : 'Sin resultados para esa búsqueda.',
                      style: IronTypography.bodySecondary.copyWith(
                        fontSize: 12,
                      ),
                    )
                  else
                    for (var i = 0; i < filteredFoods.length; i++)
                      _AvailableFoodPickerRow(
                        food: filteredFoods[i],
                        controller: _controllerForAvailableFood(
                          filteredFoods[i],
                          prefs,
                        ),
                        prefs: prefs,
                        isLast: i == filteredFoods.length - 1,
                        onAdd: (double displayQty) => _addIngredient(
                          filteredFoods[i],
                          displayQty,
                          prefs,
                        ),
                      ),
                ],
              ),
            ),
            if (_errorText != null) ...<Widget>[
              const SizedBox(height: 12),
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
                  _errorText!,
                  style: IronTypography.labelCompact.copyWith(
                    color: IronColors.danger,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 16),
            IronPrimaryCtaButton(
              key: const Key('recipe_save_btn'),
              label: _isEdit ? 'Guardar cambios' : 'Guardar receta',
              leadingIcon: Icons.check_rounded,
              isLoading: _submitting,
              onPressed: _submitting ? null : () => unawaited(_saveRecipe(userId)),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecipeHeroPill extends StatelessWidget {
  const _RecipeHeroPill({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: const BoxDecoration(
        color: IronColors.heroSub,
        borderRadius: BorderRadius.all(Radius.circular(12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: IronTypography.tabBarLabel.copyWith(
              color: IronColors.textDarkMuted,
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: IronTypography.labelCompact.tabular.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: IronColors.card,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniStepBtn extends StatelessWidget {
  const _MiniStepBtn({
    required this.icon,
    required this.onTap,
    super.key,
  });

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: IronColors.tintOlive,
      borderRadius: const BorderRadius.all(Radius.circular(10)),
      child: InkWell(
        borderRadius: const BorderRadius.all(Radius.circular(10)),
        onTap: onTap,
        child: SizedBox(
          width: 34,
          height: 36,
          child: Icon(icon, size: 17, color: IronColors.textPrimary),
        ),
      ),
    );
  }
}

class _SelectedIngredientRow extends StatelessWidget {
  const _SelectedIngredientRow({
    required this.item,
    required this.controller,
    required this.prefs,
    required this.onQtyChanged,
    required this.onRemove,
  });

  final _SelectedIngredientItem item;
  final TextEditingController controller;
  final UserPreferencesEntity prefs;
  final ValueChanged<String> onQtyChanged;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final scaled = FoodScalingEngine.scaleByAmount(item.food, item.amountSi);
    final unit = NutritionDisplayFormatter.displayUnitForServing(
      item.food.servingLabel,
      prefs,
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
      decoration: const BoxDecoration(
        color: IronColors.canvas,
        borderRadius: BorderRadius.all(Radius.circular(12)),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  item.food.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: IronTypography.labelCompact.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${NutritionDisplayFormatter.formatEnergy(scaled.kcal, prefs)} · P ${NutritionDisplayFormatter.formatMacroGrams(scaled.proteinG, prefs)} · C ${NutritionDisplayFormatter.formatMacroGrams(scaled.carbsG, prefs)} · G ${NutritionDisplayFormatter.formatMacroGrams(scaled.fatsG, prefs)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: IronTypography.bodySecondary.tabular.copyWith(
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 60,
            height: 34,
            child: TextField(
              key: Key('selected_ing_qty_${item.food.id}'),
              controller: controller,
              textAlign: TextAlign.center,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              onChanged: onQtyChanged,
              style: IronTypography.labelCompact.tabular.copyWith(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
              ),
              decoration: const InputDecoration(
                fillColor: IronColors.card,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 6,
                  vertical: 6,
                ),
              ),
            ),
          ),
          const SizedBox(width: 4),
          Text(
            unit,
            style: IronTypography.labelCompact.copyWith(
              fontSize: 11,
              color: IronColors.textSecondary,
            ),
          ),
          const SizedBox(width: 6),
          Material(
            color: IronColors.dangerBg,
            borderRadius: const BorderRadius.all(Radius.circular(8)),
            child: InkWell(
              key: Key('remove_ing_${item.food.id}'),
              borderRadius: const BorderRadius.all(Radius.circular(8)),
              onTap: onRemove,
              child: const SizedBox(
                width: 28,
                height: 28,
                child: Icon(
                  Icons.close_rounded,
                  size: 14,
                  color: IronColors.danger,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AvailableFoodPickerRow extends StatelessWidget {
  const _AvailableFoodPickerRow({
    required this.food,
    required this.controller,
    required this.prefs,
    required this.isLast,
    required this.onAdd,
  });

  final Food food;
  final TextEditingController controller;
  final UserPreferencesEntity prefs;
  final bool isLast;
  final ValueChanged<double> onAdd;

  @override
  Widget build(BuildContext context) {
    final unit = NutritionDisplayFormatter.displayUnitForServing(
      food.servingLabel,
      prefs,
    );
    final baseQtyLabel = NutritionDisplayFormatter.formatFoodQuantity(
      food.baseAmountG,
      food.servingLabel,
      prefs,
    );
    final baseEnergy = NutritionDisplayFormatter.formatEnergy(food.kcal, prefs);

    return Container(
      padding: EdgeInsets.only(top: 10, bottom: isLast ? 0 : 10),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : const Border(
                bottom: BorderSide(color: IronColors.dividerSubtle),
              ),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  food.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: IronTypography.labelCompact.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$baseEnergy por $baseQtyLabel',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: IronTypography.bodySecondary.tabular.copyWith(
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 58,
            height: 34,
            child: TextField(
              key: Key('avail_ing_qty_${food.id}'),
              controller: controller,
              textAlign: TextAlign.center,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              style: IronTypography.labelCompact.tabular.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
              decoration: const InputDecoration(
                fillColor: IronColors.canvas,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 6,
                  vertical: 6,
                ),
              ),
            ),
          ),
          const SizedBox(width: 4),
          Text(
            unit,
            style: IronTypography.labelCompact.copyWith(
              fontSize: 11.5,
              color: IronColors.textSecondary,
            ),
          ),
          const SizedBox(width: 6),
          Material(
            color: IronColors.tintOlive,
            borderRadius: const BorderRadius.all(Radius.circular(10)),
            child: InkWell(
              key: Key('avail_ing_add_${food.id}'),
              borderRadius: const BorderRadius.all(Radius.circular(10)),
              onTap: () {
                final val = NutritionDisplayFormatter.parseFlexibleDouble(
                      controller.text,
                    ) ??
                    0;
                onAdd(val);
              },
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 11, vertical: 8),
                child: Text(
                  '+ Añadir',
                  style: IronTypography.labelCompact,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
