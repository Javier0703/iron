import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:iron_mobile/core/database/app_database.dart';
import 'package:iron_mobile/core/design_system/design_system.dart';
import 'package:iron_mobile/core/errors/error_message.dart';
import 'package:iron_mobile/core/providers/core_providers.dart';
import 'package:iron_mobile/core/router/iron_routes.dart';
import 'package:iron_mobile/features/nutrition/data/nutrition_providers.dart';
import 'package:iron_mobile/features/nutrition/data/water_logs_repository.dart';
import 'package:iron_mobile/features/nutrition/domain/entities/nutrition_entities.dart';
import 'package:iron_mobile/features/nutrition/domain/usecases/daily_nutrition_aggregator.dart';
import 'package:iron_mobile/features/nutrition/presentation/diary/widgets/calorie_ring_hero_card.dart';
import 'package:iron_mobile/features/nutrition/presentation/diary/widgets/meal_slot_card.dart';
import 'package:iron_mobile/features/nutrition/presentation/diary/widgets/water_tracker_card.dart';
import 'package:iron_mobile/features/nutrition/presentation/shared/nutrition_display_formatter.dart';
import 'package:iron_mobile/features/nutrition/presentation/shared/nutrition_route_args.dart';
import 'package:iron_mobile/features/users/domain/entities/user_entities.dart';
import 'package:iron_mobile/features/users/domain/usecases/user_preferences_defaults.dart';

/// Main Nutrition Diary view (`Tu nutrición`) matching `design/nutricion/nutricion/nutricion.html`:
/// date navigation pill, 4-arc hero calorie ring, collapsible meal slots, and hydration tracker.
class NutritionDiaryScreen extends ConsumerStatefulWidget {
  const NutritionDiaryScreen({super.key});

  @override
  ConsumerState<NutritionDiaryScreen> createState() =>
      _NutritionDiaryScreenState();
}

class _NutritionDiaryScreenState extends ConsumerState<NutritionDiaryScreen> {
  late DateTime _selectedDate;
  String? _expandedMealSlotId;
  int _waterStepMl = 250;
  String? _seededSlotsForUserId;

  @override
  void initState() {
    super.initState();
    _selectedDate = NutritionDisplayFormatter.dateOnlyUtc(
      ref.read(ironClockProvider).nowUtc(),
    );
  }

  void _shiftDay(int deltaDays) {
    setState(() {
      _selectedDate = _selectedDate.add(Duration(days: deltaDays));
      _expandedMealSlotId = null;
    });
  }

  void _jumpToToday() {
    final today = NutritionDisplayFormatter.dateOnlyUtc(
      ref.read(ironClockProvider).nowUtc(),
    );
    if (_selectedDate == today) {
      return;
    }
    setState(() {
      _selectedDate = today;
      _expandedMealSlotId = null;
    });
  }

  void _scheduleDefaultSlotsSeedIfNeeded(
    String userId,
    AsyncValue<List<UserMealSlotEntity>> slotsAsync,
  ) {
    if (_seededSlotsForUserId == userId) {
      return;
    }
    final slots = slotsAsync.valueOrNull;
    if (slotsAsync.isLoading || slots == null || slots.isNotEmpty) {
      return;
    }
    _seededSlotsForUserId = userId;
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

  Future<void> _deleteEntry(
    String userId,
    DiaryEntry entry,
  ) async {
    try {
      await ref.read(diaryRepositoryProvider).deleteEntry(userId, entry.id);
      if (mounted) {
        showIronToast(context, 'Eliminado: ${entry.itemNameSnapshot}');
      }
    } catch (err) {
      if (mounted) {
        showIronToast(context, describeUiError(err));
      }
    }
  }

  Future<void> _addWater({
    required String userId,
    required String diaryDateIso,
    required int currentMl,
    required int targetMl,
    required UserPreferencesEntity prefs,
  }) async {
    try {
      final repo = ref.read(waterLogsRepositoryProvider);
      if (_waterStepMl >= WaterLogsRepository.minQuickStepMl &&
          _waterStepMl <= WaterLogsRepository.maxQuickStepMl) {
        await repo.addQuickStep(
          userId: userId,
          diaryDateIso: diaryDateIso,
          stepMl: _waterStepMl,
        );
      } else {
        await repo.addCustomWater(
          userId: userId,
          diaryDateIso: diaryDateIso,
          amountMl: _waterStepMl,
        );
      }
      if (!mounted) {
        return;
      }
      final nextTotal = currentMl + _waterStepMl;
      if (currentMl < targetMl && nextTotal >= targetMl) {
        showIronToast(context, '¡Objetivo diario de hidratación completado!');
      } else {
        final addedLabel = NutritionDisplayFormatter.formatWaterMl(
          _waterStepMl,
          prefs,
        );
        final totalLabel = NutritionDisplayFormatter.formatWaterMl(
          nextTotal,
          prefs,
        );
        showIronToast(context, '+$addedLabel ($totalLabel)');
      }
    } catch (err) {
      if (mounted) {
        showIronToast(context, describeUiError(err));
      }
    }
  }

  Future<void> _subtractWater({
    required String userId,
    required String diaryDateIso,
    required int currentMl,
    required UserPreferencesEntity prefs,
  }) async {
    if (currentMl <= 0) {
      return;
    }
    try {
      final repo = ref.read(waterLogsRepositoryProvider);
      final removedLog =
          _waterStepMl >= WaterLogsRepository.minQuickStepMl &&
                  _waterStepMl <= WaterLogsRepository.maxQuickStepMl
              ? await repo.subtractQuickStep(
                  userId: userId,
                  diaryDateIso: diaryDateIso,
                  stepMl: _waterStepMl,
                )
              : await repo.subtractWater(
                  userId: userId,
                  diaryDateIso: diaryDateIso,
                  amountMl: _waterStepMl,
                );
      if (!mounted || removedLog == null) {
        return;
      }
      final subAbs = removedLog.amountMl.abs();
      final nextTotal = (currentMl - subAbs).clamp(0, 100000);
      final subLabel = NutritionDisplayFormatter.formatWaterMl(subAbs, prefs);
      final totalLabel = NutritionDisplayFormatter.formatWaterMl(
        nextTotal,
        prefs,
      );
      showIronToast(context, '−$subLabel ($totalLabel)');
    } catch (err) {
      if (mounted) {
        showIronToast(context, describeUiError(err));
      }
    }
  }

  void _openFoodPicker(MealSlotNutritionSummary slot, String diaryDateIso) {
    unawaited(
      context.push<void>(
        IronRoutes.nutritionFoodPicker,
        extra: FoodPickerArgs(
          diaryDateIso: diaryDateIso,
          mealSlotId: slot.mealSlotId,
          mealSlotName: slot.mealSlotName,
        ),
      ),
    );
  }

  void _openEditEntry(DiaryEntry entry, String mealSlotName) {
    unawaited(
      context.push<void>(
        IronRoutes.nutritionFoodDetail,
        extra: FoodDetailArgs.editEntry(
          entry: entry,
          mealSlotName: mealSlotName,
        ),
      ),
    );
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
    final today = NutritionDisplayFormatter.dateOnlyUtc(
      ref.watch(ironClockProvider).nowUtc(),
    );
    final diaryDateIso = NutritionDisplayFormatter.toIsoDate(_selectedDate);

    final prefs =
        ref.watch(userPreferencesStreamProvider(userId)).valueOrNull ??
            defaultUserPreferences(userId);
    final slotsAsync = ref.watch(userMealSlotsStreamProvider(userId));
    _scheduleDefaultSlotsSeedIfNeeded(userId, slotsAsync);

    final summaryAsync = ref.watch(
      dailyNutritionSummaryStreamProvider(
        (userId: userId, diaryDateIso: diaryDateIso),
      ),
    );
    final myFoods =
        ref.watch(myFoodsStreamProvider(userId)).valueOrNull ?? const <Food>[];
    final publicFoods =
        ref.watch(publicFoodsCatalogProvider).valueOrNull ?? const <Food>[];

    final foodLabelsById = <String, ServingLabel>{
      for (final f in publicFoods) f.id: f.servingLabel,
      for (final f in myFoods) f.id: f.servingLabel,
    };

    final summary = summaryAsync.valueOrNull ??
        DailyNutritionAggregator.aggregate(
          diaryDateIso: diaryDateIso,
          mealSlots: slotsAsync.valueOrNull ?? const <UserMealSlotEntity>[],
          entries: const <DiaryEntry>[],
          waterLogs: const <WaterLog>[],
        );

    final dateLabel = NutritionDisplayFormatter.formatDiaryDateLabel(
      _selectedDate,
      today,
    );
    final heroKicker = NutritionDisplayFormatter.heroKickerForDate(
      _selectedDate,
      today,
    );
    final diarySubtitle = NutritionDisplayFormatter.diarySubtitleForDate(
      _selectedDate,
      today,
    );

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
            const SizedBox(height: 16),
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    'Tu nutrición',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: IronTypography.screenTitle.copyWith(fontSize: 27),
                  ),
                ),
                const SizedBox(width: 8),
                _DateSelectorPill(
                  label: dateLabel,
                  onPrev: () => _shiftDay(-1),
                  onToday: _jumpToToday,
                  onNext: () => _shiftDay(1),
                ),
              ],
            ),
            const SizedBox(height: 16),
            CalorieRingHeroCard(
              kicker: heroKicker,
              summary: summary,
              prefs: prefs,
            ),
            const SizedBox(height: 22),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                const Flexible(
                  child: Text(
                    'Tus comidas',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: IronTypography.sectionTitle,
                  ),
                ),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    diarySubtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: IronTypography.bodySecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (summary.mealSlots.isEmpty && slotsAsync.isLoading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Center(
                  child: CircularProgressIndicator(color: IronColors.hero),
                ),
              )
            else
              Column(
                children: <Widget>[
                  for (var i = 0; i < summary.mealSlots.length; i++)
                    Padding(
                      padding: EdgeInsets.only(
                        bottom: i == summary.mealSlots.length - 1 ? 0 : 12,
                      ),
                      child: MealSlotCard(
                        summary: summary.mealSlots[i],
                        prefs: prefs,
                        isExpanded:
                            _expandedMealSlotId == summary.mealSlots[i].mealSlotId,
                        foodLabelsById: foodLabelsById,
                        onToggleExpand: () {
                          final id = summary.mealSlots[i].mealSlotId;
                          setState(() {
                            _expandedMealSlotId =
                                _expandedMealSlotId == id ? null : id;
                          });
                        },
                        onAddEntry: () => _openFoodPicker(
                          summary.mealSlots[i],
                          diaryDateIso,
                        ),
                        onEditEntry: (DiaryEntry entry) => _openEditEntry(
                          entry,
                          summary.mealSlots[i].mealSlotName,
                        ),
                        onDeleteEntry: (DiaryEntry entry) =>
                            unawaited(_deleteEntry(userId, entry)),
                      ),
                    ),
                ],
              ),
            const SizedBox(height: 18),
            WaterTrackerCard(
              currentMl: summary.totalWaterMl,
              targetMl: summary.targetWaterMl,
              selectedStepMl: _waterStepMl,
              prefs: prefs,
              onStepChanged: (int nextStepMl) {
                setState(() => _waterStepMl = nextStepMl);
                final formatted = NutritionDisplayFormatter.formatWaterMl(
                  nextStepMl,
                  prefs,
                );
                showIronToast(context, 'Medida ajustada a $formatted');
              },
              onAddWater: () => unawaited(
                _addWater(
                  userId: userId,
                  diaryDateIso: diaryDateIso,
                  currentMl: summary.totalWaterMl,
                  targetMl: summary.targetWaterMl,
                  prefs: prefs,
                ),
              ),
              onSubtractWater: () => unawaited(
                _subtractWater(
                  userId: userId,
                  diaryDateIso: diaryDateIso,
                  currentMl: summary.totalWaterMl,
                  prefs: prefs,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DateSelectorPill extends StatelessWidget {
  const _DateSelectorPill({
    required this.label,
    required this.onPrev,
    required this.onToday,
    required this.onNext,
  });

  final String label;
  final VoidCallback onPrev;
  final VoidCallback onToday;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
      decoration: const BoxDecoration(
        color: IronColors.card,
        borderRadius: IronRadii.pillBorder,
        border: Border.fromBorderSide(
          BorderSide(color: IronColors.borderCard),
        ),
        boxShadow: IronShadows.cardSubtle,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _DateArrowButton(
            key: const Key('diary_prev_day'),
            icon: Icons.chevron_left_rounded,
            tooltip: 'Día anterior',
            onTap: onPrev,
          ),
          GestureDetector(
            onTap: onToday,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                label,
                style: IronTypography.labelCompact.tabular.copyWith(
                  fontSize: 12.5,
                ),
              ),
            ),
          ),
          _DateArrowButton(
            key: const Key('diary_next_day'),
            icon: Icons.chevron_right_rounded,
            tooltip: 'Día siguiente',
            onTap: onNext,
          ),
        ],
      ),
    );
  }
}

class _DateArrowButton extends StatelessWidget {
  const _DateArrowButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    super.key,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: IronColors.transparent,
      borderRadius: IronRadii.pillBorder,
      child: InkWell(
        borderRadius: IronRadii.pillBorder,
        onTap: onTap,
        child: Tooltip(
          message: tooltip,
          child: SizedBox(
            width: 26,
            height: 26,
            child: Icon(
              icon,
              size: 18,
              color: IronColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
