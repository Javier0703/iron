import 'package:flutter/material.dart';

import 'package:iron_mobile/core/design_system/design_system.dart';
import 'package:iron_mobile/features/users/domain/entities/user_entities.dart';
import 'package:iron_mobile/features/users/domain/usecases/nutrition_calculator.dart';
import 'package:iron_mobile/features/users/domain/usecases/unit_converter.dart';

final class CalorieCalculatorResult {
  const CalorieCalculatorResult({
    required this.targetKcal,
    required this.maintenanceKcal,
    required this.bmrKcal,
    required this.exerciseDaysPerWeek,
    required this.goalDeltaPct,
  });

  final int targetKcal;
  final int maintenanceKcal;
  final int bmrKcal;
  final int exerciseDaysPerWeek;
  final double goalDeltaPct;
}

/// Interactive Mifflin-St Jeor caloric calculator bottom sheet aligned 1:1
/// with `design/nutricion/objetivos/objetivos.html` and backend `mifflin.go`.
class CalorieCalculatorSheet extends StatefulWidget {
  const CalorieCalculatorSheet({
    required this.initialWeightKg,
    required this.initialHeightCm,
    required this.initialAgeYears,
    required this.initialSex,
    required this.initialExerciseDays,
    required this.initialGoalDeltaPct,
    required this.preferences,
    required this.onApply,
    super.key,
  });

  final double initialWeightKg;
  final double initialHeightCm;
  final int initialAgeYears;
  final BiologicalSex initialSex;
  final int initialExerciseDays;
  final double initialGoalDeltaPct;
  final UserPreferencesEntity preferences;
  final ValueChanged<CalorieCalculatorResult> onApply;

  @override
  State<CalorieCalculatorSheet> createState() => _CalorieCalculatorSheetState();
}

class _CalorieCalculatorSheetState extends State<CalorieCalculatorSheet> {
  late double _weightKg;
  late double _heightCm;
  late int _ageYears;
  late BiologicalSex _sex;
  late int _exerciseDays;
  late double _goalDeltaPct;
  int _manualFineOffsetKcal = 0;
  bool _profileDrawerOpen = false;

  late final TextEditingController _weightCtrl;
  late final TextEditingController _heightCtrl;
  late final TextEditingController _ageCtrl;

  bool get _isImperialWeight => widget.preferences.weightUnit == WeightUnit.lb;

  @override
  void initState() {
    super.initState();
    _weightKg = widget.initialWeightKg.clamp(20.0, 400.0);
    _heightCm = widget.initialHeightCm.clamp(80.0, 260.0);
    _ageYears = widget.initialAgeYears.clamp(13, 120);
    _sex = widget.initialSex;
    _exerciseDays = widget.initialExerciseDays.clamp(1, 7);
    _goalDeltaPct = widget.initialGoalDeltaPct.clamp(-25.0, 25.0);

    _weightCtrl = TextEditingController(
      text: (_isImperialWeight ? UnitConverter.kgToLb(_weightKg) : _weightKg)
          .toStringAsFixed(1),
    );
    _heightCtrl = TextEditingController(text: _heightCm.round().toString());
    _ageCtrl = TextEditingController(text: _ageYears.toString());
  }

  @override
  void dispose() {
    _weightCtrl.dispose();
    _heightCtrl.dispose();
    _ageCtrl.dispose();
    super.dispose();
  }

  void _syncProfileFromInputs() {
    final wParsed =
        double.tryParse(_weightCtrl.text.trim().replaceAll(',', '.'));
    final hParsed =
        double.tryParse(_heightCtrl.text.trim().replaceAll(',', '.'));
    final aParsed = int.tryParse(_ageCtrl.text.trim());

    setState(() {
      if (wParsed != null) {
        final kg = _isImperialWeight ? UnitConverter.lbToKg(wParsed) : wParsed;
        if (kg >= 20 && kg <= 400) {
          _weightKg = kg;
        }
      }
      if (hParsed != null && hParsed >= 80 && hParsed <= 260) {
        _heightCm = hParsed;
      }
      if (aParsed != null && aParsed >= 13 && aParsed <= 120) {
        _ageYears = aParsed;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final bmrKcal = NutritionCalculator.calculateMifflinStJeorBmr(
          weightKg: _weightKg,
          heightCm: _heightCm,
          ageYears: _ageYears,
          sex: _sex,
        ) ??
        1650;
    final maintenanceKcal = NutritionCalculator.calculateMaintenanceKcal(
      bmrKcal: bmrKcal,
      exerciseDaysPerWeek: _exerciseDays,
    );
    final rawTarget = NutritionCalculator.calculateTargetKcal(
      maintenanceKcal: maintenanceKcal,
      goalDeltaPct: _goalDeltaPct,
    );
    final targetKcal = NutritionCalculator.clampKcal(
      rawTarget + _manualFineOffsetKcal,
    );

    final diffKcal = targetKcal - maintenanceKcal;
    final weeklyKg = (diffKcal * 7.0) / 7700.0;
    final paceLabel = _formatWeeklyPace(weeklyKg);
    final signedDeltaPct = _goalDeltaPct.round();
    final deltaPrefix = signedDeltaPct > 0 ? '+' : '';

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const IronSheetHeader(
          title: 'Calculadora calórica',
          subtitle: 'Ecuación Mifflin-St Jeor + actividad semanal',
        ),
        IronSurfaceCard(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              InkWell(
                onTap: () =>
                    setState(() => _profileDrawerOpen = !_profileDrawerOpen),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          const Text(
                            'Datos corporales usados',
                            style: IronTypography.labelCompact,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${UnitConverter.formatWeight(_weightKg, widget.preferences)} · ${UnitConverter.formatHeight(_heightCm, widget.preferences)} · $_ageYears años',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: IronTypography.bodySecondary.tabular.copyWith(
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      _profileDrawerOpen
                          ? Icons.expand_less_rounded
                          : Icons.expand_more_rounded,
                      color: IronColors.textSecondary,
                    ),
                  ],
                ),
              ),
              AnimatedSize(
                duration: IronMotion.drawerExpand,
                curve: IronMotion.masterCurve,
                child: _profileDrawerOpen
                    ? Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Column(
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                Expanded(
                                  child: IronTextField(
                                    label: _isImperialWeight
                                        ? 'Peso (lb)'
                                        : 'Peso (kg)',
                                    controller: _weightCtrl,
                                    tabular: true,
                                    keyboardType:
                                        const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                    onChanged: (_) => _syncProfileFromInputs(),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: IronTextField(
                                    label: 'Altura (cm)',
                                    controller: _heightCtrl,
                                    tabular: true,
                                    keyboardType: TextInputType.number,
                                    onChanged: (_) => _syncProfileFromInputs(),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: IronTextField(
                                    label: 'Edad',
                                    controller: _ageCtrl,
                                    tabular: true,
                                    keyboardType: TextInputType.number,
                                    onChanged: (_) => _syncProfileFromInputs(),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            IronSegmentedControl<BiologicalSex>(
                              isFullWidth: true,
                              selected: _sex,
                              options: const <IronSegmentOption<BiologicalSex>>[
                                IronSegmentOption<BiologicalSex>(
                                  value: BiologicalSex.male,
                                  label: 'Hombre',
                                ),
                                IronSegmentOption<BiologicalSex>(
                                  value: BiologicalSex.female,
                                  label: 'Mujer',
                                ),
                              ],
                              onChanged: (BiologicalSex s) =>
                                  setState(() => _sex = s),
                            ),
                          ],
                        ),
                      )
                    : const SizedBox.shrink(),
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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  const Expanded(
                    child: Text(
                      'Días de ejercicio semanal',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: IronTypography.labelCompact,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      'TMB ${UnitConverter.formatEnergy(bmrKcal.toDouble(), widget.preferences)} · Mant. ${UnitConverter.formatEnergy(maintenanceKcal.toDouble(), widget.preferences)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.end,
                      style: IronTypography.bodySecondary.tabular.copyWith(
                        fontSize: 11.5,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: List<Widget>.generate(7, (int index) {
                  final day = index + 1;
                  final active = day == _exerciseDays;
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(right: index < 6 ? 6 : 0),
                      child: GestureDetector(
                        onTap: () => setState(() {
                          _exerciseDays = day;
                          _manualFineOffsetKcal = 0;
                        }),
                        child: AnimatedContainer(
                          duration: IronMotion.controlTransition,
                          curve: IronMotion.masterCurve,
                          height: 36,
                          decoration: BoxDecoration(
                            color: active ? IronColors.hero : IronColors.canvas,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: active
                                  ? IronColors.hero
                                  : IronColors.borderCard,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            '$day',
                            style: IronTypography.labelCompact.tabular.copyWith(
                              color: active
                                  ? IronColors.accentLime
                                  : IronColors.textPrimary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  const Expanded(
                    child: Text(
                      'Ajuste sobre mantenimiento',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: IronTypography.labelCompact,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '$deltaPrefix$signedDeltaPct%',
                    style: IronTypography.cardTitle.tabular.copyWith(
                      fontSize: 15,
                      color: IronColors.accentOlive,
                    ),
                  ),
                ],
              ),
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  activeTrackColor: IronColors.hero,
                  inactiveTrackColor: IronColors.trackLightEmpty,
                  thumbColor: IronColors.hero,
                  overlayColor: IronColors.focusRingLime,
                ),
                child: Slider(
                  value: _goalDeltaPct,
                  min: -25,
                  max: 25,
                  divisions: 50,
                  onChanged: (double v) => setState(() {
                    _goalDeltaPct = v.roundToDouble();
                    _manualFineOffsetKcal = 0;
                  }),
                ),
              ),
              Row(
                children: <Widget>[
                  Expanded(
                    child: _GoalPresetChip(
                      label: 'Perder −15%',
                      selected: signedDeltaPct == -15,
                      onTap: () => setState(() {
                        _goalDeltaPct = -15;
                        _manualFineOffsetKcal = 0;
                      }),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: _GoalPresetChip(
                      label: 'Mantener 0%',
                      selected: signedDeltaPct == 0,
                      onTap: () => setState(() {
                        _goalDeltaPct = 0;
                        _manualFineOffsetKcal = 0;
                      }),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: _GoalPresetChip(
                      label: 'Ganar +10%',
                      selected: signedDeltaPct == 10,
                      onTap: () => setState(() {
                        _goalDeltaPct = 10;
                        _manualFineOffsetKcal = 0;
                      }),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        IronHeroCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: <Widget>[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  const Expanded(
                    child: Text(
                      'OBJETIVO CALCULADO',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: IronTypography.kickerUppercase,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: IronColors.heroLimeTintBg,
                        borderRadius: IronRadii.pillBorder,
                        border: Border.all(
                          color: IronColors.heroLimeTintBorder,
                        ),
                      ),
                      child: Text(
                        paceLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: IronTypography.labelCompact.tabular.copyWith(
                          fontSize: 11,
                          color: IronColors.accentLime,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  OutlinedButton(
                    onPressed: () =>
                        setState(() => _manualFineOffsetKcal -= 25),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: IronColors.card,
                      backgroundColor: IronColors.heroSub,
                      side: const BorderSide(color: IronColors.darkBorderMuted),
                      shape: const RoundedRectangleBorder(
                        borderRadius: IronRadii.pillBorder,
                      ),
                    ),
                    child: Text(
                      '−25',
                      style: IronTypography.labelCompact.tabular.copyWith(
                        color: IronColors.card,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          UnitConverter.formatEnergy(
                            targetKcal.toDouble(),
                            widget.preferences,
                          ),
                          maxLines: 1,
                          style: IronTypography.displayHeroMetric.tabular
                              .copyWith(
                            fontSize: 32,
                            color: IronColors.accentLime,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton(
                    onPressed: () =>
                        setState(() => _manualFineOffsetKcal += 25),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: IronColors.card,
                      backgroundColor: IronColors.heroSub,
                      side: const BorderSide(color: IronColors.darkBorderMuted),
                      shape: const RoundedRectangleBorder(
                        borderRadius: IronRadii.pillBorder,
                      ),
                    ),
                    child: Text(
                      '+25',
                      style: IronTypography.labelCompact.tabular.copyWith(
                        color: IronColors.card,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        IronPrimaryCtaButton(
          label:
              'Aplicar ${UnitConverter.formatEnergy(targetKcal.toDouble(), widget.preferences)}',
          onPressed: () {
            widget.onApply(
              CalorieCalculatorResult(
                targetKcal: targetKcal,
                maintenanceKcal: maintenanceKcal,
                bmrKcal: bmrKcal,
                exerciseDaysPerWeek: _exerciseDays,
                goalDeltaPct: _goalDeltaPct,
              ),
            );
            Navigator.of(context).pop();
          },
        ),
      ],
    );
  }

  String _formatWeeklyPace(double weeklyKg) {
    final value = _isImperialWeight
        ? UnitConverter.kgToLb(weeklyKg)
        : weeklyKg;
    final unit = _isImperialWeight ? 'lb/sem' : 'kg/sem';
    if (value.abs() < 0.03) {
      return 'Mantenimiento (0 $unit)';
    }
    final sign = value > 0 ? '+' : '';
    final numStr = UnitConverter.formatNumber(
      value,
      decimals: 2,
      separator: widget.preferences.decimalSeparator,
    );
    return '$sign$numStr $unit';
  }
}

class _GoalPresetChip extends StatelessWidget {
  const _GoalPresetChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: IronMotion.controlTransition,
        curve: IronMotion.masterCurve,
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: selected ? IronColors.hero : IronColors.canvas,
          borderRadius: IronRadii.pillBorder,
          border: Border.all(
            color: selected ? IronColors.hero : IronColors.borderCard,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: IronTypography.labelCompact.tabular.copyWith(
            fontSize: 11,
            color: selected ? IronColors.accentLime : IronColors.textPrimary,
          ),
        ),
      ),
    );
  }
}
