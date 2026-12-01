import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:iron_mobile/core/database/app_database.dart';
import 'package:iron_mobile/core/design_system/design_system.dart';
import 'package:iron_mobile/core/providers/core_providers.dart';
import 'package:iron_mobile/features/nutrition/presentation/profile/profile_screen.dart';
import 'package:iron_mobile/features/nutrition/presentation/profile/weight_evolution_screen.dart';
import 'package:iron_mobile/features/users/data/user_preferences_repository.dart';
import 'package:iron_mobile/features/users/domain/entities/user_entities.dart';

import '../../../support/test_fakes.dart';

Future<AppDatabase> _seedUserDatabase(FakeIronClock clock) async {
  final db = AppDatabase(NativeDatabase.memory());
  final nowMs = clock.nowUtcMs();
  const userId = '01937e50-0000-7000-8000-000000000001';

  await db.into(db.localUsers).insert(
        LocalUsersCompanion.insert(
          id: userId,
          email: 'carlos@iron.app',
          handle: 'carlos_fit',
          displayName: 'Carlos Vega',
          birthDateIso: const Value<String?>('1996-05-10'),
          biologicalSex: const Value<String?>('male'),
          heightCm: const Value<double?>(180.0),
          startWeightKg: const Value<double?>(82.0),
          goalWeightKg: const Value<double?>(76.0),
          createdAtMs: nowMs,
          updatedAtMs: nowMs,
        ),
      );
  await db.into(db.localWeightEntries).insert(
        LocalWeightEntriesCompanion.insert(
          id: 'wt-seed-1',
          userId: userId,
          weightKg: 80.0,
          loggedDateIso: '2026-11-28',
          recordedAtMs: clock.nowUtc().subtract(const Duration(days: 2)).millisecondsSinceEpoch,
          createdAtMs: nowMs,
          updatedAtMs: nowMs,
        ),
      );
  await db.into(db.localWeightEntries).insert(
        LocalWeightEntriesCompanion.insert(
          id: 'wt-seed-2',
          userId: userId,
          weightKg: 79.5,
          loggedDateIso: '2026-11-30',
          recordedAtMs: nowMs,
          createdAtMs: nowMs,
          updatedAtMs: nowMs,
        ),
      );
  return db;
}

void main() {
  testWidgets(
    'ProfileScreen renders BMI, sparkline, personal edit modal, and enforces 2..8 daily meal slots in Drift',
    (WidgetTester tester) async {
      final clock = FakeIronClock(DateTime.utc(2026, 11, 30, 12, 0, 0));
      final db = await _seedUserDatabase(clock);
      addTearDown(db.close);

      await tester.pumpWidget(
        ProviderScope(
          overrides: <Override>[
            appDatabaseProvider.overrideWithValue(db),
            ironClockProvider.overrideWithValue(clock),
          ],
          child: MaterialApp(
            theme: IronTheme.light,
            home: const ProfileScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Mi perfil'), findsOneWidget);
      expect(find.text('79,5 kg'), findsOneWidget);
      expect(find.text('180 cm'), findsOneWidget);
      expect(find.text('Hombre'), findsOneWidget);
      expect(find.byType(IronSparkline), findsOneWidget);

      // Edit personal age modal
      await tester.ensureVisible(find.text('Edad'));
      await tester.tap(find.text('Edad'));
      await tester.pumpAndSettle();
      expect(find.text('Editar edad'), findsOneWidget);
      await tester.enterText(find.byType(TextField).first, '31');
      await tester.tap(find.text('Guardar'));
      await tester.pumpAndSettle();
      expect(find.text('31 años'), findsOneWidget);

      // Enforce 2..8 meal slots counter
      await tester.scrollUntilVisible(
        find.text('Mis comidas diarias'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.text('Mis comidas diarias'));
      await tester.pumpAndSettle();
      final removeBtn = find.byTooltip('Quitar comida');
      final addBtn = find.byTooltip('Añadir comida');
      final countFinder = find.byKey(const Key('meal-slots-count'));

      // Default 4 -> step down to 2
      await tester.ensureVisible(removeBtn);
      await tester.tap(removeBtn);
      await tester.pumpAndSettle();
      await tester.tap(removeBtn);
      await tester.pumpAndSettle();
      expect(tester.widget<Text>(countFinder).data, '2');

      // Tapping remove at 2 stays 2 (disabled)
      await tester.tap(removeBtn);
      await tester.pumpAndSettle();
      expect(tester.widget<Text>(countFinder).data, '2');

      // Rename slot 1
      await tester.scrollUntilVisible(
        find.byTooltip('Editar Desayuno'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.byTooltip('Editar Desayuno'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Editar Desayuno'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, 'Toma 1');
      await tester.tap(find.text('Guardar'));
      await tester.pumpAndSettle();
      expect(find.text('Toma 1'), findsOneWidget);

      // Step up to 8 and verify cap at 8
      await tester.scrollUntilVisible(
        addBtn,
        -200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(addBtn);
      await tester.pumpAndSettle();
      for (var i = 0; i < 6; i++) {
        await tester.tap(addBtn);
        await tester.pumpAndSettle();
      }
      expect(tester.widget<Text>(countFinder).data, '8');

      final activeSlots = await (db.select(db.localUserMealSlots)
            ..where(($LocalUserMealSlotsTable t) => t.deletedAtMs.isNull()))
          .get();
      expect(activeSlots.length, 8);
      expect(activeSlots.first.name, 'Toma 1');

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(Duration.zero);
      await tester.pump(Duration.zero);
    },
  );

  testWidgets(
    'WeightEvolutionScreen logs weight offline (±0.1), converts Metric<->Imperial, and edits/deletes history',
    (WidgetTester tester) async {
      final clock = FakeIronClock(DateTime.utc(2026, 11, 30, 12, 0, 0));
      final db = await _seedUserDatabase(clock);
      addTearDown(db.close);
      const userId = '01937e50-0000-7000-8000-000000000001';

      final container = ProviderContainer(
        overrides: <Override>[
          appDatabaseProvider.overrideWithValue(db),
          ironClockProvider.overrideWithValue(clock),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: IronTheme.light,
            home: const WeightEvolutionScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Peso'), findsOneWidget);
      expect(find.byType(IronEvolutionLineChart), findsOneWidget);

      // Switch ranges & tap chart
      await tester.tap(find.text('7D'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('1A'));
      await tester.pumpAndSettle();

      // Step +0,1 kg, choose Post-entreno, and save offline
      await tester.scrollUntilVisible(
        find.text('+0,1 kg'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.text('+0,1 kg'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('+0,1 kg'));
      await tester.pumpAndSettle();
      expect(find.text('79,6 kg'), findsWidgets);

      await tester.scrollUntilVisible(
        find.text('Post-entreno'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.text('Post-entreno'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Post-entreno'));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Guardar peso'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.text('Guardar peso'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Guardar peso'));
      await tester.pumpAndSettle();

      final entriesAfterSave = await (db.select(db.localWeightEntries)
            ..where(($LocalWeightEntriesTable t) => t.deletedAtMs.isNull()))
          .get();
      expect(entriesAfterSave.length, 3);
      final logged = entriesAfterSave.singleWhere(
        (LocalWeightEntry e) => e.contextTag == 'post_workout',
      );
      expect(logged.weightKg, closeTo(79.6, 0.01));

      // Switch user preferences to Imperial -> verify lb display while DB stays SI kg
      await container.read(userPreferencesRepositoryProvider).savePreferences(
            userId,
            const SaveUserPreferencesInput(
              weightUnit: WeightUnit.lb,
              heightUnit: HeightUnit.ftIn,
              foodUnit: FoodUnit.oz,
              energyUnit: EnergyUnit.kj,
              waterUnit: WaterUnit.flOz,
              timeFormat: TimeFormat.h12,
              weekStart: WeekStart.sunday,
              decimalSeparator: DecimalSeparator.dot,
              defaultWaterStepMl: 250,
              mealReminderEnabled: true,
              mealReminderTime: '14:00',
              waterReminderEnabled: true,
              healthSyncEnabled: true,
            ),
          );
      await tester.pumpAndSettle();

      expect(find.text('+0.1 lb'), findsOneWidget);
      expect(find.text('175.5 lb'), findsWidgets);

      // Soft-delete an entry via WeightEntryModal
      await tester.scrollUntilVisible(
        find.byIcon(Icons.edit_outlined).first,
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.byIcon(Icons.edit_outlined).first);
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.edit_outlined).first);
      await tester.pumpAndSettle();
      expect(find.text('Editar registro'), findsOneWidget);

      await tester.ensureVisible(find.text('Eliminar registro'));
      await tester.tap(find.text('Eliminar registro'));
      await tester.pumpAndSettle();

      final activeAfterDelete = await (db.select(db.localWeightEntries)
            ..where(($LocalWeightEntriesTable t) => t.deletedAtMs.isNull()))
          .get();
      expect(activeAfterDelete.length, 2);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(Duration.zero);
      await tester.pump(Duration.zero);
    },
  );
}
