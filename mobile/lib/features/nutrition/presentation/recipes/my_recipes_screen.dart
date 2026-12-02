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
import 'package:iron_mobile/features/nutrition/domain/entities/nutrition_entities.dart';
import 'package:iron_mobile/features/nutrition/domain/usecases/recipe_nutrition_aggregator.dart';
import 'package:iron_mobile/features/nutrition/presentation/recipes/widgets/recipe_detail_sheet.dart';
import 'package:iron_mobile/features/nutrition/presentation/shared/nutrition_display_formatter.dart';
import 'package:iron_mobile/features/nutrition/presentation/shared/nutrition_route_args.dart';
import 'package:iron_mobile/features/nutrition/presentation/shared/nutrition_subview_topbar.dart';
import 'package:iron_mobile/features/users/domain/entities/user_entities.dart';
import 'package:iron_mobile/features/users/domain/usecases/user_preferences_defaults.dart';

/// Full-screen `Mis recetas` view matching `#view-recipes` in `configuracion.html`.
class MyRecipesScreen extends ConsumerStatefulWidget {
  const MyRecipesScreen({super.key});

  @override
  ConsumerState<MyRecipesScreen> createState() => _MyRecipesScreenState();
}

class _MyRecipesScreenState extends ConsumerState<MyRecipesScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openEditor({Recipe? existing}) async {
    await context.push<Recipe?>(
      IronRoutes.nutritionRecipeEditor,
      extra: RecipeEditorArgs(existingRecipe: existing),
    );
  }

  Future<void> _openDetailSheet(Recipe recipe) async {
    final action = await showIronBottomSheet<RecipeDetailSheetAction>(
      context: context,
      builder: (_) => RecipeDetailSheet(recipe: recipe),
    );
    if (!mounted) {
      return;
    }
    if (action == RecipeDetailSheetAction.editRecipe) {
      await _openEditor(existing: recipe);
    }
  }

  Future<void> _deleteRecipe(String userId, Recipe recipe) async {
    try {
      await ref.read(recipesRepositoryProvider).deleteRecipe(userId, recipe.id);
      if (mounted) {
        showIronToast(context, 'Receta eliminada: ${recipe.name}');
      }
    } catch (err) {
      if (mounted) {
        showIronToast(context, describeUiError(err));
      }
    }
  }

  List<Recipe> _filter(List<Recipe> recipes) {
    final normalized = normalizeNutritionSearchText(_query);
    if (normalized.isEmpty) {
      return recipes;
    }
    return recipes.where((Recipe r) {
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
    final allRecipes =
        ref.watch(myRecipesStreamProvider(userId)).valueOrNull ??
            const <Recipe>[];
    final filtered = _filter(allRecipes);

    final totalCount = allRecipes.length;
    final subtitle = totalCount == 1
        ? '1 receta guardada'
        : '$totalCount recetas guardadas';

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
              title: 'Mis recetas',
              subtitle: subtitle,
              onBack: () => context.pop(),
              trailingAction: NutritionLimePlusButton(
                key: const Key('my_recipes_add_btn'),
                tooltip: 'Crear nueva receta',
                onTap: () => unawaited(_openEditor()),
              ),
            ),
            const SizedBox(height: 14),
            DecoratedBox(
              decoration: const BoxDecoration(
                borderRadius: BorderRadius.all(Radius.circular(14)),
                boxShadow: IronShadows.cardSubtle,
              ),
              child: TextField(
                key: const Key('my_recipes_search_input'),
                controller: _searchController,
                onChanged: (String v) => setState(() => _query = v),
                style: IronTypography.bodyInput,
                decoration: InputDecoration(
                  hintText: 'Buscar receta o ingrediente...',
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
                  enabledBorder: const OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(14)),
                    borderSide: BorderSide(color: IronColors.borderCard),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            if (filtered.isEmpty)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 26),
                decoration: BoxDecoration(
                  color: IronColors.card,
                  borderRadius: const BorderRadius.all(Radius.circular(18)),
                  border: Border.all(color: IronColors.borderChipOlive),
                ),
                child: Column(
                  children: <Widget>[
                    Text(
                      totalCount == 0
                          ? 'No hay recetas todavía. Pulsa + para agrupar tus alimentos en un plato.'
                          : 'No hay recetas que coincidan.',
                      textAlign: TextAlign.center,
                      style: IronTypography.bodySecondary,
                    ),
                    const SizedBox(height: 12),
                    IronPrimaryCtaButton(
                      label: 'Crear receta',
                      leadingIcon: Icons.add_rounded,
                      onPressed: () => unawaited(_openEditor()),
                    ),
                  ],
                ),
              )
            else
              for (final recipe in filtered)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _RecipeCatalogCard(
                    recipe: recipe,
                    prefs: prefs,
                    onTap: () => unawaited(_openDetailSheet(recipe)),
                    onEdit: () => unawaited(_openEditor(existing: recipe)),
                    onDelete: () => unawaited(_deleteRecipe(userId, recipe)),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

class _RecipeCatalogCard extends StatelessWidget {
  const _RecipeCatalogCard({
    required this.recipe,
    required this.prefs,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  final Recipe recipe;
  final UserPreferencesEntity prefs;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final breakdown = RecipeNutritionAggregator.aggregate(recipe);
    final perServing = breakdown.perServing;
    final ingCount = recipe.ingredients.length;
    final ingSummary = recipe.ingredients
        .map(
          (RecipeIngredient ing) =>
              '${ing.foodName} ${NutritionDisplayFormatter.formatFoodQuantity(ing.amountG, ing.food?.servingLabel ?? ServingLabel.g, prefs)}',
        )
        .join(' · ');

    final energyText =
        NutritionDisplayFormatter.formatEnergy(perServing.kcal, prefs);
    final pText =
        NutritionDisplayFormatter.formatMacroGrams(perServing.proteinG, prefs);
    final cText =
        NutritionDisplayFormatter.formatMacroGrams(perServing.carbsG, prefs);
    final gText =
        NutritionDisplayFormatter.formatMacroGrams(perServing.fatsG, prefs);

    return IronSurfaceCard(
      radius: IronRadii.cardSmall,
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: InkWell(
              onTap: onTap,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 6,
                    runSpacing: 4,
                    children: <Widget>[
                      Text(
                        recipe.name,
                        style: IronTypography.labelCompact.copyWith(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: const BoxDecoration(
                          color: IronColors.tintLavender,
                          borderRadius: BorderRadius.all(Radius.circular(6)),
                        ),
                        child: Text(
                          '$ingCount ${ingCount == 1 ? 'ingrediente' : 'ingredientes'}',
                          style: IronTypography.labelCompact.tabular.copyWith(
                            fontSize: 10.5,
                            color: IronColors.accentLavender,
                          ),
                        ),
                      ),
                      if ((recipe.servingsYield - 1.0).abs() > 0.01)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: const BoxDecoration(
                            color: IronColors.tintOlive,
                            borderRadius: BorderRadius.all(Radius.circular(6)),
                          ),
                          child: Text(
                            '${NutritionDisplayFormatter.formatDecimalCompact(recipe.servingsYield, prefs)} raciones',
                            style: IronTypography.labelCompact.tabular.copyWith(
                              fontSize: 10.5,
                              color: IronColors.accentOlive,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    ingSummary.isEmpty ? 'Sin ingredientes' : ingSummary,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: IronTypography.bodySecondary.tabular.copyWith(
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 9,
                    runSpacing: 4,
                    children: <Widget>[
                      Text(
                        '$energyText / ración',
                        style: IronTypography.labelCompact.tabular.copyWith(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      _RecipeDotMacro(
                        dotColor: IronColors.macroProteinDot,
                        text: 'P $pText',
                      ),
                      _RecipeDotMacro(
                        dotColor: IronColors.macroCarbs,
                        text: 'C $cText',
                      ),
                      _RecipeDotMacro(
                        dotColor: IronColors.macroFats,
                        text: 'G $gText',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          Column(
            children: <Widget>[
              _RecipeIconBtn(
                key: Key('recipe_log_${recipe.id}'),
                icon: Icons.add_rounded,
                tooltip: 'Añadir ${recipe.name} al diario',
                bg: IronColors.tintOlive,
                fg: IronColors.textPrimary,
                onTap: onTap,
              ),
              const SizedBox(height: 6),
              _RecipeIconBtn(
                key: Key('recipe_edit_${recipe.id}'),
                icon: Icons.edit_outlined,
                tooltip: 'Editar ${recipe.name}',
                bg: IronColors.canvas,
                fg: IronColors.textSecondary,
                onTap: onEdit,
              ),
              const SizedBox(height: 6),
              _RecipeIconBtn(
                key: Key('recipe_delete_${recipe.id}'),
                icon: Icons.delete_outline_rounded,
                tooltip: 'Eliminar ${recipe.name}',
                bg: IronColors.dangerBg,
                fg: IronColors.danger,
                onTap: onDelete,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RecipeDotMacro extends StatelessWidget {
  const _RecipeDotMacro({
    required this.dotColor,
    required this.text,
  });

  final Color dotColor;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          text,
          style: IronTypography.labelCompact.tabular.copyWith(
            fontSize: 11.5,
            color: IronColors.bodyChipText,
          ),
        ),
      ],
    );
  }
}

class _RecipeIconBtn extends StatelessWidget {
  const _RecipeIconBtn({
    required this.icon,
    required this.tooltip,
    required this.bg,
    required this.fg,
    required this.onTap,
    super.key,
  });

  final IconData icon;
  final String tooltip;
  final Color bg;
  final Color fg;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: bg,
      borderRadius: const BorderRadius.all(Radius.circular(10)),
      child: InkWell(
        borderRadius: const BorderRadius.all(Radius.circular(10)),
        onTap: onTap,
        child: Tooltip(
          message: tooltip,
          child: SizedBox(
            width: 34,
            height: 34,
            child: Icon(icon, size: 16, color: fg),
          ),
        ),
      ),
    );
  }
}
