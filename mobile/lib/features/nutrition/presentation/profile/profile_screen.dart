import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:iron_mobile/core/database/app_database.dart';
import 'package:iron_mobile/core/design_system/design_system.dart';
import 'package:iron_mobile/core/errors/error_message.dart';
import 'package:iron_mobile/core/providers/core_providers.dart';
import 'package:iron_mobile/core/router/iron_routes.dart';
import 'package:iron_mobile/features/nutrition/presentation/profile/widgets/goal_height_modal.dart';
import 'package:iron_mobile/features/nutrition/presentation/profile/widgets/profile_field_modal.dart';
import 'package:iron_mobile/features/users/data/user_meal_slots_repository.dart';
import 'package:iron_mobile/features/users/domain/entities/user_entities.dart';
import 'package:iron_mobile/features/users/domain/usecases/nutrition_calculator.dart';
import 'package:iron_mobile/features/users/domain/usecases/unit_converter.dart';
import 'package:iron_mobile/features/users/domain/usecases/user_preferences_defaults.dart';

/// Nutrition "Mi perfil" screen matching `design/nutricion/perfil/perfil.html`.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  static const List<String> _defaultSlotNames = <String>[
    'Desayuno',
    'Media mañana',
    'Comida',
    'Merienda',
    'Post-entreno',
    'Cena',
    'Recena',
    'Comida 8',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
    final weightSummary =
        ref.watch(weightHistorySummaryStreamProvider(userId)).valueOrNull ??
            const WeightHistorySummary(items: <WeightEntryEntity>[]);
    final persistedSlots =
        ref.watch(userMealSlotsStreamProvider(userId)).valueOrNull ??
            const <UserMealSlotEntity>[];

    if (profile == null) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: IronColors.hero),
        ),
      );
    }

    final effectiveSlots = persistedSlots.length >= 2
        ? persistedSlots
        : _buildFallbackSlots(userId);

    final currentKg =
        profile.currentWeightKg ?? weightSummary.latestKg ?? profile.startWeightKg;
    final startKg = profile.startWeightKg ?? currentKg;
    final goalKg = profile.goalWeightKg ?? currentKg;
    final bmi = (currentKg != null && profile.heightCm != null)
        ? NutritionCalculator.calculateBmi(
            weightKg: currentKg,
            heightCm: profile.heightCm!,
          )
        : profile.bmi;

    final sparklineValues = weightSummary.items.reversed
        .take(12)
        .map(
          (WeightEntryEntity e) => prefs.weightUnit == WeightUnit.lb
              ? UnitConverter.kgToLb(e.weightKg)
              : e.weightKg,
        )
        .toList(growable: false);
    final effectiveSparkline = sparklineValues.isNotEmpty
        ? sparklineValues
        : (currentKg != null
            ? <double>[
                prefs.weightUnit == WeightUnit.lb
                    ? UnitConverter.kgToLb(currentKg)
                    : currentKg,
              ]
            : const <double>[]);

    final deltaKg = (currentKg != null && startKg != null)
        ? currentKg - startKg
        : null;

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
              title: 'Mi perfil',
              metaText: '@${profile.handle}',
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
                          'PESO ACTUAL',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: IronTypography.kickerUppercase,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: TextButton.icon(
                          onPressed: () =>
                              context.push(IronRoutes.nutritionWeight),
                          style: TextButton.styleFrom(
                            backgroundColor: IronColors.heroSub,
                            foregroundColor: IronColors.accentLime,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            shape: const RoundedRectangleBorder(
                              borderRadius: IronRadii.pillBorder,
                            ),
                          ),
                          icon: const Icon(Icons.show_chart_rounded, size: 15),
                          label: Text(
                            'Ver evolución',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: IronTypography.labelCompact.copyWith(
                              fontSize: 11.5,
                              color: IronColors.accentLime,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          currentKg != null
                              ? UnitConverter.formatWeight(currentKg, prefs)
                              : 'Sin peso',
                          style: IronTypography.displayHeroMetric.tabular.copyWith(
                            fontSize: 34,
                          ),
                        ),
                      ),
                      if (deltaKg != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: IronColors.heroLimeTintBg,
                            borderRadius: IronRadii.pillBorder,
                            border: Border.all(
                              color: IronColors.heroLimeTintBorder,
                            ),
                          ),
                          child: Text(
                            _formatDelta(deltaKg, prefs),
                            style: IronTypography.labelCompact.tabular.copyWith(
                              fontSize: 11.5,
                              color: IronColors.accentLime,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (effectiveSparkline.isNotEmpty)
                    IronSparkline(values: effectiveSparkline)
                  else
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      child: Text(
                        'Registra tu primer peso para activar la gráfica.',
                        style: IronTypography.bodySecondary.copyWith(
                          color: IronColors.textDarkMuted,
                        ),
                      ),
                    ),
                  const SizedBox(height: 12),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: _HeroStatTile(
                          label: 'Inicio',
                          value: startKg != null
                              ? UnitConverter.formatWeight(startKg, prefs)
                              : '—',
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => _openGoalHeightModal(
                            context,
                            profile,
                            prefs,
                          ),
                          child: _HeroStatTile(
                            label: 'Objetivo ✎',
                            value: goalKg != null
                                ? UnitConverter.formatWeight(goalKg, prefs)
                                : 'Definir',
                            accentValue: true,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _HeroStatTile(
                          label: 'IMC',
                          value: bmi != null
                              ? UnitConverter.formatNumber(
                                  bmi,
                                  decimals: 1,
                                  separator: prefs.decimalSeparator,
                                )
                              : '—',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            const Text('Datos personales', style: IronTypography.sectionTitle),
            const SizedBox(height: 10),
            Row(
              children: <Widget>[
                Expanded(
                  child: _PersonalStatCard(
                    label: 'Edad',
                    value: profile.ageYears != null
                        ? '${profile.ageYears} años'
                        : 'Definir',
                    onTap: () => _openFieldModal(
                      context,
                      kind: ProfileEditKind.age,
                      profile: profile,
                      prefs: prefs,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _PersonalStatCard(
                    label: 'Sexo',
                    value: switch (profile.biologicalSex) {
                      BiologicalSex.male => 'Hombre',
                      BiologicalSex.female => 'Mujer',
                      null => 'Definir',
                    },
                    onTap: () => _openFieldModal(
                      context,
                      kind: ProfileEditKind.biologicalSex,
                      profile: profile,
                      prefs: prefs,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _PersonalStatCard(
                    label: 'Altura',
                    value: profile.heightCm != null
                        ? UnitConverter.formatHeight(profile.heightCm!, prefs)
                        : 'Definir',
                    onTap: () => _openFieldModal(
                      context,
                      kind: ProfileEditKind.height,
                      profile: profile,
                      prefs: prefs,
                    ),
                  ),
                ),
              ],
            ),
            if (bmi != null) ...<Widget>[
              const SizedBox(height: 10),
              _BmiGaugeCard(bmi: bmi, separator: prefs.decimalSeparator),
            ],
            const SizedBox(height: 22),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Mis comidas diarias',
                        style: IronTypography.sectionTitle,
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Entre 2 y 8 tomas configurables',
                        style: IronTypography.bodySecondary,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    IronCircleIconButton(
                      icon: Icons.remove_rounded,
                      size: 34,
                      tooltip: 'Quitar comida',
                      onPressed: effectiveSlots.length > 2
                          ? () => _resizeMealSlots(
                                context,
                                ref,
                                userId,
                                effectiveSlots,
                                effectiveSlots.length - 1,
                              )
                          : null,
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        '${effectiveSlots.length}',
                        key: const Key('meal-slots-count'),
                        style: IronTypography.cardTitle.tabular,
                      ),
                    ),
                    IronCircleIconButton(
                      icon: Icons.add_rounded,
                      size: 34,
                      tooltip: 'Añadir comida',
                      onPressed: effectiveSlots.length < 8
                          ? () => _resizeMealSlots(
                                context,
                                ref,
                                userId,
                                effectiveSlots,
                                effectiveSlots.length + 1,
                              )
                          : null,
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),
            IronSurfaceCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Column(
                children: List<Widget>.generate(effectiveSlots.length, (int i) {
                  final slot = effectiveSlots[i];
                  return Column(
                    children: <Widget>[
                      ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: Container(
                          width: 28,
                          height: 28,
                          decoration: const BoxDecoration(
                            color: IronColors.tintOlive,
                            borderRadius: BorderRadius.all(
                              Radius.circular(IronRadii.iconBoxSmall),
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            '${i + 1}',
                            style: IronTypography.labelCompact.tabular.copyWith(
                              color: IronColors.accentOlive,
                            ),
                          ),
                        ),
                        title: Text(
                          slot.name,
                          style: IronTypography.bodyInput.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        trailing: IconButton(
                          tooltip: 'Editar ${slot.name}',
                          icon: const Icon(
                            Icons.edit_outlined,
                            size: 18,
                            color: IronColors.textSecondary,
                          ),
                          onPressed: () => _openFieldModal(
                            context,
                            kind: ProfileEditKind.mealSlotName,
                            profile: profile,
                            prefs: prefs,
                            mealSlots: effectiveSlots,
                            mealSlotIndex: i,
                          ),
                        ),
                      ),
                      if (i < effectiveSlots.length - 1)
                        const Divider(
                          color: IronColors.dividerSubtle,
                          height: 1,
                        ),
                    ],
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<UserMealSlotEntity> _buildFallbackSlots(String userId) {
    const names = <String>['Desayuno', 'Comida', 'Merienda', 'Cena'];
    return List<UserMealSlotEntity>.generate(
      names.length,
      (int i) => UserMealSlotEntity(
        id: '',
        userId: userId,
        slotIndex: i,
        name: names[i],
        version: 0,
        createdAtMs: 0,
        updatedAtMs: 0,
      ),
    );
  }

  Future<void> _resizeMealSlots(
    BuildContext context,
    WidgetRef ref,
    String userId,
    List<UserMealSlotEntity> current,
    int targetCount,
  ) async {
    final clamped = targetCount.clamp(2, 8);
    final drafts = <MealSlotDraft>[];
    for (var i = 0; i < clamped; i++) {
      if (i < current.length) {
        drafts.add(
          MealSlotDraft(
            id: current[i].id.isEmpty ? null : current[i].id,
            slotIndex: i,
            name: current[i].name,
          ),
        );
      } else {
        drafts.add(
          MealSlotDraft(
            slotIndex: i,
            name: _defaultSlotNames[i],
          ),
        );
      }
    }

    try {
      await ref
          .read(userMealSlotsRepositoryProvider)
          .replaceMealSlots(userId, drafts);
      if (context.mounted) {
        showIronToast(context, 'Comidas diarias actualizadas ($clamped)');
      }
    } on Object catch (err) {
      if (context.mounted) {
        showIronToast(context, describeUiError(err));
      }
    }
  }

  void _openGoalHeightModal(
    BuildContext context,
    UserProfileEntity profile,
    UserPreferencesEntity prefs,
  ) {
    showIronCenterModal<bool>(
      context: context,
      builder: (_) => GoalHeightModal(profile: profile, preferences: prefs),
    );
  }

  void _openFieldModal(
    BuildContext context, {
    required ProfileEditKind kind,
    required UserProfileEntity profile,
    required UserPreferencesEntity prefs,
    List<UserMealSlotEntity> mealSlots = const <UserMealSlotEntity>[],
    int? mealSlotIndex,
  }) {
    showIronCenterModal<void>(
      context: context,
      builder: (_) => ProfileFieldModal(
        kind: kind,
        profile: profile,
        preferences: prefs,
        mealSlots: mealSlots,
        mealSlotIndex: mealSlotIndex,
      ),
    );
  }

  String _formatDelta(double deltaKg, UserPreferencesEntity prefs) {
    final val = prefs.weightUnit == WeightUnit.lb
        ? UnitConverter.kgToLb(deltaKg)
        : deltaKg;
    final unit = prefs.weightUnit == WeightUnit.lb ? 'lb' : 'kg';
    final sign = val > 0.05 ? '+' : '';
    final formatted = UnitConverter.formatNumber(
      val,
      decimals: 1,
      separator: prefs.decimalSeparator,
    );
    return '$sign$formatted $unit';
  }
}

class _HeroStatTile extends StatelessWidget {
  const _HeroStatTile({
    required this.label,
    required this.value,
    this.accentValue = false,
  });

  final String label;
  final String value;
  final bool accentValue;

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
            style: IronTypography.labelCompact.tabular.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: accentValue ? IronColors.accentLime : IronColors.card,
            ),
          ),
        ],
      ),
    );
  }
}

class _PersonalStatCard extends StatelessWidget {
  const _PersonalStatCard({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: IronRadii.cardBorder,
      onTap: onTap,
      child: IronSurfaceCard(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: IronTypography.bodySecondary.copyWith(fontSize: 11.5),
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(
                  Icons.edit_outlined,
                  size: 13,
                  color: IronColors.textSubtle,
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: IronTypography.cardTitle.tabular.copyWith(fontSize: 14.5),
            ),
          ],
        ),
      ),
    );
  }
}

class _BmiGaugeCard extends StatelessWidget {
  const _BmiGaugeCard({
    required this.bmi,
    required this.separator,
  });

  final double bmi;
  final DecimalSeparator separator;

  @override
  Widget build(BuildContext context) {
    final (String category, Color color) = bmi < 18.5
        ? ('Bajo peso', IronColors.bmiUnderweight)
        : bmi < 25
            ? ('Peso saludable', IronColors.successGreen)
            : bmi < 30
                ? ('Sobrepeso', IronColors.bmiOverweight)
                : ('Obesidad', IronColors.bmiObese);

    final norm = ((bmi - 15.0) / 22.0).clamp(0.0, 1.0);

    return IronSurfaceCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Expanded(
                child: Text(
                  'Índice de Masa Corporal (IMC) · ${UnitConverter.formatNumber(bmi, decimals: 1, separator: separator)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: IronTypography.labelCompact.tabular.copyWith(
                    fontSize: 12.5,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: IronColors.canvas,
                  borderRadius: IronRadii.pillBorder,
                  border: Border.all(color: IronColors.borderCard),
                ),
                child: Text(
                  category,
                  style: IronTypography.labelCompact.copyWith(
                    fontSize: 11,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              return Stack(
                alignment: Alignment.centerLeft,
                children: <Widget>[
                  Container(
                    height: 8,
                    decoration: const BoxDecoration(
                      borderRadius: IronRadii.pillBorder,
                      gradient: LinearGradient(
                        colors: <Color>[
                          IronColors.bmiUnderweight,
                          IronColors.successGreen,
                          IronColors.bmiOverweight,
                          IronColors.bmiObese,
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    left: (constraints.maxWidth - 12) * norm,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: IronColors.card,
                        shape: BoxShape.circle,
                        border: Border.all(color: IronColors.hero, width: 2.5),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
