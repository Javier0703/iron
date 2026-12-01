import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:iron_mobile/core/database/app_database.dart';
import 'package:iron_mobile/core/design_system/design_system.dart';
import 'package:iron_mobile/core/errors/error_message.dart';
import 'package:iron_mobile/core/providers/core_providers.dart';
import 'package:iron_mobile/features/nutrition/presentation/profile/widgets/goal_height_modal.dart';
import 'package:iron_mobile/features/nutrition/presentation/profile/widgets/weight_entry_modal.dart';
import 'package:iron_mobile/features/users/data/weight_entries_repository.dart';
import 'package:iron_mobile/features/users/domain/entities/user_entities.dart';
import 'package:iron_mobile/features/users/domain/usecases/nutrition_calculator.dart';
import 'package:iron_mobile/features/users/domain/usecases/unit_converter.dart';
import 'package:iron_mobile/features/users/domain/usecases/user_preferences_defaults.dart';

enum _WeightChartRange {
  d7('7D', 7),
  d30('30D', 30),
  d90('90D', 90),
  y1('1A', 365);

  const _WeightChartRange(this.label, this.days);
  final String label;
  final int days;
}

/// Interactive Weight Evolution & Offline Weight Logging screen matching
/// `design/nutricion/perfil/perfil.html`.
class WeightEvolutionScreen extends ConsumerStatefulWidget {
  const WeightEvolutionScreen({super.key});

  @override
  ConsumerState<WeightEvolutionScreen> createState() =>
      _WeightEvolutionScreenState();
}

class _WeightEvolutionScreenState
    extends ConsumerState<WeightEvolutionScreen> {
  final TextEditingController _noteController = TextEditingController();

  _WeightChartRange _range = _WeightChartRange.d30;
  bool _showGoalLine = true;
  bool _showAllHistory = false;
  bool _savingWeight = false;

  String? _hydratedUserId;
  double? _draftWeightKg;
  WeightContextTag _selectedContext = WeightContextTag.fasted;
  DateTime? _selectedDateTime;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  void _stepDraftWeight(double deltaDisplayUnit, UserPreferencesEntity prefs) {
    final currentKg = _draftWeightKg ?? 72.0;
    if (prefs.weightUnit == WeightUnit.lb) {
      final currentLb = UnitConverter.kgToLb(currentKg);
      final nextLb = UnitConverter.roundTo(currentLb + deltaDisplayUnit, 1);
      final nextKg = UnitConverter.lbToKg(nextLb).clamp(20.0, 400.0);
      setState(() => _draftWeightKg = nextKg);
    } else {
      final nextKg = UnitConverter.roundTo(currentKg + deltaDisplayUnit, 1)
          .clamp(20.0, 400.0);
      setState(() => _draftWeightKg = nextKg);
    }
  }

  Future<void> _saveWeight(
    String userId,
    UserPreferencesEntity prefs,
  ) async {
    final clock = ref.read(ironClockProvider);
    final targetDate = _selectedDateTime ?? clock.nowUtc();
    final utcDate = targetDate.toUtc();
    final dateIso = _formatIsoDate(utcDate);
    final weightKg = _draftWeightKg ?? 72.0;

    setState(() => _savingWeight = true);
    try {
      await ref.read(weightEntriesRepositoryProvider).logWeight(
            userId,
            UpsertWeightEntryInput(
              weightKg: weightKg,
              loggedDateIso: dateIso,
              recordedAtMs: utcDate.millisecondsSinceEpoch,
              contextTag: _selectedContext,
              note: _noteController.text.trim(),
            ),
          );
      if (!mounted) {
        return;
      }
      setState(() {
        _savingWeight = false;
        _noteController.clear();
      });
      showIronToast(
        context,
        'Peso guardado: ${UnitConverter.formatWeight(weightKg, prefs)}',
      );
    } on Object catch (err) {
      if (!mounted) {
        return;
      }
      setState(() => _savingWeight = false);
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
    final summary =
        ref.watch(weightHistorySummaryStreamProvider(userId)).valueOrNull ??
            const WeightHistorySummary(items: <WeightEntryEntity>[]);

    if (profile == null) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: IronColors.hero),
        ),
      );
    }

    final nowUtc = ref.read(ironClockProvider).nowUtc();
    final seedWeight =
        summary.latestKg ?? profile.currentWeightKg ?? profile.startWeightKg ?? 72.0;
    if (_hydratedUserId != userId) {
      _hydratedUserId = userId;
      _draftWeightKg = seedWeight;
      _selectedDateTime = null;
      _showAllHistory = false;
      _noteController.clear();
    } else {
      _draftWeightKg ??= seedWeight;
    }
    final selectedDt = _selectedDateTime ?? nowUtc;

    final currentKg = summary.latestKg ?? profile.currentWeightKg ?? seedWeight;
    final startKg = profile.startWeightKg ?? currentKg;
    final goalKg = profile.goalWeightKg;
    final bmi = profile.heightCm != null
        ? NutritionCalculator.calculateBmi(
            weightKg: currentKg,
            heightCm: profile.heightCm!,
          )
        : null;

    final cutoffMs =
        nowUtc.subtract(Duration(days: _range.days)).millisecondsSinceEpoch;
    final rangeItemsDesc = summary.items
        .where((WeightEntryEntity e) => e.recordedAtMs >= cutoffMs)
        .toList(growable: false);
    final chartEntriesAsc = rangeItemsDesc.reversed.toList(growable: false);

    final chartPoints = <IronChartPoint>[];
    for (var i = 0; i < chartEntriesAsc.length; i++) {
      final e = chartEntriesAsc[i];
      final displayVal = prefs.weightUnit == WeightUnit.lb
          ? UnitConverter.kgToLb(e.weightKg)
          : e.weightKg;
      String? deltaLbl;
      if (i > 0) {
        final prev = chartEntriesAsc[i - 1];
        final diff = prefs.weightUnit == WeightUnit.lb
            ? UnitConverter.kgToLb(e.weightKg - prev.weightKg)
            : (e.weightKg - prev.weightKg);
        final sign = diff > 0.05 ? '+' : '';
        final unit = prefs.weightUnit == WeightUnit.lb ? 'lb' : 'kg';
        deltaLbl =
            '$sign${UnitConverter.formatNumber(diff, decimals: 1, separator: prefs.decimalSeparator)} $unit';
      }
      chartPoints.add(
        IronChartPoint(
          value: displayVal,
          label: e.loggedDateIso.substring(5),
          formattedValue: UnitConverter.formatWeight(e.weightKg, prefs),
          deltaLabel: deltaLbl,
          contextLabel: _contextTagLabel(e.contextTag),
        ),
      );
    }

    final rangeWeightsKg = chartEntriesAsc.map((e) => e.weightKg).toList();
    final rangeMinKg = rangeWeightsKg.isNotEmpty
        ? rangeWeightsKg.reduce((double a, double b) => a < b ? a : b)
        : summary.minKg;
    final rangeMaxKg = rangeWeightsKg.isNotEmpty
        ? rangeWeightsKg.reduce((double a, double b) => a > b ? a : b)
        : summary.maxKg;
    final rangeAvgKg = rangeWeightsKg.isNotEmpty
        ? rangeWeightsKg.reduce((double a, double b) => a + b) /
            rangeWeightsKg.length
        : summary.avgKg;

    final progressRatio = _computeGoalProgress(
      startKg: startKg,
      currentKg: currentKg,
      goalKg: goalKg,
    );

    final visibleHistory = _showAllHistory
        ? summary.items
        : summary.items.take(4).toList(growable: false);

    final stepNumber = UnitConverter.formatNumber(
      0.1,
      decimals: 1,
      separator: prefs.decimalSeparator,
    );
    final stepUnit =
        '$stepNumber ${prefs.weightUnit == WeightUnit.lb ? 'lb' : 'kg'}';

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
            IronSubviewTopbar(
              title: 'Peso',
              subtitle: 'Evolución y registro diario',
              onBack: () => context.pop(),
              trailing: TextButton.icon(
                onPressed: () => showIronCenterModal<bool>(
                  context: context,
                  builder: (_) =>
                      GoalHeightModal(profile: profile, preferences: prefs),
                ),
                style: TextButton.styleFrom(
                  backgroundColor: IronColors.card,
                  foregroundColor: IronColors.textPrimary,
                  side: const BorderSide(color: IronColors.borderCard),
                  shape: const RoundedRectangleBorder(
                    borderRadius: IronRadii.pillBorder,
                  ),
                ),
                icon: const Icon(Icons.flag_outlined, size: 15),
                label: Text(
                  'Objetivo',
                  style: IronTypography.labelCompact.copyWith(fontSize: 12),
                ),
              ),
            ),
            const SizedBox(height: 16),
            IronHeroCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      const Expanded(
                        child: Text(
                          'EVOLUCIÓN CORPORAL',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: IronTypography.kickerUppercase,
                        ),
                      ),
                      if (bmi != null) ...<Widget>[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: IronColors.heroSub,
                            borderRadius: IronRadii.pillBorder,
                            border: Border.all(
                              color: IronColors.heroWhiteBorder,
                            ),
                          ),
                          child: Text(
                            'IMC ${UnitConverter.formatNumber(bmi, decimals: 1, separator: prefs.decimalSeparator)}',
                            style: IronTypography.labelCompact.tabular.copyWith(
                              fontSize: 11,
                              color: IronColors.accentLime,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          UnitConverter.formatWeight(currentKg, prefs),
                          style: IronTypography.displayHeroMetric.tabular,
                        ),
                      ),
                      Text(
                        _formatDeltaFromStart(currentKg - startKg, prefs),
                        style: IronTypography.labelCompact.tabular.copyWith(
                          fontSize: 12.5,
                          color: IronColors.accentLime,
                        ),
                      ),
                    ],
                  ),
                  if (goalKg != null) ...<Widget>[
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Flexible(
                          child: Text(
                            'Meta: ${UnitConverter.formatWeight(goalKg, prefs)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: IronTypography.bodySecondary.tabular.copyWith(
                              fontSize: 12,
                              color: IronColors.textDarkMuted,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            '${(progressRatio * 100).round()}% · Restan ${UnitConverter.formatWeight((currentKg - goalKg).abs(), prefs)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.end,
                            style: IronTypography.labelCompact.tabular.copyWith(
                              fontSize: 12,
                              color: IronColors.accentLime,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: IronRadii.pillBorder,
                      child: LinearProgressIndicator(
                        value: progressRatio,
                        minHeight: 7,
                        backgroundColor: IronColors.trackDark,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          IronColors.accentLime,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
            IronSurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      const Text(
                        'Tu evolución',
                        style: IronTypography.cardTitle,
                      ),
                      if (goalKg != null)
                        FilterChip(
                          label: const Text('Meta'),
                          selected: _showGoalLine,
                          selectedColor: IronColors.tintOlive,
                          backgroundColor: IronColors.canvas,
                          checkmarkColor: IronColors.accentOlive,
                          side: BorderSide(
                            color: _showGoalLine
                                ? IronColors.borderChipOlive
                                : IronColors.borderCard,
                          ),
                          labelStyle: IronTypography.labelCompact.copyWith(
                            fontSize: 11,
                            color: _showGoalLine
                                ? IronColors.accentOlive
                                : IronColors.textSecondary,
                          ),
                          onSelected: (bool next) =>
                              setState(() => _showGoalLine = next),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  IronSegmentedControl<_WeightChartRange>(
                    isFullWidth: true,
                    tabular: true,
                    selected: _range,
                    options: _WeightChartRange.values
                        .map(
                          (_WeightChartRange r) =>
                              IronSegmentOption<_WeightChartRange>(
                            value: r,
                            label: r.label,
                          ),
                        )
                        .toList(growable: false),
                    onChanged: (_WeightChartRange next) =>
                        setState(() => _range = next),
                  ),
                  const SizedBox(height: 12),
                  IronEvolutionLineChart(
                    points: chartPoints,
                    goalValue: _showGoalLine && goalKg != null
                        ? (prefs.weightUnit == WeightUnit.lb
                            ? UnitConverter.kgToLb(goalKg)
                            : goalKg)
                        : null,
                    goalLabel: _showGoalLine && goalKg != null
                        ? 'Meta: ${UnitConverter.formatWeight(goalKg, prefs)}'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: IronColors.canvas,
                      borderRadius: IronRadii.inputBorder,
                      border: Border.all(color: IronColors.borderCard),
                    ),
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          child: _SummaryMiniCell(
                            label: 'Mínimo',
                            value: rangeMinKg != null
                                ? UnitConverter.formatWeight(rangeMinKg, prefs)
                                : '—',
                          ),
                        ),
                        Expanded(
                          child: _SummaryMiniCell(
                            label: 'Media',
                            value: rangeAvgKg != null
                                ? UnitConverter.formatWeight(rangeAvgKg, prefs)
                                : '—',
                          ),
                        ),
                        Expanded(
                          child: _SummaryMiniCell(
                            label: 'Máximo',
                            value: rangeMaxKg != null
                                ? UnitConverter.formatWeight(rangeMaxKg, prefs)
                                : '—',
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            IronSurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  const Text(
                    'Registrar peso',
                    style: IronTypography.cardTitle,
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Guarda al instante en local y sincroniza al reconectar.',
                    style: IronTypography.bodySecondary,
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: IronColors.canvas,
                      borderRadius: IronRadii.inputBorder,
                      border: Border.all(color: IronColors.borderCard),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        OutlinedButton(
                          onPressed: () => _stepDraftWeight(-0.1, prefs),
                          style: OutlinedButton.styleFrom(
                            backgroundColor: IronColors.card,
                            foregroundColor: IronColors.textPrimary,
                            side: const BorderSide(color: IronColors.borderCard),
                            shape: const RoundedRectangleBorder(
                              borderRadius: IronRadii.pillBorder,
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                          ),
                          child: Text(
                            '−$stepUnit',
                            style: IronTypography.labelCompact.tabular,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Center(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                UnitConverter.formatWeight(
                                  _draftWeightKg!,
                                  prefs,
                                ),
                                maxLines: 1,
                                style: IronTypography.heroCardTitle.tabular
                                    .copyWith(
                                  fontSize: 24,
                                  color: IronColors.textPrimary,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton(
                          onPressed: () => _stepDraftWeight(0.1, prefs),
                          style: OutlinedButton.styleFrom(
                            backgroundColor: IronColors.card,
                            foregroundColor: IronColors.textPrimary,
                            side: const BorderSide(color: IronColors.borderCard),
                            shape: const RoundedRectangleBorder(
                              borderRadius: IronRadii.pillBorder,
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                          ),
                          child: Text(
                            '+$stepUnit',
                            style: IronTypography.labelCompact.tabular,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: selectedDt.toLocal(),
                              firstDate: DateTime(2020),
                              lastDate: nowUtc.add(const Duration(days: 1)),
                            );
                            if (picked != null && mounted) {
                              setState(() {
                                _selectedDateTime = DateTime.utc(
                                  picked.year,
                                  picked.month,
                                  picked.day,
                                  selectedDt.hour,
                                  selectedDt.minute,
                                );
                              });
                            }
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: IronColors.textPrimary,
                            side: const BorderSide(color: IronColors.borderCard),
                          ),
                          icon: const Icon(Icons.calendar_today_outlined, size: 15),
                          label: Text(
                            _formatIsoDate(selectedDt.toUtc()),
                            style: IronTypography.labelCompact.tabular,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final picked = await showTimePicker(
                              context: context,
                              initialTime: TimeOfDay(
                                hour: selectedDt.hour,
                                minute: selectedDt.minute,
                              ),
                            );
                            if (picked != null && mounted) {
                              setState(() {
                                _selectedDateTime = DateTime.utc(
                                  selectedDt.year,
                                  selectedDt.month,
                                  selectedDt.day,
                                  picked.hour,
                                  picked.minute,
                                );
                              });
                            }
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: IronColors.textPrimary,
                            side: const BorderSide(color: IronColors.borderCard),
                          ),
                          icon: const Icon(Icons.schedule_rounded, size: 15),
                          label: Text(
                            '${selectedDt.hour.toString().padLeft(2, '0')}:${selectedDt.minute.toString().padLeft(2, '0')}',
                            style: IronTypography.labelCompact.tabular,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: WeightContextTag.values.map((WeightContextTag tag) {
                      final active = tag == _selectedContext;
                      return ChoiceChip(
                        label: Text(_contextTagLabel(tag)),
                        selected: active,
                        selectedColor: IronColors.hero,
                        backgroundColor: IronColors.canvas,
                        side: BorderSide(
                          color: active ? IronColors.hero : IronColors.borderCard,
                        ),
                        labelStyle: IronTypography.labelCompact.copyWith(
                          fontSize: 11.5,
                          color: active
                              ? IronColors.accentLime
                              : IronColors.textPrimary,
                        ),
                        onSelected: (_) => setState(() => _selectedContext = tag),
                      );
                    }).toList(growable: false),
                  ),
                  const SizedBox(height: 12),
                  IronTextField(
                    label: 'Nota opcional',
                    controller: _noteController,
                    placeholder: 'Ej. Después de entrenar pierna',
                  ),
                  const SizedBox(height: 14),
                  IronPrimaryCtaButton(
                    label: 'Guardar peso',
                    isLoading: _savingWeight,
                    onPressed: () => _saveWeight(userId, prefs),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            IronSurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          'Últimos registros (${summary.items.length})',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: IronTypography.cardTitle.tabular,
                        ),
                      ),
                      if (summary.items.length > 4)
                        TextButton(
                          onPressed: () => setState(
                            () => _showAllHistory = !_showAllHistory,
                          ),
                          child: Text(
                            _showAllHistory ? 'Ver menos' : 'Ver todos',
                            style: IronTypography.labelCompact.copyWith(
                              color: IronColors.accentOlive,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (visibleHistory.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Text(
                        'Aún no has guardado registros de peso.',
                        style: IronTypography.bodySecondary,
                      ),
                    )
                  else
                    Column(
                      children: List<Widget>.generate(visibleHistory.length, (int i) {
                        final entry = visibleHistory[i];
                        return Column(
                          children: <Widget>[
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              onTap: () => showIronCenterModal<void>(
                                context: context,
                                builder: (_) => WeightEntryModal(
                                  userId: userId,
                                  entry: entry,
                                  preferences: prefs,
                                ),
                              ),
                              title: Text(
                                UnitConverter.formatWeight(entry.weightKg, prefs),
                                style: IronTypography.cardTitle.tabular.copyWith(
                                  fontSize: 15,
                                ),
                              ),
                              subtitle: Text(
                                '${entry.loggedDateIso} · ${_contextTagLabel(entry.contextTag)}${entry.note != null ? ' · ${entry.note}' : ''}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: IronTypography.bodySecondary.tabular
                                    .copyWith(fontSize: 12),
                              ),
                              trailing: const Icon(
                                Icons.edit_outlined,
                                size: 18,
                                color: IronColors.textSecondary,
                              ),
                            ),
                            if (i < visibleHistory.length - 1)
                              const Divider(
                                color: IronColors.dividerSubtle,
                                height: 1,
                              ),
                          ],
                        );
                      }),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  double _computeGoalProgress({
    required double startKg,
    required double currentKg,
    required double? goalKg,
  }) {
    if (goalKg == null) {
      return 0.0;
    }
    final totalDelta = goalKg - startKg;
    if (totalDelta.abs() < 0.01) {
      return (currentKg - goalKg).abs() < 0.01 ? 1.0 : 0.0;
    }
    final progressed =
        totalDelta > 0 ? currentKg - startKg : startKg - currentKg;
    return (progressed / totalDelta.abs()).clamp(0.0, 1.0);
  }

  String _formatDeltaFromStart(double deltaKg, UserPreferencesEntity prefs) {
    final val = prefs.weightUnit == WeightUnit.lb
        ? UnitConverter.kgToLb(deltaKg)
        : deltaKg;
    final unit = prefs.weightUnit == WeightUnit.lb ? 'lb' : 'kg';
    final sign = val > 0.05 ? '+' : '';
    final numStr = UnitConverter.formatNumber(
      val,
      decimals: 1,
      separator: prefs.decimalSeparator,
    );
    return '$sign$numStr $unit vs inicio';
  }

  String _contextTagLabel(WeightContextTag tag) {
    return switch (tag) {
      WeightContextTag.fasted => 'En ayunas',
      WeightContextTag.postWorkout => 'Post-entreno',
      WeightContextTag.morning => 'Mañana',
      WeightContextTag.evening => 'Noche',
      WeightContextTag.other => 'Otro',
    };
  }

  String _formatIsoDate(DateTime utc) {
    final y = utc.year.toString().padLeft(4, '0');
    final m = utc.month.toString().padLeft(2, '0');
    final d = utc.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
}

class _SummaryMiniCell extends StatelessWidget {
  const _SummaryMiniCell({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: IronTypography.bodySecondary.copyWith(fontSize: 11),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: IronTypography.labelCompact.tabular.copyWith(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
