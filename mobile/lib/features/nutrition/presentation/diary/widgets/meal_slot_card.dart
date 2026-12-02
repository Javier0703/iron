import 'package:flutter/material.dart';
import 'package:iron_mobile/core/design_system/design_system.dart';
import 'package:iron_mobile/features/nutrition/domain/entities/nutrition_entities.dart';
import 'package:iron_mobile/features/nutrition/presentation/shared/nutrition_display_formatter.dart';
import 'package:iron_mobile/features/users/domain/entities/user_entities.dart';

/// Collapsible meal slot card matching `.meal-card` from `nutricion.html`.
class MealSlotCard extends StatelessWidget {
  const MealSlotCard({
    required this.summary,
    required this.prefs,
    required this.isExpanded,
    required this.foodLabelsById,
    required this.onToggleExpand,
    required this.onAddEntry,
    required this.onEditEntry,
    required this.onDeleteEntry,
    super.key,
  });

  final MealSlotNutritionSummary summary;
  final UserPreferencesEntity prefs;
  final bool isExpanded;
  final Map<String, ServingLabel> foodLabelsById;
  final VoidCallback onToggleExpand;
  final VoidCallback onAddEntry;
  final ValueChanged<DiaryEntry> onEditEntry;
  final ValueChanged<DiaryEntry> onDeleteEntry;

  @override
  Widget build(BuildContext context) {
    final count = summary.entries.length;
    final countLabel = count == 0
        ? 'Sin alimentos'
        : count == 1
            ? '1 alimento'
            : '$count alimentos';
    final energyNum = NutritionDisplayFormatter.formatEnergyNumber(
      summary.totalKcal,
      prefs,
    );
    final energyUnit = NutritionDisplayFormatter.energyUnitLabel(prefs);

    return IronSurfaceCard(
      padding: const EdgeInsets.all(16),
      borderColor:
          isExpanded ? IronColors.borderCardExpanded : IronColors.borderCard,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onToggleExpand,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    AnimatedContainer(
                      duration: IronMotion.controlTransition,
                      curve: IronMotion.masterCurve,
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: isExpanded
                            ? IronColors.hero
                            : IronColors.tintOlive,
                        borderRadius: const BorderRadius.all(
                          Radius.circular(IronRadii.iconBox),
                        ),
                      ),
                      child: AnimatedRotation(
                        turns: isExpanded ? 0.5 : 0.0,
                        duration: IronMotion.drawerExpand,
                        curve: IronMotion.masterCurve,
                        child: Icon(
                          Icons.keyboard_arrow_down_rounded,
                          size: 20,
                          color: isExpanded
                              ? IronColors.accentLime
                              : IronColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            summary.mealSlotName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: IronTypography.cardTitle.copyWith(
                              fontSize: 16.5,
                              height: 1.2,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            countLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: IronTypography.bodySecondary.tabular.copyWith(
                              fontSize: 11.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: <Widget>[
                        Text(
                          energyNum,
                          style: IronTypography.cardTitle.tabular.copyWith(
                            fontSize: 17,
                          ),
                        ),
                        const SizedBox(width: 3),
                        Text(
                          energyUnit,
                          style: IronTypography.bodySecondary.copyWith(
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 10),
                    Material(
                      color: IronColors.tintOlive,
                      borderRadius: const BorderRadius.all(
                        Radius.circular(IronRadii.iconBox),
                      ),
                      child: InkWell(
                        key: Key('meal_add_${summary.mealSlotId}'),
                        borderRadius: const BorderRadius.all(
                          Radius.circular(IronRadii.iconBox),
                        ),
                        onTap: onAddEntry,
                        child: Semantics(
                          button: true,
                          label: 'Añadir alimento a ${summary.mealSlotName}',
                          child: const SizedBox(
                            width: 38,
                            height: 38,
                            child: Icon(
                              Icons.add_rounded,
                              size: 20,
                              color: IronColors.textPrimary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.only(top: 10),
                  decoration: const BoxDecoration(
                    border: Border(
                      top: BorderSide(color: IronColors.dividerSubtle),
                    ),
                  ),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: _SlotMacroDotItem(
                          dotColor: IronColors.macroProteinDot,
                          text:
                              'Prote ${NutritionDisplayFormatter.formatMacroGrams(summary.totalProteinG, prefs)}',
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: _SlotMacroDotItem(
                          dotColor: IronColors.macroCarbs,
                          text:
                              'Carbos ${NutritionDisplayFormatter.formatMacroGrams(summary.totalCarbsG, prefs)}',
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: _SlotMacroDotItem(
                          dotColor: IronColors.macroFats,
                          text:
                              'Grasas ${NutritionDisplayFormatter.formatMacroGrams(summary.totalFatsG, prefs)}',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          AnimatedSize(
            duration: IronMotion.drawerExpand,
            curve: IronMotion.masterCurve,
            alignment: Alignment.topCenter,
            child: isExpanded
                ? Container(
                    margin: const EdgeInsets.only(top: 12),
                    padding: const EdgeInsets.only(top: 11),
                    decoration: const BoxDecoration(
                      border: Border(
                        top: BorderSide(color: IronColors.dividerSubtle),
                      ),
                    ),
                    child: summary.entries.isEmpty
                        ? SizedBox(
                            width: double.infinity,
                            child: Material(
                              color: IronColors.tintOlive,
                              borderRadius: const BorderRadius.all(
                                Radius.circular(11),
                              ),
                              child: InkWell(
                                borderRadius: const BorderRadius.all(
                                  Radius.circular(11),
                                ),
                                onTap: onAddEntry,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 10,
                                  ),
                                  child: Text(
                                    '+ Añadir primer alimento a ${summary.mealSlotName}',
                                    textAlign: TextAlign.center,
                                    style: IronTypography.labelCompact.copyWith(
                                      fontSize: 12.5,
                                      color: IronColors.accentOlive,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          )
                        : Column(
                            children: <Widget>[
                              for (var i = 0; i < summary.entries.length; i++)
                                Padding(
                                  padding: EdgeInsets.only(
                                    bottom: i == summary.entries.length - 1
                                        ? 0
                                        : 8,
                                  ),
                                  child: _DiaryEntryRow(
                                    entry: summary.entries[i],
                                    foodLabel: summary.entries[i].foodId != null
                                        ? foodLabelsById[
                                            summary.entries[i].foodId]
                                        : null,
                                    prefs: prefs,
                                    onTap: () =>
                                        onEditEntry(summary.entries[i]),
                                    onDelete: () =>
                                        onDeleteEntry(summary.entries[i]),
                                  ),
                                ),
                            ],
                          ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

class _SlotMacroDotItem extends StatelessWidget {
  const _SlotMacroDotItem({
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
          decoration: BoxDecoration(
            color: dotColor,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 5),
        Expanded(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              text,
              maxLines: 1,
              style: IronTypography.bodySecondary.tabular.copyWith(
                fontSize: 12,
                color: IronColors.bodyChipText,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _DiaryEntryRow extends StatelessWidget {
  const _DiaryEntryRow({
    required this.entry,
    required this.foodLabel,
    required this.prefs,
    required this.onTap,
    required this.onDelete,
  });

  final DiaryEntry entry;
  final ServingLabel? foodLabel;
  final UserPreferencesEntity prefs;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final qtyText = NutritionDisplayFormatter.formatDiaryEntryQuantity(
      entry,
      foodLabel,
      prefs,
    );
    final kcalText = NutritionDisplayFormatter.formatEnergy(entry.kcal, prefs);
    final pText =
        NutritionDisplayFormatter.formatMacroGrams(entry.proteinG, prefs);
    final cText =
        NutritionDisplayFormatter.formatMacroGrams(entry.carbsG, prefs);
    final gText =
        NutritionDisplayFormatter.formatMacroGrams(entry.fatsG, prefs);

    return Material(
      color: IronColors.canvas,
      borderRadius: const BorderRadius.all(Radius.circular(13)),
      child: InkWell(
        borderRadius: const BorderRadius.all(Radius.circular(13)),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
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
                          entry.itemNameSnapshot,
                          style: IronTypography.labelCompact.copyWith(
                            fontSize: 13,
                            color: IronColors.textPrimary,
                          ),
                        ),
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
                            qtyText,
                            style: IronTypography.labelCompact.tabular.copyWith(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: IronColors.accentOlive,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'P $pText · C $cText · G $gText',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: IronTypography.bodySecondary.tabular.copyWith(
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    kcalText,
                    style: IronTypography.labelCompact.tabular.copyWith(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 4),
                  SizedBox(
                    width: 26,
                    height: 26,
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      tooltip: 'Editar cantidad de ${entry.itemNameSnapshot}',
                      onPressed: onTap,
                      icon: const Icon(
                        Icons.edit_outlined,
                        size: 14,
                        color: IronColors.textSecondary,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 26,
                    height: 26,
                    child: IconButton(
                      key: Key('entry_delete_${entry.id}'),
                      padding: EdgeInsets.zero,
                      tooltip: 'Eliminar ${entry.itemNameSnapshot}',
                      onPressed: onDelete,
                      icon: const Icon(
                        Icons.close_rounded,
                        size: 15,
                        color: IronColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
