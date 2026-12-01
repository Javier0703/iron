import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:iron_mobile/core/database/app_database.dart';
import 'package:iron_mobile/core/design_system/design_system.dart';
import 'package:iron_mobile/core/router/iron_routes.dart';
import 'package:iron_mobile/features/hub/data/hub_overview_provider.dart';
import 'package:iron_mobile/features/hub/presentation/widgets/account_management_sheet.dart';
import 'package:iron_mobile/features/users/domain/entities/user_entities.dart';
import 'package:iron_mobile/features/users/domain/usecases/unit_converter.dart';
import 'package:iron_mobile/features/users/domain/usecases/user_preferences_defaults.dart';

/// Root Hub screen matching `design/pantalla_principal.html`:
/// Hero Resumen general + reactive Nutrition & Gym cards fed strictly from Drift.
class IronHubScreen extends ConsumerWidget {
  const IronHubScreen({super.key});

  String _initialsFrom(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((String s) => s.isNotEmpty)
        .toList(growable: false);
    if (parts.isEmpty) {
      return 'IR';
    }
    if (parts.length == 1) {
      final first = parts.first;
      return first.substring(0, first.length >= 2 ? 2 : 1).toUpperCase();
    }
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hubAsync = ref.watch(hubOverviewStreamProvider);
    final userRow = ref.watch(primaryUserStreamProvider).valueOrNull;
    final outboxFallback = ref.watch(pendingOutboxCountProvider).valueOrNull ?? 0;

    final overview = hubAsync.valueOrNull;
    final displayName =
        overview?.profile.displayName ?? userRow?.displayName ?? 'Atleta IRON';
    final firstName = displayName.trim().split(' ').first;
    final handle = overview?.profile.handle ?? userRow?.handle ?? 'atleta';
    final prefs =
        overview?.preferences ?? defaultUserPreferences(userRow?.id ?? 'local');

    final consumedKcal = overview?.consumedKcal ?? 0;
    final targetKcal = overview?.targetKcal ?? 2200;
    final kcalPct =
        targetKcal > 0 ? ((consumedKcal / targetKcal) * 100).round().clamp(0, 999) : 0;
    final kcalProgress =
        targetKcal > 0 ? (consumedKcal / targetKcal).clamp(0.0, 1.0) : 0.0;

    final weeklyDone = overview?.weeklyWorkoutCount ?? 0;
    final weeklyTarget = overview?.weeklyWorkoutTarget ?? 5;

    final weightKg =
        overview?.profile.currentWeightKg ?? userRow?.startWeightKg;
    final weightLabel = weightKg != null
        ? UnitConverter.formatWeight(weightKg, prefs)
        : 'Sin registro';
    final deltaKg = overview?.weightDeltaKg;
    final deltaLabel = _formatWeightDelta(deltaKg, prefs);

    final pendingOps = overview?.pendingOutboxCount ?? outboxFallback;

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
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                const IronBrandPill(),
                const SizedBox(width: 8),
                Flexible(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      if (pendingOps > 0) ...<Widget>[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: IronColors.tintOlive,
                            borderRadius: IronRadii.pillBorder,
                            border: Border.all(color: IronColors.borderChipOlive),
                          ),
                          child: Text(
                            'Outbox: $pendingOps',
                            style: IronTypography.labelCompact.tabular.copyWith(
                              fontSize: 11,
                              color: IronColors.accentOlive,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                      if (overview?.profile != null)
                        Flexible(
                          child: Material(
                            color: IronColors.card,
                            shape: const StadiumBorder(
                              side: BorderSide(color: IronColors.borderCard),
                            ),
                            child: InkWell(
                              customBorder: const StadiumBorder(),
                              onTap: () => showIronBottomSheet<void>(
                                context: context,
                                builder: (_) => AccountManagementSheet(
                                  profile: overview!.profile,
                                ),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(5, 5, 12, 5),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: <Widget>[
                                    Container(
                                      width: 28,
                                      height: 28,
                                      decoration: const BoxDecoration(
                                        color: IronColors.hero,
                                        shape: BoxShape.circle,
                                      ),
                                      alignment: Alignment.center,
                                      child: Text(
                                        _initialsFrom(displayName),
                                        style: IronTypography.labelCompact.copyWith(
                                          fontSize: 11,
                                          color: IronColors.accentLime,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Flexible(
                                      child: ConstrainedBox(
                                        constraints: const BoxConstraints(
                                          maxWidth: 112,
                                        ),
                                        child: Text(
                                          '@$handle',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style:
                                              IronTypography.labelCompact.copyWith(
                                            fontSize: 12,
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
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            Text('Hola, $firstName', style: IronTypography.screenTitle),
            const SizedBox(height: 4),
            const Text(
              'Elige por dónde empezar hoy.',
              style: IronTypography.bodySecondary,
            ),
            const SizedBox(height: 18),
            GestureDetector(
              onTap: () => context.push(IronRoutes.summary),
              child: IronHeroCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text('VISIÓN DIARIA', style: IronTypography.kickerUppercase),
                              SizedBox(height: 6),
                              Text('Resumen general', style: IronTypography.heroCardTitle),
                              SizedBox(height: 4),
                              Text(
                                'Calorías, entreno y evolución hoy',
                                style: TextStyle(
                                  fontFamily: IronTypography.fontFamily,
                                  fontSize: 13,
                                  color: IronColors.textDarkMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: IronColors.heroSub,
                            shape: BoxShape.circle,
                            border: Border.all(color: IronColors.heroWhiteBorder),
                          ),
                          child: const Icon(
                            Icons.arrow_forward_rounded,
                            size: 18,
                            color: IronColors.accentLime,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: _HeroMetricBox(
                            label: 'Calorías',
                            value: UnitConverter.formatEnergy(
                              consumedKcal.toDouble(),
                              prefs,
                            ),
                            subValue: '$kcalPct%',
                            highlightSub: true,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _HeroMetricBox(
                            label: 'Entreno',
                            value: '$weeklyDone / $weeklyTarget',
                            subValue: 'días sem.',
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _HeroMetricBox(
                            label: 'Peso',
                            value: weightLabel,
                            subValue: deltaLabel ?? 'Estable',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 22),
            const Text('Tus módulos', style: IronTypography.sectionTitle),
            const SizedBox(height: 12),
            InkWell(
              borderRadius: IronRadii.cardBorder,
              onTap: () => context.go(IronRoutes.nutritionDiary),
              child: IronSurfaceCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Container(
                          width: 46,
                          height: 46,
                          decoration: const BoxDecoration(
                            color: IronColors.tintOlive,
                            borderRadius: BorderRadius.all(
                              Radius.circular(IronRadii.iconBox),
                            ),
                          ),
                          child: const Icon(
                            Icons.restaurant_rounded,
                            color: IronColors.accentOlive,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text('Nutrición', style: IronTypography.cardTitle),
                              SizedBox(height: 2),
                              Text(
                                'Comidas, macros e hidratación',
                                style: IronTypography.bodySecondary,
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.arrow_forward_rounded,
                          color: IronColors.textPrimary,
                          size: 20,
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            '${UnitConverter.formatEnergy(consumedKcal.toDouble(), prefs)} / ${UnitConverter.formatEnergy(targetKcal.toDouble(), prefs)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: IronTypography.labelCompact.tabular.copyWith(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: const BoxDecoration(
                            color: IronColors.waterBg,
                            borderRadius: IronRadii.pillBorder,
                          ),
                          child: Text(
                            UnitConverter.formatWaterMl(
                              overview?.waterMl ?? 0,
                              prefs,
                            ),
                            style: IronTypography.labelCompact.tabular.copyWith(
                              fontSize: 11,
                              color: IronColors.waterDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: IronRadii.pillBorder,
                      child: LinearProgressIndicator(
                        value: kcalProgress,
                        minHeight: 7,
                        backgroundColor: IronColors.trackLightEmpty,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          IronColors.macroProteinBar,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 12,
                      runSpacing: 6,
                      children: <Widget>[
                        _MacroMiniPill(
                          dotColor: IronColors.macroProteinDot,
                          label:
                              'P ${UnitConverter.formatFoodGrams(overview?.consumedProteinG ?? 0, prefs)}',
                        ),
                        _MacroMiniPill(
                          dotColor: IronColors.macroCarbs,
                          label:
                              'C ${UnitConverter.formatFoodGrams(overview?.consumedCarbsG ?? 0, prefs)}',
                        ),
                        _MacroMiniPill(
                          dotColor: IronColors.macroFats,
                          label:
                              'G ${UnitConverter.formatFoodGrams(overview?.consumedFatsG ?? 0, prefs)}',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            InkWell(
              borderRadius: IronRadii.cardBorder,
              onTap: () => context.go(IronRoutes.gymPlan),
              child: IronSurfaceCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Container(
                          width: 46,
                          height: 46,
                          decoration: const BoxDecoration(
                            color: IronColors.tintLavender,
                            borderRadius: BorderRadius.all(
                              Radius.circular(IronRadii.iconBox),
                            ),
                          ),
                          child: const Icon(
                            Icons.fitness_center_rounded,
                            color: IronColors.accentLavenderDark,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text('Gym', style: IronTypography.cardTitle),
                              SizedBox(height: 2),
                              Text(
                                'Rutinas, sesiones y fuerza',
                                style: IronTypography.bodySecondary,
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.arrow_forward_rounded,
                          color: IronColors.textPrimary,
                          size: 20,
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            overview?.latestWorkoutTitle ?? 'Plan semanal activo',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: IronTypography.labelCompact.copyWith(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: (overview?.completedWorkoutToday ?? false)
                                ? IronColors.tintOlive
                                : IronColors.tintLavender,
                            borderRadius: IronRadii.pillBorder,
                          ),
                          child: Text(
                            (overview?.completedWorkoutToday ?? false)
                                ? 'Completado hoy'
                                : 'Sesión pendiente',
                            style: IronTypography.labelCompact.copyWith(
                              fontSize: 11,
                              color: (overview?.completedWorkoutToday ?? false)
                                  ? IronColors.accentOlive
                                  : IronColors.accentLavenderDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Row(
                            children: List<Widget>.generate(5, (int idx) {
                              final filled = idx < weeklyDone;
                              return Expanded(
                                child: Container(
                                  height: 6,
                                  margin: EdgeInsets.only(right: idx < 4 ? 5 : 0),
                                  decoration: BoxDecoration(
                                    color: filled
                                        ? IronColors.accentLavenderDark
                                        : IronColors.trackLightEmpty,
                                    borderRadius: IronRadii.pillBorder,
                                  ),
                                ),
                              );
                            }),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          overview?.latestWorkoutDurationMin != null
                              ? '${overview!.latestWorkoutDurationMin} min'
                              : '$weeklyDone/$weeklyTarget días',
                          style: IronTypography.labelCompact.tabular.copyWith(
                            fontSize: 11.5,
                            color: IronColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String? _formatWeightDelta(double? deltaKg, UserPreferencesEntity prefs) {
    if (deltaKg == null) {
      return null;
    }
    final display = prefs.weightUnit == WeightUnit.lb
        ? UnitConverter.kgToLb(deltaKg)
        : deltaKg;
    final unit = prefs.weightUnit == WeightUnit.lb ? 'lb' : 'kg';
    final sign = display > 0.05 ? '+' : '';
    final formatted = UnitConverter.formatNumber(
      display,
      decimals: 1,
      separator: prefs.decimalSeparator,
    );
    return '$sign$formatted $unit';
  }
}

class _HeroMetricBox extends StatelessWidget {
  const _HeroMetricBox({
    required this.label,
    required this.value,
    required this.subValue,
    this.highlightSub = false,
  });

  final String label;
  final String value;
  final String subValue;
  final bool highlightSub;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: IronColors.heroSub,
        borderRadius: const BorderRadius.all(Radius.circular(IronRadii.subCard)),
        border: Border.all(color: IronColors.heroBorderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: IronTypography.bodySecondary.copyWith(
              fontSize: 11,
              color: IronColors.textDarkMuted,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: IronTypography.cardTitle.tabular.copyWith(
              fontSize: 14,
              color: IronColors.card,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subValue,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: IronTypography.labelCompact.tabular.copyWith(
              fontSize: 11,
              color: highlightSub
                  ? IronColors.accentLime
                  : IronColors.textDarkMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _MacroMiniPill extends StatelessWidget {
  const _MacroMiniPill({
    required this.dotColor,
    required this.label,
  });

  final Color dotColor;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: IronTypography.labelCompact.tabular.copyWith(
            fontSize: 11.5,
            color: IronColors.textSecondary,
          ),
        ),
      ],
    );
  }
}
