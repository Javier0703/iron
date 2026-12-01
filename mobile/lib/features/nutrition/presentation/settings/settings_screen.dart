import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:iron_mobile/core/database/app_database.dart';
import 'package:iron_mobile/core/design_system/design_system.dart';
import 'package:iron_mobile/core/errors/error_message.dart';
import 'package:iron_mobile/core/providers/core_providers.dart';
import 'package:iron_mobile/core/router/iron_routes.dart';
import 'package:iron_mobile/features/nutrition/presentation/settings/widgets/settings_support_sheets.dart';
import 'package:iron_mobile/features/users/data/user_preferences_repository.dart';
import 'package:iron_mobile/features/users/domain/entities/user_entities.dart';
import 'package:iron_mobile/features/users/domain/usecases/unit_converter.dart';
import 'package:iron_mobile/features/users/domain/usecases/user_preferences_defaults.dart';

enum _UnitSystemPreset {
  metric,
  imperial,
  custom,
}

/// Base Configuration screen matching `design/nutricion/configuracion/configuracion.html`
/// (Sprint 1 scope: Live Metric/Imperial preview, unit persistence, reminders,
/// Sprint 2 library entry cards, and all 5 Support/Legal bottom sheets).
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _savePrefs(
    BuildContext context,
    WidgetRef ref,
    String userId,
    UserPreferencesEntity next,
    String toastMessage,
  ) async {
    try {
      await ref.read(userPreferencesRepositoryProvider).savePreferences(
            userId,
            SaveUserPreferencesInput(
              weightUnit: next.weightUnit,
              heightUnit: next.heightUnit,
              foodUnit: next.foodUnit,
              energyUnit: next.energyUnit,
              waterUnit: next.waterUnit,
              timeFormat: next.timeFormat,
              weekStart: next.weekStart,
              decimalSeparator: next.decimalSeparator,
              defaultWaterStepMl: next.defaultWaterStepMl,
              mealReminderEnabled: next.mealReminderEnabled,
              mealReminderTime: next.mealReminderTime,
              waterReminderEnabled: next.waterReminderEnabled,
              healthSyncEnabled: next.healthSyncEnabled,
            ),
          );
      if (context.mounted) {
        showIronToast(context, toastMessage);
      }
    } on Object catch (err) {
      if (context.mounted) {
        showIronToast(context, describeUiError(err));
      }
    }
  }

  UserPreferencesEntity _copyPrefs(
    UserPreferencesEntity base, {
    WeightUnit? weightUnit,
    HeightUnit? heightUnit,
    FoodUnit? foodUnit,
    EnergyUnit? energyUnit,
    WaterUnit? waterUnit,
    TimeFormat? timeFormat,
    WeekStart? weekStart,
    DecimalSeparator? decimalSeparator,
    bool? mealReminderEnabled,
    String? mealReminderTime,
    bool? waterReminderEnabled,
    bool? healthSyncEnabled,
  }) {
    return UserPreferencesEntity(
      id: base.id,
      userId: base.userId,
      weightUnit: weightUnit ?? base.weightUnit,
      heightUnit: heightUnit ?? base.heightUnit,
      foodUnit: foodUnit ?? base.foodUnit,
      energyUnit: energyUnit ?? base.energyUnit,
      waterUnit: waterUnit ?? base.waterUnit,
      timeFormat: timeFormat ?? base.timeFormat,
      weekStart: weekStart ?? base.weekStart,
      decimalSeparator: decimalSeparator ?? base.decimalSeparator,
      defaultWaterStepMl: base.defaultWaterStepMl,
      mealReminderEnabled: mealReminderEnabled ?? base.mealReminderEnabled,
      mealReminderTime: mealReminderTime ?? base.mealReminderTime,
      waterReminderEnabled: waterReminderEnabled ?? base.waterReminderEnabled,
      healthSyncEnabled: healthSyncEnabled ?? base.healthSyncEnabled,
      version: base.version,
      createdAtMs: base.createdAtMs,
      updatedAtMs: base.updatedAtMs,
    );
  }

  _UnitSystemPreset _detectPreset(UserPreferencesEntity prefs) {
    final isMetric = prefs.weightUnit == WeightUnit.kg &&
        prefs.heightUnit == HeightUnit.cm &&
        prefs.foodUnit == FoodUnit.g &&
        prefs.waterUnit == WaterUnit.ml;
    if (isMetric) {
      return _UnitSystemPreset.metric;
    }
    final isImperial = prefs.weightUnit == WeightUnit.lb &&
        prefs.heightUnit == HeightUnit.ftIn &&
        prefs.foodUnit == FoodUnit.oz &&
        prefs.waterUnit == WaterUnit.flOz;
    if (isImperial) {
      return _UnitSystemPreset.imperial;
    }
    return _UnitSystemPreset.custom;
  }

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
    final prefs =
        ref.watch(userPreferencesStreamProvider(userId)).valueOrNull ??
            defaultUserPreferences(userId);
    final preset = _detectPreset(prefs);

    final previewDate = prefs.timeFormat == TimeFormat.h12
        ? '11/26/26 · 9:15 PM'
        : '26/11/26 · 21:15';
    final previewWeek =
        prefs.weekStart == WeekStart.sunday ? 'Domingo' : 'Lunes';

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
            const IronScreenHeader(
              title: 'Configuración',
              metaText: 'Nutrición y app',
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
                          'VISTA PREVIA EN DIRECTO',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: IronTypography.kickerUppercase,
                        ),
                      ),
                      const SizedBox(width: 8),
                      IronSegmentedControl<_UnitSystemPreset>(
                        isDark: true,
                        selected: preset,
                        options: const <IronSegmentOption<_UnitSystemPreset>>[
                          IronSegmentOption<_UnitSystemPreset>(
                            value: _UnitSystemPreset.metric,
                            label: 'Métrico',
                          ),
                          IronSegmentOption<_UnitSystemPreset>(
                            value: _UnitSystemPreset.imperial,
                            label: 'Imperial',
                          ),
                        ],
                        onChanged: (_UnitSystemPreset next) {
                          if (next == _UnitSystemPreset.metric) {
                            _savePrefs(
                              context,
                              ref,
                              userId,
                              _copyPrefs(
                                prefs,
                                weightUnit: WeightUnit.kg,
                                heightUnit: HeightUnit.cm,
                                foodUnit: FoodUnit.g,
                                waterUnit: WaterUnit.ml,
                                energyUnit: EnergyUnit.kcal,
                                timeFormat: TimeFormat.h24,
                                weekStart: WeekStart.monday,
                                decimalSeparator: DecimalSeparator.comma,
                              ),
                              'Sistema Métrico aplicado',
                            );
                          } else {
                            _savePrefs(
                              context,
                              ref,
                              userId,
                              _copyPrefs(
                                prefs,
                                weightUnit: WeightUnit.lb,
                                heightUnit: HeightUnit.ftIn,
                                foodUnit: FoodUnit.oz,
                                waterUnit: WaterUnit.flOz,
                                energyUnit: EnergyUnit.kcal,
                                timeFormat: TimeFormat.h12,
                                weekStart: WeekStart.sunday,
                                decimalSeparator: DecimalSeparator.dot,
                              ),
                              'Sistema Imperial aplicado',
                            );
                          }
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: IronColors.heroSub,
                          borderRadius: IronRadii.pillBorder,
                          border: Border.all(
                            color: IronColors.heroBorderSubtle,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Container(
                              width: 6,
                              height: 6,
                              decoration: const BoxDecoration(
                                color: IronColors.accentLime,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              previewDate,
                              style: IronTypography.labelCompact.tabular
                                  .copyWith(
                                fontSize: 11,
                                color: IronColors.card,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'Semana: $previewWeek',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.end,
                          style: IronTypography.bodySecondary.copyWith(
                            fontSize: 11.5,
                            color: IronColors.textDarkMuted,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: _HeroPreviewCell(
                          label: 'Peso corporal',
                          value: UnitConverter.formatWeight(78.4, prefs),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _HeroPreviewCell(
                          label: 'Altura',
                          value: UnitConverter.formatHeight(179, prefs),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: _HeroPreviewCell(
                          label: 'Energía diaria',
                          value: UnitConverter.formatEnergy(2200, prefs),
                          isLime: true,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _HeroPreviewCell(
                          label: 'Agua',
                          value: UnitConverter.formatWaterMl(1500, prefs),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            const Text('Mi biblioteca', style: IronTypography.sectionTitle),
            const SizedBox(height: 4),
            const Text(
              'Tus alimentos y platos, siempre a mano.',
              style: IronTypography.bodySecondary,
            ),
            const SizedBox(height: 10),
            _LibraryEntryCard(
              icon: Icons.apple_rounded,
              iconBg: IronColors.tintOlive,
              iconColor: IronColors.accentOlive,
              title: 'Mis alimentos',
              badgeLabel: 'Sprint 2',
              badgeBg: IronColors.tintOlive,
              badgeFg: IronColors.accentOlive,
              subtitle: 'Gestiona tus alimentos y sus macros',
              onTap: () => showIronBottomSheet<void>(
                context: context,
                builder: (_) => const LibraryModulePreviewSheet(
                  title: 'Mis alimentos',
                  subtitle: 'Catálogo personalizado de ingredientes',
                  description:
                      'El creador y buscador offline de Mis alimentos (con OpenFoodFacts y códigos de barras) se activa en el Sprint 2.',
                ),
              ),
            ),
            const SizedBox(height: 10),
            _LibraryEntryCard(
              icon: Icons.menu_book_rounded,
              iconBg: IronColors.tintLavender,
              iconColor: IronColors.accentLavenderDark,
              title: 'Mis recetas',
              badgeLabel: 'Sprint 2',
              badgeBg: IronColors.tintLavender,
              badgeFg: IronColors.accentLavenderDark,
              subtitle: 'Agrupa alimentos en tus propios platos',
              onTap: () => showIronBottomSheet<void>(
                context: context,
                builder: (_) => const LibraryModulePreviewSheet(
                  title: 'Mis recetas',
                  subtitle: 'Platos compuestos de un toque',
                  description:
                      'La gestión completa de Mis recetas compuestas por ingredientes se activa junto con el diario nutricional en el Sprint 2.',
                ),
              ),
            ),
            const SizedBox(height: 22),
            const Text('Unidades y formato', style: IronTypography.sectionTitle),
            const SizedBox(height: 4),
            const Text(
              'Todos los cambios se guardan al instante.',
              style: IronTypography.bodySecondary,
            ),
            const SizedBox(height: 10),
            IronSurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Text('Unidades de medida', style: IronTypography.cardTitle),
                  const SizedBox(height: 10),
                  _UnitRow<WeightUnit>(
                    label: 'Peso corporal',
                    selected: prefs.weightUnit,
                    options: const <IronSegmentOption<WeightUnit>>[
                      IronSegmentOption<WeightUnit>(
                        value: WeightUnit.kg,
                        label: 'kg',
                      ),
                      IronSegmentOption<WeightUnit>(
                        value: WeightUnit.lb,
                        label: 'lb',
                      ),
                    ],
                    onChanged: (WeightUnit v) => _savePrefs(
                      context,
                      ref,
                      userId,
                      _copyPrefs(prefs, weightUnit: v),
                      'Preferencia guardada',
                    ),
                  ),
                  _UnitRow<HeightUnit>(
                    label: 'Altura y medidas',
                    selected: prefs.heightUnit,
                    options: const <IronSegmentOption<HeightUnit>>[
                      IronSegmentOption<HeightUnit>(
                        value: HeightUnit.cm,
                        label: 'cm',
                      ),
                      IronSegmentOption<HeightUnit>(
                        value: HeightUnit.ftIn,
                        label: 'ft / in',
                      ),
                    ],
                    onChanged: (HeightUnit v) => _savePrefs(
                      context,
                      ref,
                      userId,
                      _copyPrefs(prefs, heightUnit: v),
                      'Preferencia guardada',
                    ),
                  ),
                  _UnitRow<FoodUnit>(
                    label: 'Alimentos',
                    selected: prefs.foodUnit,
                    options: const <IronSegmentOption<FoodUnit>>[
                      IronSegmentOption<FoodUnit>(value: FoodUnit.g, label: 'g'),
                      IronSegmentOption<FoodUnit>(
                        value: FoodUnit.oz,
                        label: 'oz',
                      ),
                    ],
                    onChanged: (FoodUnit v) => _savePrefs(
                      context,
                      ref,
                      userId,
                      _copyPrefs(prefs, foodUnit: v),
                      'Preferencia guardada',
                    ),
                  ),
                  _UnitRow<WaterUnit>(
                    label: 'Agua y líquidos',
                    selected: prefs.waterUnit,
                    options: const <IronSegmentOption<WaterUnit>>[
                      IronSegmentOption<WaterUnit>(
                        value: WaterUnit.ml,
                        label: 'ml',
                      ),
                      IronSegmentOption<WaterUnit>(
                        value: WaterUnit.flOz,
                        label: 'fl oz',
                      ),
                    ],
                    onChanged: (WaterUnit v) => _savePrefs(
                      context,
                      ref,
                      userId,
                      _copyPrefs(prefs, waterUnit: v),
                      'Preferencia guardada',
                    ),
                  ),
                  _UnitRow<EnergyUnit>(
                    label: 'Energía',
                    showDivider: false,
                    selected: prefs.energyUnit,
                    options: const <IronSegmentOption<EnergyUnit>>[
                      IronSegmentOption<EnergyUnit>(
                        value: EnergyUnit.kcal,
                        label: 'kcal',
                      ),
                      IronSegmentOption<EnergyUnit>(
                        value: EnergyUnit.kj,
                        label: 'kJ',
                      ),
                    ],
                    onChanged: (EnergyUnit v) => _savePrefs(
                      context,
                      ref,
                      userId,
                      _copyPrefs(prefs, energyUnit: v),
                      'Preferencia guardada',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            IronSurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Text('Hora y números', style: IronTypography.cardTitle),
                  const SizedBox(height: 10),
                  _UnitRow<TimeFormat>(
                    label: 'Formato de hora',
                    tabular: true,
                    selected: prefs.timeFormat,
                    options: const <IronSegmentOption<TimeFormat>>[
                      IronSegmentOption<TimeFormat>(
                        value: TimeFormat.h24,
                        label: '24 h',
                      ),
                      IronSegmentOption<TimeFormat>(
                        value: TimeFormat.h12,
                        label: '12 h',
                      ),
                    ],
                    onChanged: (TimeFormat v) => _savePrefs(
                      context,
                      ref,
                      userId,
                      _copyPrefs(prefs, timeFormat: v),
                      'Preferencia guardada',
                    ),
                  ),
                  _UnitRow<WeekStart>(
                    label: 'Inicio de semana',
                    selected: prefs.weekStart,
                    options: const <IronSegmentOption<WeekStart>>[
                      IronSegmentOption<WeekStart>(
                        value: WeekStart.monday,
                        label: 'Lunes',
                      ),
                      IronSegmentOption<WeekStart>(
                        value: WeekStart.sunday,
                        label: 'Domingo',
                      ),
                    ],
                    onChanged: (WeekStart v) => _savePrefs(
                      context,
                      ref,
                      userId,
                      _copyPrefs(prefs, weekStart: v),
                      'Preferencia guardada',
                    ),
                  ),
                  _UnitRow<DecimalSeparator>(
                    label: 'Separador decimal',
                    tabular: true,
                    showDivider: false,
                    selected: prefs.decimalSeparator,
                    options: const <IronSegmentOption<DecimalSeparator>>[
                      IronSegmentOption<DecimalSeparator>(
                        value: DecimalSeparator.comma,
                        label: '78,4',
                      ),
                      IronSegmentOption<DecimalSeparator>(
                        value: DecimalSeparator.dot,
                        label: '78.4',
                      ),
                    ],
                    onChanged: (DecimalSeparator v) => _savePrefs(
                      context,
                      ref,
                      userId,
                      _copyPrefs(prefs, decimalSeparator: v),
                      'Preferencia guardada',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            const Text(
              'Recordatorios y sincronización',
              style: IronTypography.sectionTitle,
            ),
            const SizedBox(height: 10),
            IronSurfaceCard(
              child: Column(
                children: <Widget>[
                  _ReminderToggleRow(
                    icon: Icons.notifications_none_rounded,
                    iconBg: IronColors.tintOlive,
                    iconColor: IronColors.accentOlive,
                    title: 'Recordatorio de comidas',
                    subtitle: prefs.mealReminderEnabled
                        ? 'Aviso diario a las ${_formatReminderTime(prefs)}'
                        : 'Desactivado',
                    value: prefs.mealReminderEnabled,
                    onChanged: (bool on) => _savePrefs(
                      context,
                      ref,
                      userId,
                      _copyPrefs(prefs, mealReminderEnabled: on),
                      on
                          ? 'Recordatorio de comidas activado'
                          : 'Recordatorio de comidas pausado',
                    ),
                  ),
                  AnimatedSize(
                    duration: IronMotion.drawerExpand,
                    curve: IronMotion.masterCurve,
                    child: prefs.mealReminderEnabled
                        ? Padding(
                            padding: const EdgeInsets.only(top: 10, bottom: 4),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: IronColors.canvas,
                                borderRadius: IronRadii.inputBorder,
                                border: Border.all(color: IronColors.borderCard),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: <Widget>[
                                  const Expanded(
                                    child: Text(
                                      'Hora del aviso principal',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: IronTypography.bodySecondary,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  TextButton(
                                    onPressed: () async {
                                      final parts =
                                          prefs.mealReminderTime.split(':');
                                      final initHour =
                                          int.tryParse(parts.first) ?? 14;
                                      final initMin = parts.length > 1
                                          ? (int.tryParse(parts[1]) ?? 0)
                                          : 0;
                                      final picked = await showTimePicker(
                                        context: context,
                                        initialTime: TimeOfDay(
                                          hour: initHour,
                                          minute: initMin,
                                        ),
                                      );
                                      if (picked != null && context.mounted) {
                                        final hh = picked.hour
                                            .toString()
                                            .padLeft(2, '0');
                                        final mm = picked.minute
                                            .toString()
                                            .padLeft(2, '0');
                                        await _savePrefs(
                                          context,
                                          ref,
                                          userId,
                                          _copyPrefs(
                                            prefs,
                                            mealReminderTime: '$hh:$mm',
                                          ),
                                          'Hora actualizada',
                                        );
                                      }
                                    },
                                    child: Text(
                                      _formatReminderTime(prefs),
                                      style: IronTypography.labelCompact.tabular
                                          .copyWith(
                                        color: IronColors.accentOlive,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                  const Divider(color: IronColors.dividerSubtle, height: 22),
                  _ReminderToggleRow(
                    icon: Icons.water_drop_outlined,
                    iconBg: IronColors.waterBg,
                    iconColor: IronColors.waterAccent,
                    title: 'Aviso de hidratación',
                    subtitle: 'Recordatorio cada 2 horas',
                    value: prefs.waterReminderEnabled,
                    onChanged: (bool on) => _savePrefs(
                      context,
                      ref,
                      userId,
                      _copyPrefs(prefs, waterReminderEnabled: on),
                      on
                          ? 'Avisos de hidratación activados'
                          : 'Avisos de hidratación desactivados',
                    ),
                  ),
                  const Divider(color: IronColors.dividerSubtle, height: 22),
                  _ReminderToggleRow(
                    icon: Icons.favorite_border_rounded,
                    iconBg: IronColors.tintLavender,
                    iconColor: IronColors.accentLavenderDark,
                    title: 'Sincronizar con Salud',
                    subtitle: prefs.healthSyncEnabled
                        ? 'Apple Salud / Health Connect'
                        : 'Sincronización pausada',
                    value: prefs.healthSyncEnabled,
                    onChanged: (bool on) => _savePrefs(
                      context,
                      ref,
                      userId,
                      _copyPrefs(prefs, healthSyncEnabled: on),
                      on
                          ? 'Sincronización con Salud activa'
                          : 'Sincronización con Salud pausada',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            const Text(
              'Soporte e información',
              style: IronTypography.sectionTitle,
            ),
            const SizedBox(height: 10),
            IronSurfaceCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              child: Column(
                children: <Widget>[
                  _SupportRow(
                    icon: Icons.mail_outline_rounded,
                    iconBg: IronColors.tintOlive,
                    iconColor: IronColors.accentOlive,
                    title: 'Contactar con soporte',
                    subtitle: 'soporte@ironapp.fit · Respuesta en 24 h',
                    onTap: () => showIronBottomSheet<void>(
                      context: context,
                      builder: (_) => const SupportContactSheet(),
                    ),
                  ),
                  const Divider(color: IronColors.dividerSubtle, height: 1),
                  _SupportRow(
                    icon: Icons.error_outline_rounded,
                    iconBg: IronColors.tintOlive,
                    iconColor: IronColors.accentOlive,
                    title: 'Informar de un problema',
                    subtitle: 'Reporta un fallo o error de cálculo',
                    onTap: () => showIronBottomSheet<void>(
                      context: context,
                      builder: (_) => const BugReportSheet(),
                    ),
                  ),
                  const Divider(color: IronColors.dividerSubtle, height: 1),
                  _SupportRow(
                    icon: Icons.lightbulb_outline_rounded,
                    iconBg: IronColors.tintLavender,
                    iconColor: IronColors.accentLavenderDark,
                    title: 'Sugerir una mejora',
                    subtitle: 'Cuéntanos qué función te gustaría ver',
                    onTap: () => showIronBottomSheet<void>(
                      context: context,
                      builder: (_) => const FeatureIdeaSheet(),
                    ),
                  ),
                  const Divider(color: IronColors.dividerSubtle, height: 1),
                  _SupportRow(
                    icon: Icons.help_outline_rounded,
                    iconBg: IronColors.waterBg,
                    iconColor: IronColors.waterAccent,
                    title: 'Preguntas frecuentes',
                    subtitle: 'Dudas sobre macros, peso y Salud',
                    onTap: () => showIronBottomSheet<void>(
                      context: context,
                      builder: (_) => const FaqAccordionSheet(),
                    ),
                  ),
                  const Divider(color: IronColors.dividerSubtle, height: 1),
                  _SupportRow(
                    icon: Icons.verified_user_outlined,
                    iconBg: IronColors.tintOlive,
                    iconColor: IronColors.accentOlive,
                    title: 'Privacidad y términos',
                    subtitle: 'Tus datos y condiciones de uso',
                    onTap: () => showIronBottomSheet<void>(
                      context: context,
                      builder: (_) => const SettingsLegalSheet(),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'IRON v1.4.0 · Entrena. Aliméntate. Evoluciona.',
              textAlign: TextAlign.center,
              style: IronTypography.tabBarLabel.tabular.copyWith(
                fontSize: 11.5,
                color: IronColors.textSubtle,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatReminderTime(UserPreferencesEntity prefs) {
    final parts = prefs.mealReminderTime.split(':');
    final hh = int.tryParse(parts.first) ?? 14;
    final mm = parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0;
    if (prefs.timeFormat == TimeFormat.h12) {
      final suffix = hh >= 12 ? 'PM' : 'AM';
      final h12 = hh % 12 == 0 ? 12 : hh % 12;
      return '$h12:${mm.toString().padLeft(2, '0')} $suffix';
    }
    return prefs.mealReminderTime;
  }
}

class _HeroPreviewCell extends StatelessWidget {
  const _HeroPreviewCell({
    required this.label,
    required this.value,
    this.isLime = false,
  });

  final String label;
  final String value;
  final bool isLime;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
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
            style: IronTypography.bodySecondary.copyWith(
              fontSize: 11,
              color: IronColors.textDarkMuted,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: IronTypography.cardTitle.tabular.copyWith(
              fontSize: 15,
              color: isLime ? IronColors.accentLime : IronColors.card,
            ),
          ),
        ],
      ),
    );
  }
}

class _LibraryEntryCard extends StatelessWidget {
  const _LibraryEntryCard({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.badgeLabel,
    required this.badgeBg,
    required this.badgeFg,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String badgeLabel;
  final Color badgeBg;
  final Color badgeFg;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: IronRadii.cardBorder,
      onTap: onTap,
      child: IronSurfaceCard(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: <Widget>[
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: const BorderRadius.all(
                  Radius.circular(IronRadii.iconBox),
                ),
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Flexible(
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: IronTypography.cardTitle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: badgeBg,
                          borderRadius: IronRadii.pillBorder,
                        ),
                        child: Text(
                          badgeLabel,
                          style: IronTypography.labelCompact.tabular.copyWith(
                            fontSize: 10.5,
                            color: badgeFg,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(subtitle, style: IronTypography.bodySecondary),
                ],
              ),
            ),
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: IronColors.canvas,
                shape: BoxShape.circle,
                border: Border.all(color: IronColors.borderCard),
              ),
              child: const Icon(
                Icons.arrow_forward_rounded,
                size: 16,
                color: IronColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UnitRow<T> extends StatelessWidget {
  const _UnitRow({
    required this.label,
    required this.selected,
    required this.options,
    required this.onChanged,
    this.tabular = false,
    this.showDivider = true,
  });

  final String label;
  final T selected;
  final List<IronSegmentOption<T>> options;
  final ValueChanged<T> onChanged;
  final bool tabular;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 7),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Expanded(
                child: Text(
                  label,
                  style: IronTypography.bodyInput.copyWith(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              IronSegmentedControl<T>(
                selected: selected,
                options: options,
                tabular: tabular,
                onChanged: onChanged,
              ),
            ],
          ),
        ),
        if (showDivider)
          const Divider(color: IronColors.dividerSubtle, height: 1),
      ],
    );
  }
}

class _ReminderToggleRow extends StatelessWidget {
  const _ReminderToggleRow({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: iconBg,
            borderRadius: const BorderRadius.all(
              Radius.circular(IronRadii.iconBoxSmall),
            ),
          ),
          child: Icon(icon, color: iconColor, size: 17),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                title,
                style: IronTypography.labelCompact.copyWith(fontSize: 13.5),
              ),
              const SizedBox(height: 1),
              Text(
                subtitle,
                style: IronTypography.bodySecondary.tabular.copyWith(
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
        IronSwitch(
          value: value,
          onChanged: onChanged,
          semanticLabel: title,
        ),
      ],
    );
  }
}

class _SupportRow extends StatelessWidget {
  const _SupportRow({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      onTap: onTap,
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: iconBg,
          borderRadius: const BorderRadius.all(
            Radius.circular(IronRadii.iconBoxSmall),
          ),
        ),
        child: Icon(icon, color: iconColor, size: 17),
      ),
      title: Text(
        title,
        style: IronTypography.labelCompact.copyWith(fontSize: 13.5),
      ),
      subtitle: Text(
        subtitle,
        style: IronTypography.bodySecondary.copyWith(fontSize: 12),
      ),
      trailing: const Icon(
        Icons.chevron_right_rounded,
        color: IronColors.textSubtle,
      ),
    );
  }
}
