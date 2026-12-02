import 'package:flutter/material.dart';
import 'package:iron_mobile/core/design_system/design_system.dart';
import 'package:iron_mobile/features/nutrition/domain/entities/nutrition_entities.dart';
import 'package:iron_mobile/features/nutrition/presentation/diary/widgets/segmented_calorie_ring.dart';
import 'package:iron_mobile/features/nutrition/presentation/shared/nutrition_display_formatter.dart';
import 'package:iron_mobile/features/users/domain/entities/user_entities.dart';

/// Dark Hero Card displaying consumed vs target calories/kJ, remaining pill,
/// 4-arc segmented ring, and macro progress bars.
class CalorieRingHeroCard extends StatelessWidget {
  const CalorieRingHeroCard({
    required this.kicker,
    required this.summary,
    required this.prefs,
    super.key,
  });

  final String kicker;
  final DailyNutritionSummary summary;
  final UserPreferencesEntity prefs;

  @override
  Widget build(BuildContext context) {
    final isOver = summary.isOverKcalGoal;
    final remainingAbsKcal = summary.remainingKcal.abs();
    final remainingText = isOver
        ? 'Has superado ${NutritionDisplayFormatter.formatEnergy(remainingAbsKcal, prefs)}'
        : 'Te quedan ${NutritionDisplayFormatter.formatEnergy(remainingAbsKcal, prefs)}';
    final pctInt = (summary.kcalProgressUnclamped * 100).round();

    return IronHeroCard(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      kicker,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: IronTypography.kickerUppercase,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 7,
                      runSpacing: 2,
                      children: <Widget>[
                        Text(
                          NutritionDisplayFormatter.formatEnergyNumber(
                            summary.totalKcal,
                            prefs,
                          ),
                          style: IronTypography.displayHeroMetric.tabular
                              .copyWith(fontSize: 38),
                        ),
                        Text(
                          '/ ${NutritionDisplayFormatter.formatEnergy(summary.targetKcal.toDouble(), prefs)}',
                          style: IronTypography.bodySecondary.tabular.copyWith(
                            fontSize: 14,
                            color: IronColors.textDarkMuted,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: isOver
                            ? IronColors.heroOverGoalBg
                            : IronColors.heroSub,
                        borderRadius: const BorderRadius.all(
                          Radius.circular(10),
                        ),
                      ),
                      child: Text(
                        remainingText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: IronTypography.labelCompact.tabular.copyWith(
                          fontSize: 12.5,
                          color: isOver
                              ? IronColors.macroFats
                              : IronColors.macroProteinBar,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              SegmentedCalorieRing(
                progress: summary.kcalProgress,
                percentageText: '$pctInt%',
                isOverGoal: isOver,
              ),
            ],
          ),
          Container(
            height: 1,
            margin: const EdgeInsets.symmetric(vertical: 17),
            color: IronColors.heroBorderSubtle,
          ),
          Row(
            children: <Widget>[
              Expanded(
                child: _HeroMacroColumn(
                  label: 'Proteínas',
                  current: summary.totalProteinG,
                  target: summary.targetProteinG,
                  progress: summary.proteinProgress,
                  fillColor: IronColors.macroProteinBar,
                  prefs: prefs,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _HeroMacroColumn(
                  label: 'Carbos',
                  current: summary.totalCarbsG,
                  target: summary.targetCarbsG,
                  progress: summary.carbsProgress,
                  fillColor: IronColors.macroCarbs,
                  prefs: prefs,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _HeroMacroColumn(
                  label: 'Grasas',
                  current: summary.totalFatsG,
                  target: summary.targetFatsG,
                  progress: summary.fatsProgress,
                  fillColor: IronColors.macroFats,
                  prefs: prefs,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroMacroColumn extends StatelessWidget {
  const _HeroMacroColumn({
    required this.label,
    required this.current,
    required this.target,
    required this.progress,
    required this.fillColor,
    required this.prefs,
  });

  final String label;
  final double current;
  final double target;
  final double progress;
  final Color fillColor;
  final UserPreferencesEntity prefs;

  @override
  Widget build(BuildContext context) {
    final curText = NutritionDisplayFormatter.formatDecimalCompact(
      current.roundToDouble(),
      prefs,
      maxDecimals: 0,
    );
    final targetText = NutritionDisplayFormatter.formatDecimalCompact(
      target.roundToDouble(),
      prefs,
      maxDecimals: 0,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: IronTypography.bodySecondary.copyWith(
            fontSize: 11.5,
            color: IronColors.textDarkMuted,
          ),
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            '$curText / $targetText g',
            maxLines: 1,
            style: IronTypography.labelCompact.tabular.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: IronColors.card,
            ),
          ),
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: IronRadii.pillBorder,
          child: Container(
            height: 4.5,
            width: double.infinity,
            color: IronColors.trackDark,
            alignment: Alignment.centerLeft,
            child: AnimatedFractionallySizedBox(
              duration: IronMotion.ringFill,
              curve: IronMotion.masterCurve,
              widthFactor: progress.clamp(0.0, 1.0),
              child: Container(
                height: 4.5,
                decoration: BoxDecoration(
                  color: fillColor,
                  borderRadius: IronRadii.pillBorder,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
