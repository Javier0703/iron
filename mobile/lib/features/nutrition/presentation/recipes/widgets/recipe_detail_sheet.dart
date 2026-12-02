import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:iron_mobile/core/database/app_database.dart';
import 'package:iron_mobile/core/design_system/design_system.dart';
import 'package:iron_mobile/core/errors/error_message.dart';
import 'package:iron_mobile/core/providers/core_providers.dart';
import 'package:iron_mobile/features/nutrition/data/diary_repository.dart';
import 'package:iron_mobile/features/nutrition/data/nutrition_providers.dart';
import 'package:iron_mobile/features/nutrition/domain/entities/nutrition_entities.dart';
import 'package:iron_mobile/features/nutrition/domain/usecases/recipe_nutrition_aggregator.dart';
import 'package:iron_mobile/features/nutrition/presentation/shared/nutrition_display_formatter.dart';
import 'package:iron_mobile/features/users/domain/entities/user_entities.dart';
import 'package:iron_mobile/features/users/domain/usecases/user_preferences_defaults.dart';

/// Action requested after dismissing [RecipeDetailSheet].
enum RecipeDetailSheetAction {
  loggedToDiary,
  editRecipe,
  deletedRecipe,
}

/// Bottom sheet showing a recipe's ingredients, per-serving & total nutrition,
/// and direct meal-slot logging into today's diary.
class RecipeDetailSheet extends ConsumerStatefulWidget {
  const RecipeDetailSheet({
    required this.recipe,
    super.key,
  });

  final Recipe recipe;

  @override
  ConsumerState<RecipeDetailSheet> createState() => _RecipeDetailSheetState();
}

class _RecipeDetailSheetState extends ConsumerState<RecipeDetailSheet> {
  String? _selectedMealSlotId;
  double _servingsCount = 1.0;
  bool _submitting = false;
  bool _seededSlots = false;

  void _ensureDefaultSlots(
    String userId,
    AsyncValue<List<UserMealSlotEntity>> slotsAsync,
  ) {
    if (_seededSlots) {
      return;
    }
    final slots = slotsAsync.valueOrNull;
    if (slotsAsync.isLoading || slots == null || slots.isNotEmpty) {
      return;
    }
    _seededSlots = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      unawaited(
        ref
            .read(userMealSlotsRepositoryProvider)
            .ensureDefaultMealSlots(userId)
            .catchError((Object _) => const <UserMealSlotEntity>[]),
      );
    });
  }

  Future<void> _logToDiary(
    String userId,
    List<UserMealSlotEntity> slots,
    UserPreferencesEntity prefs,
  ) async {
    if (slots.isEmpty) {
      showIronToast(context, 'Configura al menos una comida en tu perfil.');
      return;
    }
    final slotId = _selectedMealSlotId ?? slots.first.id;
    final slotName = slots
        .firstWhere(
          (UserMealSlotEntity s) => s.id == slotId,
          orElse: () => slots.first,
        )
        .name;
    final todayIso = NutritionDisplayFormatter.toIsoDate(
      ref.read(ironClockProvider).nowUtc(),
    );

    setState(() => _submitting = true);
    try {
      final entry = await ref.read(diaryRepositoryProvider).logRecipeEntry(
            userId,
            LogDiaryRecipeInput(
              diaryDateIso: todayIso,
              mealSlotId: slotId,
              recipeId: widget.recipe.id,
              servingsCount: _servingsCount,
            ),
          );
      if (mounted) {
        final energyText = NutritionDisplayFormatter.formatEnergy(
          entry.kcal,
          prefs,
        );
        Navigator.of(context).pop(RecipeDetailSheetAction.loggedToDiary);
        showIronToast(context, 'Añadida a $slotName (+$energyText)');
      }
    } catch (err) {
      if (mounted) {
        setState(() => _submitting = false);
        showIronToast(context, describeUiError(err));
      }
    }
  }

  Future<void> _deleteRecipe(String userId) async {
    setState(() => _submitting = true);
    try {
      await ref
          .read(recipesRepositoryProvider)
          .deleteRecipe(userId, widget.recipe.id);
      if (mounted) {
        Navigator.of(context).pop(RecipeDetailSheetAction.deletedRecipe);
        showIronToast(context, 'Receta eliminada: ${widget.recipe.name}');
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
    final user = ref.watch(primaryUserStreamProvider).valueOrNull;
    if (user == null) {
      return const SizedBox.shrink();
    }
    final userId = user.id;
    final prefs =
        ref.watch(userPreferencesStreamProvider(userId)).valueOrNull ??
            defaultUserPreferences(userId);
    final slotsAsync = ref.watch(userMealSlotsStreamProvider(userId));
    _ensureDefaultSlots(userId, slotsAsync);
    final slots = slotsAsync.valueOrNull ?? const <UserMealSlotEntity>[];
    final activeSlotId = (_selectedMealSlotId != null &&
            slots.any((UserMealSlotEntity s) => s.id == _selectedMealSlotId))
        ? _selectedMealSlotId
        : (slots.isNotEmpty ? slots.first.id : null);

    final breakdown = RecipeNutritionAggregator.aggregate(widget.recipe);
    final perServing = breakdown.perServing;
    final loggedKcal = perServing.kcal * _servingsCount;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        IronSheetHeader(
          title: widget.recipe.name,
          subtitle:
              '${widget.recipe.ingredients.length} ingredientes · Rinde ${NutritionDisplayFormatter.formatDecimalCompact(widget.recipe.servingsYield, prefs)} raciones',
        ),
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
                      'POR RACIÓN',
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
                          perServing.kcal,
                          prefs,
                        ),
                        style: IronTypography.heroCardTitle.tabular.copyWith(
                          fontSize: 22,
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
                    child: _SheetMacroPill(
                      label: 'Proteínas',
                      val: NutritionDisplayFormatter.formatMacroGrams(
                        perServing.proteinG,
                        prefs,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _SheetMacroPill(
                      label: 'Carbos',
                      val: NutritionDisplayFormatter.formatMacroGrams(
                        perServing.carbsG,
                        prefs,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _SheetMacroPill(
                      label: 'Grasas',
                      val: NutritionDisplayFormatter.formatMacroGrams(
                        perServing.fatsG,
                        prefs,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Receta completa: ${NutritionDisplayFormatter.formatEnergy(breakdown.total.kcal, prefs)} · ${NutritionDisplayFormatter.formatFoodQuantity(breakdown.totalWeightG, ServingLabel.g, prefs)}',
                style: IronTypography.bodySecondary.tabular.copyWith(
                  fontSize: 11.5,
                  color: IronColors.textDarkMuted,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        IronSurfaceCard(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Text('Ingredientes', style: IronTypography.cardTitle),
              const SizedBox(height: 8),
              for (final ing in widget.recipe.ingredients)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          ing.foodName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: IronTypography.bodyInput.copyWith(fontSize: 13),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        NutritionDisplayFormatter.formatFoodQuantity(
                          ing.amountG,
                          ing.food?.servingLabel ?? ServingLabel.g,
                          prefs,
                        ),
                        style: IronTypography.labelCompact.tabular.copyWith(
                          color: IronColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Añadir al diario de hoy',
          style: IronTypography.labelCompact.copyWith(
            color: IronColors.textSecondary,
          ),
        ),
        const SizedBox(height: 8),
        if (slots.isNotEmpty)
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: <Widget>[
              for (final slot in slots)
                _SelectableSheetChip(
                  label: slot.name,
                  isActive: slot.id == activeSlotId,
                  onTap: () => setState(() => _selectedMealSlotId = slot.id),
                ),
            ],
          ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 7,
          runSpacing: 7,
          children: <Widget>[
            for (final count in const <double>[0.5, 1.0, 1.5, 2.0])
              _SelectableSheetChip(
                label:
                    '${NutritionDisplayFormatter.formatDecimalCompact(count, prefs)} ${(count - 1.0).abs() < 0.001 ? 'ración' : 'raciones'}',
                isActive: (_servingsCount - count).abs() < 0.01,
                onTap: () => setState(() => _servingsCount = count),
              ),
          ],
        ),
        const SizedBox(height: 14),
        IronPrimaryCtaButton(
          key: const Key('recipe_detail_log_btn'),
          label:
              'Añadir al diario (${NutritionDisplayFormatter.formatEnergy(loggedKcal, prefs)})',
          leadingIcon: Icons.add_rounded,
          isLoading: _submitting,
          onPressed: _submitting
              ? null
              : () => unawaited(_logToDiary(userId, slots, prefs)),
        ),
        const SizedBox(height: 8),
        Row(
          children: <Widget>[
            Expanded(
              child: IronOutlineButton(
                key: const Key('recipe_detail_edit_btn'),
                label: 'Editar receta',
                onPressed: _submitting
                    ? null
                    : () => Navigator.of(context)
                        .pop(RecipeDetailSheetAction.editRecipe),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: IronDangerSoftButton(
                key: const Key('recipe_detail_delete_btn'),
                label: 'Eliminar',
                icon: Icons.delete_outline_rounded,
                onPressed:
                    _submitting ? null : () => unawaited(_deleteRecipe(userId)),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _SheetMacroPill extends StatelessWidget {
  const _SheetMacroPill({
    required this.label,
    required this.val,
  });

  final String label;
  final String val;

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
              val,
              style: IronTypography.labelCompact.tabular.copyWith(
                fontSize: 13.5,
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

class _SelectableSheetChip extends StatelessWidget {
  const _SelectableSheetChip({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isActive ? IronColors.hero : IronColors.card,
      shape: RoundedRectangleBorder(
        borderRadius: IronRadii.pillBorder,
        side: BorderSide(
          color: isActive ? IronColors.hero : IronColors.borderCard,
        ),
      ),
      child: InkWell(
        borderRadius: IronRadii.pillBorder,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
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
