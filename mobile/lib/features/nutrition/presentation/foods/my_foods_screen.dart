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
import 'package:iron_mobile/features/nutrition/presentation/foods/widgets/quick_create_food_sheet.dart';
import 'package:iron_mobile/features/nutrition/presentation/shared/nutrition_display_formatter.dart';
import 'package:iron_mobile/features/nutrition/presentation/shared/nutrition_route_args.dart';
import 'package:iron_mobile/features/nutrition/presentation/shared/nutrition_subview_topbar.dart';
import 'package:iron_mobile/features/users/domain/entities/user_entities.dart';
import 'package:iron_mobile/features/users/domain/usecases/user_preferences_defaults.dart';

/// Full-screen `Mis alimentos` view matching `#view-foods` in `configuracion.html`.
class MyFoodsScreen extends ConsumerStatefulWidget {
  const MyFoodsScreen({super.key});

  @override
  ConsumerState<MyFoodsScreen> createState() => _MyFoodsScreenState();
}

class _MyFoodsScreenState extends ConsumerState<MyFoodsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openQuickCreateSheet() async {
    final result = await showIronBottomSheet<QuickCreateFoodResult>(
      context: context,
      builder: (_) => const QuickCreateFoodSheet(),
    );
    if (!mounted || result == null) {
      return;
    }
    if (result.openFullForm) {
      await context.push<Food?>(
        IronRoutes.nutritionCreateFood,
        extra: const CreateEditFoodArgs(),
      );
      return;
    }
    if (result.food != null) {
      showIronToast(context, 'Alimento guardado: ${result.food!.name}');
    }
  }

  Future<void> _editFood(Food food) async {
    await context.push<Food?>(
      IronRoutes.nutritionCreateFood,
      extra: CreateEditFoodArgs(existingFood: food),
    );
  }

  Future<void> _deleteFood(String userId, Food food) async {
    try {
      await ref.read(foodsRepositoryProvider).deleteFood(userId, food.id);
      if (mounted) {
        showIronToast(context, 'Eliminado: ${food.name}');
      }
    } catch (err) {
      if (mounted) {
        showIronToast(context, describeUiError(err));
      }
    }
  }

  List<Food> _filter(List<Food> foods) {
    final normalized = normalizeNutritionSearchText(_query);
    if (normalized.isEmpty) {
      return foods;
    }
    return foods.where((Food f) {
      final name = normalizeNutritionSearchText(f.name);
      final brand = normalizeNutritionSearchText(f.brand ?? '');
      final barcode = (f.barcode ?? '').toLowerCase();
      return name.contains(normalized) ||
          brand.contains(normalized) ||
          barcode.contains(normalized);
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
    final allMyFoods =
        ref.watch(myFoodsStreamProvider(userId)).valueOrNull ?? const <Food>[];
    final filtered = _filter(allMyFoods);

    final totalCount = allMyFoods.length;
    final countSubtitle = totalCount == 1
        ? '1 alimento guardado'
        : '$totalCount alimentos guardados';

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
              title: 'Mis alimentos',
              subtitle: countSubtitle,
              onBack: () => context.pop(),
              trailingAction: NutritionLimePlusButton(
                key: const Key('my_foods_add_btn'),
                tooltip: 'Crear nuevo alimento',
                onTap: () => unawaited(_openQuickCreateSheet()),
              ),
            ),
            const SizedBox(height: 14),
            DecoratedBox(
              decoration: const BoxDecoration(
                borderRadius: BorderRadius.all(Radius.circular(14)),
                boxShadow: IronShadows.cardSubtle,
              ),
              child: TextField(
                key: const Key('my_foods_search_input'),
                controller: _searchController,
                onChanged: (String v) => setState(() => _query = v),
                style: IronTypography.bodyInput,
                decoration: InputDecoration(
                  hintText: 'Buscar por nombre o marca...',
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
                          ? 'Aún no tienes alimentos guardados. Pulsa + arriba para crear el primero.'
                          : 'No se encontraron alimentos con ese filtro.',
                      textAlign: TextAlign.center,
                      style: IronTypography.bodySecondary,
                    ),
                    const SizedBox(height: 12),
                    IronPrimaryCtaButton(
                      label: 'Crear alimento rápido',
                      leadingIcon: Icons.add_rounded,
                      onPressed: () => unawaited(_openQuickCreateSheet()),
                    ),
                  ],
                ),
              )
            else
              for (final food in filtered)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _MyFoodCatalogCard(
                    food: food,
                    prefs: prefs,
                    onEdit: () => unawaited(_editFood(food)),
                    onDelete: () => unawaited(_deleteFood(userId, food)),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

class _MyFoodCatalogCard extends StatelessWidget {
  const _MyFoodCatalogCard({
    required this.food,
    required this.prefs,
    required this.onEdit,
    required this.onDelete,
  });

  final Food food;
  final UserPreferencesEntity prefs;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final baseQty = NutritionDisplayFormatter.formatFoodQuantity(
      food.baseAmountG,
      food.servingLabel,
      prefs,
    );
    final energyText = NutritionDisplayFormatter.formatEnergy(food.kcal, prefs);
    final pText = NutritionDisplayFormatter.formatMacroGrams(
      food.proteinG,
      prefs,
    );
    final cText = NutritionDisplayFormatter.formatMacroGrams(
      food.carbsG,
      prefs,
    );
    final gText = NutritionDisplayFormatter.formatMacroGrams(
      food.fatsG,
      prefs,
    );

    return IronSurfaceCard(
      radius: IronRadii.cardSmall,
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: InkWell(
              onTap: onEdit,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 6,
                    runSpacing: 4,
                    children: <Widget>[
                      Text(
                        food.name,
                        style: IronTypography.labelCompact.copyWith(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (food.brand != null && food.brand!.trim().isNotEmpty)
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
                            food.brand!,
                            style: IronTypography.labelCompact.copyWith(
                              fontSize: 10.5,
                              color: IronColors.accentOlive,
                            ),
                          ),
                        ),
                      if (food.barcode != null &&
                          food.barcode!.trim().isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: const BoxDecoration(
                            color: IronColors.canvas,
                            borderRadius: BorderRadius.all(Radius.circular(6)),
                          ),
                          child: Text(
                            food.barcode!,
                            style: IronTypography.labelCompact.tabular.copyWith(
                              fontSize: 10,
                              color: IronColors.textSecondary,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Ración base: $baseQty',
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
                        energyText,
                        style: IronTypography.labelCompact.tabular.copyWith(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      _MacroDotTag(
                        dotColor: IronColors.macroProteinDot,
                        text: 'P $pText',
                      ),
                      _MacroDotTag(
                        dotColor: IronColors.macroCarbs,
                        text: 'C $cText',
                      ),
                      _MacroDotTag(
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
              _SmallCatalogActionButton(
                key: Key('my_food_edit_${food.id}'),
                icon: Icons.edit_outlined,
                tooltip: 'Editar ${food.name}',
                isDanger: false,
                onTap: onEdit,
              ),
              const SizedBox(height: 6),
              _SmallCatalogActionButton(
                key: Key('my_food_delete_${food.id}'),
                icon: Icons.delete_outline_rounded,
                tooltip: 'Eliminar ${food.name}',
                isDanger: true,
                onTap: onDelete,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MacroDotTag extends StatelessWidget {
  const _MacroDotTag({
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

class _SmallCatalogActionButton extends StatelessWidget {
  const _SmallCatalogActionButton({
    required this.icon,
    required this.tooltip,
    required this.isDanger,
    required this.onTap,
    super.key,
  });

  final IconData icon;
  final String tooltip;
  final bool isDanger;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isDanger ? IronColors.dangerBg : IronColors.canvas,
      borderRadius: const BorderRadius.all(Radius.circular(10)),
      child: InkWell(
        borderRadius: const BorderRadius.all(Radius.circular(10)),
        onTap: onTap,
        child: Tooltip(
          message: tooltip,
          child: SizedBox(
            width: 34,
            height: 34,
            child: Icon(
              icon,
              size: 16,
              color: isDanger ? IronColors.danger : IronColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
