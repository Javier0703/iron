import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:iron_mobile/core/database/app_database.dart';
import 'package:iron_mobile/core/design_system/design_system.dart';
import 'package:iron_mobile/core/errors/error_message.dart';
import 'package:iron_mobile/core/providers/core_providers.dart';
import 'package:iron_mobile/core/router/iron_routes.dart';
import 'package:iron_mobile/features/nutrition/presentation/goals/widgets/calorie_calculator_sheet.dart';
import 'package:iron_mobile/features/users/data/nutrition_goals_repository.dart';
import 'package:iron_mobile/features/users/domain/entities/user_entities.dart';
import 'package:iron_mobile/features/users/domain/usecases/macro_distribution_engine.dart';
import 'package:iron_mobile/features/users/domain/usecases/nutrition_calculator.dart';
import 'package:iron_mobile/features/users/domain/usecases/unit_converter.dart';
import 'package:iron_mobile/features/users/domain/usecases/user_preferences_defaults.dart';

/// Nutrition Goals screen matching `design/nutricion/objetivos/objetivos.html`:
/// ±50 kcal hero, 5 diet presets, 3 macro sliders with strict 100% invariant & lock,
/// water goal, and Mifflin-St Jeor calorie calculator.
class GoalsScreen extends ConsumerStatefulWidget {
  const GoalsScreen({super.key});

  @override
  ConsumerState<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends ConsumerState<GoalsScreen> {
  String? _hydratedUserId;
  int _hydratedUpdatedMs = -1;

  int _targetKcal = 2200;
  int _maintenanceKcal = 2200;
  int? _bmrKcal;
  int _exerciseDaysPerWeek = 4;
  double _goalDeltaPct = 0.0;
  int _waterGoalMl = 2500;
  MacroSplit _macroSplit = MacroDistributionEngine.presetFor(DietType.balanced);
  bool _hasUnsavedChanges = false;
  bool _saving = false;

  void _hydrateIfNeeded(String userId, NutritionGoalsEntity? persisted) {
    final updatedMs = persisted?.updatedAtMs ?? 0;
    if (_hydratedUserId == userId && _hydratedUpdatedMs == updatedMs) {
      return;
    }
    if (_hasUnsavedChanges && _hydratedUserId == userId) {
      return;
    }

    _hydratedUserId = userId;
    _hydratedUpdatedMs = updatedMs;

    if (persisted != null) {
      _targetKcal = persisted.targetKcal;
      _maintenanceKcal = persisted.maintenanceKcal;
      _bmrKcal = persisted.bmrKcal;
      _exerciseDaysPerWeek = persisted.exerciseDaysPerWeek;
      _goalDeltaPct = persisted.goalDeltaPct;
      _waterGoalMl = persisted.waterGoalMl;
      _macroSplit = MacroSplit(
        proteinPct: persisted.proteinPct,
        carbsPct: persisted.carbsPct,
        fatsPct: persisted.fatsPct,
        dietType: persisted.dietType,
        lockedMacro: persisted.lockedMacro,
      );
    } else {
      _targetKcal = 2200;
      _maintenanceKcal = 2200;
      _bmrKcal = null;
      _exerciseDaysPerWeek = 4;
      _goalDeltaPct = 0.0;
      _waterGoalMl = 2500;
      _macroSplit = MacroDistributionEngine.presetFor(DietType.balanced);
    }
    _hasUnsavedChanges = false;
  }

  void _stepKcal(int delta) {
    setState(() {
      _targetKcal = NutritionCalculator.clampKcal(_targetKcal + delta);
      _hasUnsavedChanges = true;
    });
  }

  void _stepWater(int deltaMl) {
    setState(() {
      _waterGoalMl = (_waterGoalMl + deltaMl).clamp(500, 10000);
      _hasUnsavedChanges = true;
    });
  }

  Future<void> _openDirectKcalDialog(UserPreferencesEntity prefs) async {
    final isKj = prefs.energyUnit == EnergyUnit.kj;
    final initialValue = isKj
        ? UnitConverter.kcalToKj(_targetKcal.toDouble()).round()
        : _targetKcal;
    final unitLabel = isKj ? 'kJ' : 'kcal';
    final minVal = isKj ? 3347 : 800;
    final maxVal = isKj ? 41840 : 10000;
    final minText = UnitConverter.formatNumber(
      minVal.toDouble(),
      decimals: 0,
      separator: prefs.decimalSeparator,
    );
    final maxText = UnitConverter.formatNumber(
      maxVal.toDouble(),
      decimals: 0,
      separator: prefs.decimalSeparator,
    );

    final ctrl = TextEditingController(text: initialValue.toString());
    final applied = await showIronCenterModal<int>(
      context: context,
      builder: (BuildContext modalCtx) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            IronSheetHeader(
              title: 'Objetivo energético manual',
              subtitle: 'Introduce un valor entre $minText y $maxText $unitLabel',
            ),
            IronTextField(
              label: 'Energía diaria ($unitLabel)',
              controller: ctrl,
              tabular: true,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            IronPrimaryCtaButton(
              label: 'Aplicar',
              onPressed: () {
                final parsed = int.tryParse(ctrl.text.trim());
                if (parsed == null || parsed < minVal || parsed > maxVal) {
                  showIronToast(
                    modalCtx,
                    'Rango permitido: $minText–$maxText $unitLabel',
                  );
                  return;
                }
                final kcal = isKj
                    ? NutritionCalculator.clampKcal(
                        UnitConverter.kjToKcal(parsed.toDouble()).round(),
                      )
                    : parsed;
                Navigator.of(modalCtx).pop(kcal);
              },
            ),
          ],
        );
      },
    );
    ctrl.dispose();
    if (applied != null && mounted) {
      setState(() {
        _targetKcal = applied;
        _hasUnsavedChanges = true;
      });
    }
  }

  void _openCalculator(
    UserProfileEntity profile,
    UserPreferencesEntity prefs,
  ) {
    showIronBottomSheet<void>(
      context: context,
      builder: (_) => CalorieCalculatorSheet(
        initialWeightKg:
            profile.currentWeightKg ?? profile.startWeightKg ?? 72.0,
        initialHeightCm: profile.heightCm ?? 172.0,
        initialAgeYears: profile.ageYears ?? 28,
        initialSex: profile.biologicalSex ?? BiologicalSex.male,
        initialExerciseDays: _exerciseDaysPerWeek,
        initialGoalDeltaPct: _goalDeltaPct,
        preferences: prefs,
        onApply: (CalorieCalculatorResult result) {
          setState(() {
            _targetKcal = result.targetKcal;
            _maintenanceKcal = result.maintenanceKcal;
            _bmrKcal = result.bmrKcal;
            _exerciseDaysPerWeek = result.exerciseDaysPerWeek;
            _goalDeltaPct = result.goalDeltaPct;
            _hasUnsavedChanges = true;
          });
          showIronToast(
            context,
            'Objetivo aplicado: ${UnitConverter.formatEnergy(result.targetKcal.toDouble(), prefs)}',
          );
        },
      ),
    );
  }

  Future<void> _saveGoals(String userId) async {
    setState(() => _saving = true);
    try {
      await ref.read(nutritionGoalsRepositoryProvider).saveNutritionGoals(
            userId,
            SaveNutritionGoalsInput(
              targetKcal: _targetKcal,
              maintenanceKcal: _maintenanceKcal,
              macroSplit: _macroSplit,
              exerciseDaysPerWeek: _exerciseDaysPerWeek,
              goalDeltaPct: _goalDeltaPct,
              waterGoalMl: _waterGoalMl,
              bmrKcal: _bmrKcal,
            ),
          );
      if (!mounted) {
        return;
      }
      setState(() {
        _saving = false;
        _hasUnsavedChanges = false;
      });
      showIronToast(context, 'Objetivos guardados');
    } on Object catch (err) {
      if (!mounted) {
        return;
      }
      setState(() => _saving = false);
      showIronToast(context, describeUiError(err));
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
    final profile =
        ref.watch(userProfileStreamProvider(userId)).valueOrNull;
    final prefs =
        ref.watch(userPreferencesStreamProvider(userId)).valueOrNull ??
            defaultUserPreferences(userId);
    final persistedGoals =
        ref.watch(nutritionGoalsStreamProvider(userId)).valueOrNull;

    if (profile == null) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: IronColors.hero),
        ),
      );
    }

    _hydrateIfNeeded(userId, persistedGoals);

    final breakdown = NutritionCalculator.calculateMacroGrams(
      targetKcal: _targetKcal,
      proteinPct: _macroSplit.proteinPct,
      carbsPct: _macroSplit.carbsPct,
      fatsPct: _macroSplit.fatsPct,
    );
    final bodyWeightKg =
        profile.currentWeightKg ?? profile.startWeightKg ?? 72.0;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            IronSpacing.screenHorizontal,
            14,
            IronSpacing.screenHorizontal,
            28,
          ),
          children: <Widget>[
            IronModuleHeader(
              moduleLabel: 'Nutrición',
              onBackToHub: () => context.go(IronRoutes.hub),
            ),
            const SizedBox(height: 18),
            IronScreenHeader(
              title: 'Objetivos',
              trailing: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: _hasUnsavedChanges
                      ? IronColors.tintWarm
                      : IronColors.tintOlive,
                  borderRadius: IronRadii.pillBorder,
                  border: Border.all(
                    color: _hasUnsavedChanges
                        ? IronColors.warningBorderLight
                        : IronColors.borderChipOlive,
                  ),
                ),
                child: Text(
                  _hasUnsavedChanges ? 'Sin guardar' : 'Guardado',
                  style: IronTypography.labelCompact.copyWith(
                    fontSize: 11,
                    color: _hasUnsavedChanges
                        ? IronColors.warningWarm
                        : IronColors.accentOlive,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            IronHeroCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      const Expanded(
                        child: Text(
                          'OBJETIVO DIARIO',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: IronTypography.kickerUppercase,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'Mant. ${UnitConverter.formatEnergy(_maintenanceKcal.toDouble(), prefs)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.end,
                          style: IronTypography.bodySecondary.tabular.copyWith(
                            fontSize: 11.5,
                            color: IronColors.textDarkMuted,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      OutlinedButton(
                        onPressed: () => _stepKcal(-50),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: IronColors.card,
                          backgroundColor: IronColors.heroSub,
                          side: const BorderSide(
                            color: IronColors.darkBorderMuted,
                          ),
                          shape: const RoundedRectangleBorder(
                            borderRadius: IronRadii.pillBorder,
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                        ),
                        child: Text(
                          '−50',
                          style: IronTypography.labelCompact.tabular.copyWith(
                            color: IronColors.card,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Center(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: GestureDetector(
                              onTap: () => _openDirectKcalDialog(prefs),
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 8),
                                child: Text(
                                  UnitConverter.formatEnergy(
                                    _targetKcal.toDouble(),
                                    prefs,
                                  ),
                                  style: IronTypography
                                      .displayHeroMetric.tabular
                                      .copyWith(
                                    fontSize: 34,
                                    color: IronColors.accentLime,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      OutlinedButton(
                        onPressed: () => _stepKcal(50),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: IronColors.card,
                          backgroundColor: IronColors.heroSub,
                          side: const BorderSide(
                            color: IronColors.darkBorderMuted,
                          ),
                          shape: const RoundedRectangleBorder(
                            borderRadius: IronRadii.pillBorder,
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                        ),
                        child: Text(
                          '+50',
                          style: IronTypography.labelCompact.tabular.copyWith(
                            color: IronColors.card,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  ClipRRect(
                    borderRadius: IronRadii.pillBorder,
                    child: SizedBox(
                      height: 8,
                      child: Row(
                        children: <Widget>[
                          if (_macroSplit.proteinPct > 0)
                            Expanded(
                              flex: _macroSplit.proteinPct,
                              child: const ColoredBox(
                                color: IronColors.macroProteinBar,
                              ),
                            ),
                          if (_macroSplit.carbsPct > 0)
                            Expanded(
                              flex: _macroSplit.carbsPct,
                              child: const ColoredBox(
                                color: IronColors.macroCarbs,
                              ),
                            ),
                          if (_macroSplit.fatsPct > 0)
                            Expanded(
                              flex: _macroSplit.fatsPct,
                              child: const ColoredBox(
                                color: IronColors.macroFats,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: _HeroMacroBox(
                          label: 'Proteínas',
                          grams: UnitConverter.formatFoodGrams(
                            breakdown.proteinGrams.toDouble(),
                            prefs,
                          ),
                          pct: '${_macroSplit.proteinPct}%',
                          dotColor: IronColors.macroProteinBar,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _HeroMacroBox(
                          label: 'Carbos',
                          grams: UnitConverter.formatFoodGrams(
                            breakdown.carbsGrams.toDouble(),
                            prefs,
                          ),
                          pct: '${_macroSplit.carbsPct}%',
                          dotColor: IronColors.macroCarbs,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _HeroMacroBox(
                          label: 'Grasas',
                          grams: UnitConverter.formatFoodGrams(
                            breakdown.fatsGrams.toDouble(),
                            prefs,
                          ),
                          pct: '${_macroSplit.fatsPct}%',
                          dotColor: IronColors.macroFats,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  IronPrimaryCtaButton(
                    label: 'Calcular objetivo calórico',
                    leadingIcon: Icons.calculate_outlined,
                    onPressed: () => _openCalculator(profile, prefs),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Text('Tipo de dieta', style: IronTypography.sectionTitle),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: DietType.values.map((DietType type) {
                final active = _macroSplit.dietType == type;
                return ChoiceChip(
                  label: Text(_dietLabel(type)),
                  selected: active,
                  selectedColor: IronColors.hero,
                  backgroundColor: IronColors.card,
                  side: BorderSide(
                    color: active ? IronColors.hero : IronColors.borderCard,
                  ),
                  labelStyle: IronTypography.labelCompact.copyWith(
                    fontSize: 12,
                    color: active
                        ? IronColors.accentLime
                        : IronColors.textPrimary,
                  ),
                  onSelected: (_) {
                    setState(() {
                      if (type == DietType.custom) {
                        _macroSplit = MacroSplit(
                          proteinPct: _macroSplit.proteinPct,
                          carbsPct: _macroSplit.carbsPct,
                          fatsPct: _macroSplit.fatsPct,
                          dietType: DietType.custom,
                          lockedMacro: _macroSplit.lockedMacro,
                        );
                      } else {
                        _macroSplit = MacroDistributionEngine.presetFor(type);
                      }
                      _hasUnsavedChanges = true;
                    });
                  },
                );
              }).toList(growable: false),
            ),
            const SizedBox(height: 16),
            IronSurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      const Expanded(
                        child: Text(
                          'Reparto de macronutrientes',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: IronTypography.cardTitle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: IronColors.tintOlive,
                          borderRadius: IronRadii.pillBorder,
                          border: Border.all(color: IronColors.borderChipOlive),
                        ),
                        child: Text(
                          'Total: ${_macroSplit.proteinPct + _macroSplit.carbsPct + _macroSplit.fatsPct}%',
                          style: IronTypography.labelCompact.tabular.copyWith(
                            fontSize: 11,
                            color: IronColors.accentOlive,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _MacroSliderRow(
                    macro: MacroType.protein,
                    label: 'Proteínas',
                    dotColor: IronColors.macroProteinDot,
                    pct: _macroSplit.proteinPct,
                    grams: breakdown.proteinGrams,
                    kcal: breakdown.proteinKcal,
                    bodyWeightKg: bodyWeightKg,
                    prefs: prefs,
                    isLocked: _macroSplit.lockedMacro == MacroType.protein,
                    onToggleLock: () => setState(() {
                      _macroSplit = MacroDistributionEngine.toggleLock(
                        current: _macroSplit,
                        macro: MacroType.protein,
                      );
                      _hasUnsavedChanges = true;
                    }),
                    onChanged: (int v) => setState(() {
                      _macroSplit = MacroDistributionEngine.adjustMacro(
                        current: _macroSplit,
                        changed: MacroType.protein,
                        desiredPct: v,
                      );
                      _hasUnsavedChanges = true;
                    }),
                  ),
                  const Divider(color: IronColors.dividerSubtle, height: 22),
                  _MacroSliderRow(
                    macro: MacroType.carbs,
                    label: 'Carbohidratos',
                    dotColor: IronColors.macroCarbs,
                    pct: _macroSplit.carbsPct,
                    grams: breakdown.carbsGrams,
                    kcal: breakdown.carbsKcal,
                    bodyWeightKg: bodyWeightKg,
                    prefs: prefs,
                    isLocked: _macroSplit.lockedMacro == MacroType.carbs,
                    onToggleLock: () => setState(() {
                      _macroSplit = MacroDistributionEngine.toggleLock(
                        current: _macroSplit,
                        macro: MacroType.carbs,
                      );
                      _hasUnsavedChanges = true;
                    }),
                    onChanged: (int v) => setState(() {
                      _macroSplit = MacroDistributionEngine.adjustMacro(
                        current: _macroSplit,
                        changed: MacroType.carbs,
                        desiredPct: v,
                      );
                      _hasUnsavedChanges = true;
                    }),
                  ),
                  const Divider(color: IronColors.dividerSubtle, height: 22),
                  _MacroSliderRow(
                    macro: MacroType.fats,
                    label: 'Grasas',
                    dotColor: IronColors.macroFats,
                    pct: _macroSplit.fatsPct,
                    grams: breakdown.fatsGrams,
                    kcal: breakdown.fatsKcal,
                    bodyWeightKg: bodyWeightKg,
                    prefs: prefs,
                    isLocked: _macroSplit.lockedMacro == MacroType.fats,
                    onToggleLock: () => setState(() {
                      _macroSplit = MacroDistributionEngine.toggleLock(
                        current: _macroSplit,
                        macro: MacroType.fats,
                      );
                      _hasUnsavedChanges = true;
                    }),
                    onChanged: (int v) => setState(() {
                      _macroSplit = MacroDistributionEngine.adjustMacro(
                        current: _macroSplit,
                        changed: MacroType.fats,
                        desiredPct: v,
                      );
                      _hasUnsavedChanges = true;
                    }),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            IronSurfaceCard(
              backgroundColor: IronColors.waterBg,
              borderColor: IronColors.waterTrackEmpty,
              child: Row(
                children: <Widget>[
                  Container(
                    width: 42,
                    height: 42,
                    decoration: const BoxDecoration(
                      color: IronColors.waterIconBg,
                      borderRadius: BorderRadius.all(
                        Radius.circular(IronRadii.iconBox),
                      ),
                    ),
                    child: const Icon(
                      Icons.water_drop_rounded,
                      color: IronColors.waterAccent,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Meta de hidratación',
                          style: IronTypography.labelCompact.copyWith(
                            color: IronColors.waterDark,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          UnitConverter.formatWaterMl(_waterGoalMl, prefs),
                          style: IronTypography.cardTitle.tabular.copyWith(
                            color: IronColors.waterDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IronCircleIconButton(
                    icon: Icons.remove_rounded,
                    size: 34,
                    tooltip: 'Restar 250 ml',
                    backgroundColor: IronColors.card,
                    foregroundColor: IronColors.waterDark,
                    borderColor: IronColors.waterTrackEmpty,
                    onPressed: _waterGoalMl > 500
                        ? () => _stepWater(-250)
                        : null,
                  ),
                  const SizedBox(width: 8),
                  IronCircleIconButton(
                    icon: Icons.add_rounded,
                    size: 34,
                    tooltip: 'Sumar 250 ml',
                    backgroundColor: IronColors.waterAccent,
                    foregroundColor: IronColors.card,
                    borderColor: IronColors.waterAccent,
                    onPressed: _waterGoalMl < 10000
                        ? () => _stepWater(250)
                        : null,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            IronPrimaryCtaButton(
              label: 'Guardar objetivos',
              leadingIcon: Icons.check_rounded,
              isLoading: _saving,
              onPressed: () => _saveGoals(userId),
            ),
          ],
        ),
      ),
    );
  }

  String _dietLabel(DietType type) {
    return switch (type) {
      DietType.balanced => 'Equilibrada',
      DietType.highProtein => 'Alta en proteína',
      DietType.lowCarb => 'Baja en carbos',
      DietType.ketogenic => 'Cetogénica',
      DietType.custom => 'Personalizada',
    };
  }
}

class _HeroMacroBox extends StatelessWidget {
  const _HeroMacroBox({
    required this.label,
    required this.grams,
    required this.pct,
    required this.dotColor,
  });

  final String label;
  final String grams;
  final String pct;
  final Color dotColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: IronColors.heroSub,
        borderRadius: const BorderRadius.all(Radius.circular(IronRadii.subCard)),
        border: Border.all(color: IronColors.heroBorderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 7,
                height: 7,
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
          const SizedBox(height: 5),
          Text(
            grams,
            style: IronTypography.cardTitle.tabular.copyWith(
              fontSize: 14,
              color: IronColors.card,
            ),
          ),
          Text(
            pct,
            style: IronTypography.labelCompact.tabular.copyWith(
              fontSize: 11,
              color: dotColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _MacroSliderRow extends StatelessWidget {
  const _MacroSliderRow({
    required this.macro,
    required this.label,
    required this.dotColor,
    required this.pct,
    required this.grams,
    required this.kcal,
    required this.bodyWeightKg,
    required this.prefs,
    required this.isLocked,
    required this.onToggleLock,
    required this.onChanged,
  });

  final MacroType macro;
  final String label;
  final Color dotColor;
  final int pct;
  final int grams;
  final int kcal;
  final double bodyWeightKg;
  final UserPreferencesEntity prefs;
  final bool isLocked;
  final VoidCallback onToggleLock;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final perKg = bodyWeightKg > 0 ? grams / bodyWeightKg : 0.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Container(
              width: 9,
              height: 9,
              decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: IronTypography.cardTitle.copyWith(fontSize: 14.5),
              ),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                '${UnitConverter.formatFoodGrams(grams.toDouble(), prefs)} · ${UnitConverter.formatEnergy(kcal.toDouble(), prefs)}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.end,
                style: IronTypography.bodySecondary.tabular.copyWith(
                  fontSize: 11.5,
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              tooltip: isLocked ? 'Desbloquear $label' : 'Bloquear $label',
              onPressed: onToggleLock,
              style: IconButton.styleFrom(
                backgroundColor:
                    isLocked ? IronColors.hero : IronColors.canvas,
                minimumSize: const Size(32, 32),
                padding: EdgeInsets.zero,
              ),
              icon: Icon(
                isLocked ? Icons.lock_rounded : Icons.lock_open_rounded,
                size: 15,
                color: isLocked ? IronColors.accentLime : IronColors.textSubtle,
              ),
            ),
          ],
        ),
        Row(
          children: <Widget>[
            Expanded(
              child: SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  activeTrackColor: dotColor,
                  inactiveTrackColor: IronColors.trackLightEmpty,
                  thumbColor: IronColors.hero,
                  overlayColor: IronColors.focusRingLime,
                ),
                child: Slider(
                  value: pct.toDouble(),
                  min: 0,
                  max: 100,
                  divisions: 100,
                  onChanged: isLocked ? null : (double v) => onChanged(v.round()),
                ),
              ),
            ),
            SizedBox(
              width: 82,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Text(
                    '$pct%',
                    style: IronTypography.cardTitle.tabular.copyWith(
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    '${UnitConverter.formatNumber(perKg, decimals: 1, separator: prefs.decimalSeparator)} g/kg',
                    style: IronTypography.tabBarLabel.tabular.copyWith(
                      fontSize: 10.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}
