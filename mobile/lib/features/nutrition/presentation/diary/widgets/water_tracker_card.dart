import 'package:flutter/material.dart';
import 'package:iron_mobile/core/theme/iron_theme.dart';
import 'package:iron_mobile/features/nutrition/data/water_logs_repository.dart';
import 'package:iron_mobile/features/nutrition/presentation/shared/nutrition_display_formatter.dart';
import 'package:iron_mobile/features/users/domain/entities/user_entities.dart';

/// Hydration card matching `.water-card` from `nutricion.html`:
/// continuous progress bar, ergonomic subtract/add controls, configurable quick
/// step chips (`100–500 ml`), and collapsible custom step drawer (`10–2000 ml`).
class WaterTrackerCard extends StatefulWidget {
  const WaterTrackerCard({
    required this.currentMl,
    required this.targetMl,
    required this.selectedStepMl,
    required this.prefs,
    required this.onStepChanged,
    required this.onAddWater,
    required this.onSubtractWater,
    super.key,
  });

  final int currentMl;
  final int targetMl;
  final int selectedStepMl;
  final UserPreferencesEntity prefs;
  final ValueChanged<int> onStepChanged;
  final VoidCallback onAddWater;
  final VoidCallback onSubtractWater;

  @override
  State<WaterTrackerCard> createState() => _WaterTrackerCardState();
}

class _WaterTrackerCardState extends State<WaterTrackerCard> {
  final TextEditingController _customController = TextEditingController();
  bool _customDrawerOpen = false;
  String? _customError;

  @override
  void dispose() {
    _customController.dispose();
    super.dispose();
  }

  void _toggleCustomDrawer() {
    setState(() {
      _customDrawerOpen = !_customDrawerOpen;
      _customError = null;
      if (_customDrawerOpen &&
          !WaterLogsRepository.quickStepPresetsMl
              .contains(widget.selectedStepMl)) {
        _customController.text = NutritionDisplayFormatter.formatWaterNumber(
          widget.selectedStepMl,
          widget.prefs,
        );
      }
    });
  }

  void _applyCustomStep() {
    final parsed = NutritionDisplayFormatter.parseFlexibleDouble(
      _customController.text,
    );
    if (parsed == null) {
      setState(() => _customError = _rangeErrorMessage());
      return;
    }
    final stepMl = NutritionDisplayFormatter.fromDisplayWater(
      parsed,
      widget.prefs,
    );
    if (stepMl < WaterLogsRepository.minCustomAmountMl ||
        stepMl > WaterLogsRepository.maxCustomAmountMl) {
      setState(() => _customError = _rangeErrorMessage());
      return;
    }

    setState(() {
      _customError = null;
      _customDrawerOpen = false;
    });
    widget.onStepChanged(stepMl);
  }

  String _rangeErrorMessage() {
    final minLabel = NutritionDisplayFormatter.formatWaterMl(
      WaterLogsRepository.minCustomAmountMl,
      widget.prefs,
    );
    final maxLabel = NutritionDisplayFormatter.formatWaterMl(
      WaterLogsRepository.maxCustomAmountMl,
      widget.prefs,
    );
    return 'Introduce una medida entre $minLabel y $maxLabel.';
  }

  @override
  Widget build(BuildContext context) {
    final safeCurrent = widget.currentMl < 0 ? 0 : widget.currentMl;
    final safeTarget = widget.targetMl > 0 ? widget.targetMl : 2500;
    final pctRaw = ((safeCurrent / safeTarget) * 100).round();
    final pctBar = (safeCurrent / safeTarget).clamp(0.0, 1.0);
    final goalMet = safeCurrent >= safeTarget;
    final isPreset =
        WaterLogsRepository.quickStepPresetsMl.contains(widget.selectedStepMl);
    final stepLabel = NutritionDisplayFormatter.formatWaterMl(
      widget.selectedStepMl,
      widget.prefs,
    );

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: const BoxDecoration(
        color: IronColors.waterBg,
        borderRadius: BorderRadius.all(Radius.circular(IronRadii.water)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 42,
                height: 42,
                decoration: const BoxDecoration(
                  color: IronColors.waterIconBg,
                  borderRadius: BorderRadius.all(Radius.circular(13)),
                ),
                child: const Icon(
                  Icons.water_drop_outlined,
                  size: 20,
                  color: IronColors.waterAccent,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Agua',
                      style: IronTypography.cardTitle.copyWith(fontSize: 15),
                    ),
                    const SizedBox(height: 2),
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 5,
                      runSpacing: 2,
                      children: <Widget>[
                        Text(
                          NutritionDisplayFormatter.formatWaterNumber(
                            safeCurrent,
                            widget.prefs,
                          ),
                          style: IronTypography.heroCardTitle.tabular.copyWith(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: IronColors.textPrimary,
                          ),
                        ),
                        Text(
                          '/ ${NutritionDisplayFormatter.formatWaterMl(safeTarget, widget.prefs)}',
                          style: IronTypography.bodySecondary.tabular.copyWith(
                            fontSize: 13,
                            color: IronColors.waterMuted,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                decoration: BoxDecoration(
                  color: goalMet
                      ? IronColors.waterAccent
                      : IronColors.waterIconBg,
                  borderRadius: IronRadii.pillBorder,
                ),
                child: Text(
                  goalMet ? '$pctRaw% ✓' : '$pctRaw%',
                  style: IronTypography.labelCompact.tabular.copyWith(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: goalMet ? IronColors.card : IronColors.waterDark,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          ClipRRect(
            borderRadius: IronRadii.pillBorder,
            child: Container(
              height: 10,
              color: IronColors.waterTrackEmpty,
              alignment: Alignment.centerLeft,
              child: AnimatedFractionallySizedBox(
                duration: IronMotion.sheetTransition,
                curve: IronMotion.masterCurve,
                widthFactor: pctBar,
                child: Container(
                  height: 10,
                  decoration: const BoxDecoration(
                    color: IronColors.waterAccent,
                    borderRadius: IronRadii.pillBorder,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              Expanded(
                child: Opacity(
                  opacity: safeCurrent <= 0 ? 0.42 : 1.0,
                  child: Material(
                    color: IronColors.waterButtonSubBg,
                    shape: const RoundedRectangleBorder(
                      borderRadius: IronRadii.pillBorder,
                      side: BorderSide(
                        color: IronColors.waterButtonSubBorder,
                        width: 1.2,
                      ),
                    ),
                    child: InkWell(
                      key: const Key('water_sub_btn'),
                      borderRadius: IronRadii.pillBorder,
                      onTap: safeCurrent > 0 ? widget.onSubtractWater : null,
                      child: SizedBox(
                        height: 42,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: <Widget>[
                              const Icon(
                                Icons.remove_rounded,
                                size: 16,
                                color: IronColors.waterDark,
                              ),
                              const SizedBox(width: 5),
                              Flexible(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    stepLabel,
                                    maxLines: 1,
                                    style: IronTypography.labelCompact.tabular
                                        .copyWith(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      color: IronColors.waterDark,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: DecoratedBox(
                  decoration: const BoxDecoration(
                    borderRadius: IronRadii.pillBorder,
                    boxShadow: IronShadows.cardSubtle,
                  ),
                  child: Material(
                    color: IronColors.card,
                    borderRadius: IronRadii.pillBorder,
                    child: InkWell(
                      key: const Key('water_add_btn'),
                      borderRadius: IronRadii.pillBorder,
                      onTap: widget.onAddWater,
                      child: SizedBox(
                        height: 42,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: <Widget>[
                              const Icon(
                                Icons.add_rounded,
                                size: 16,
                                color: IronColors.textPrimary,
                              ),
                              const SizedBox(width: 5),
                              Flexible(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    stepLabel,
                                    maxLines: 1,
                                    style: IronTypography.labelCompact.tabular
                                        .copyWith(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      color: IronColors.textPrimary,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.only(top: 12),
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: IronColors.waterDivider),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Flexible(
                      child: Text(
                        'Medida',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: IronTypography.labelCompact.copyWith(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: IronColors.waterMuted,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'Paso: $stepLabel',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: IronTypography.labelCompact.tabular.copyWith(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: IronColors.waterDark,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: <Widget>[
                    for (final presetMl
                        in WaterLogsRepository.quickStepPresetsMl)
                      _WaterChip(
                        key: Key('water_chip_$presetMl'),
                        label: NutritionDisplayFormatter.formatWaterMl(
                          presetMl,
                          widget.prefs,
                        ),
                        isActive:
                            widget.selectedStepMl == presetMl &&
                            !_customDrawerOpen,
                        onTap: () {
                          setState(() {
                            _customDrawerOpen = false;
                            _customError = null;
                          });
                          widget.onStepChanged(presetMl);
                        },
                      ),
                    _WaterChip(
                      key: const Key('water_chip_other'),
                      label: !isPreset ? 'Otra ($stepLabel)' : 'Otra',
                      isActive: !isPreset || _customDrawerOpen,
                      onTap: _toggleCustomDrawer,
                    ),
                  ],
                ),
                AnimatedSize(
                  duration: IronMotion.drawerExpand,
                  curve: IronMotion.masterCurve,
                  alignment: Alignment.topCenter,
                  child: _customDrawerOpen
                      ? Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              Row(
                                children: <Widget>[
                                  Expanded(
                                    child: Container(
                                      height: 38,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 11,
                                      ),
                                      decoration: BoxDecoration(
                                        color: IronColors.card,
                                        borderRadius: const BorderRadius.all(
                                          Radius.circular(12),
                                        ),
                                        border: Border.all(
                                          color:
                                              IronColors.waterButtonSubBorder,
                                          width: 1.2,
                                        ),
                                      ),
                                      child: Row(
                                        children: <Widget>[
                                          Expanded(
                                            child: TextField(
                                              key: const Key(
                                                'water_custom_input',
                                              ),
                                              controller: _customController,
                                              keyboardType: const TextInputType
                                                  .numberWithOptions(
                                                decimal: true,
                                              ),
                                              textInputAction:
                                                  TextInputAction.done,
                                              onSubmitted: (_) =>
                                                  _applyCustomStep(),
                                              style: IronTypography
                                                  .bodyInput.tabular
                                                  .copyWith(
                                                fontSize: 13.5,
                                                fontWeight: FontWeight.w700,
                                              ),
                                              decoration: InputDecoration(
                                                hintText: 'Ej. 350',
                                                hintStyle: IronTypography
                                                    .bodySecondary
                                                    .copyWith(
                                                  color: IronColors
                                                      .waterPlaceholder,
                                                ),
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
                                            NutritionDisplayFormatter
                                                .waterUnitLabel(widget.prefs),
                                            style: IronTypography.labelCompact
                                                .copyWith(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w700,
                                              color: IronColors.waterMuted,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Material(
                                    color: IronColors.waterAccent,
                                    borderRadius: const BorderRadius.all(
                                      Radius.circular(12),
                                    ),
                                    child: InkWell(
                                      key: const Key('water_custom_apply'),
                                      borderRadius: const BorderRadius.all(
                                        Radius.circular(12),
                                      ),
                                      onTap: _applyCustomStep,
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 14,
                                          vertical: 10,
                                        ),
                                        child: Text(
                                          'Aplicar',
                                          style: IronTypography.labelCompact
                                              .copyWith(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w700,
                                            color: IronColors.card,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              if (_customError != null) ...<Widget>[
                                const SizedBox(height: 6),
                                Text(
                                  _customError!,
                                  style: IronTypography.labelCompact.copyWith(
                                    fontSize: 11,
                                    color: IronColors.danger,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WaterChip extends StatelessWidget {
  const _WaterChip({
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
      color: isActive ? IronColors.waterAccent : IronColors.waterChipBg,
      shape: RoundedRectangleBorder(
        borderRadius: IronRadii.pillBorder,
        side: BorderSide(
          color:
              isActive ? IronColors.waterAccent : IronColors.waterChipBorder,
        ),
      ),
      child: InkWell(
        borderRadius: IronRadii.pillBorder,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Text(
            label,
            style: IronTypography.labelCompact.tabular.copyWith(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: isActive ? IronColors.card : IronColors.waterDark,
            ),
          ),
        ),
      ),
    );
  }
}
