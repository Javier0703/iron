import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:iron_mobile/app.dart';
import 'package:iron_mobile/core/database/app_database.dart';
import 'package:iron_mobile/core/theme/iron_theme.dart';

void main() {
  test('IronTheme exposes exact DESIGN_TOKENS.md colors, Inter font, and tabular figures', () {
    final theme = IronTheme.light;

    expect(theme.scaffoldBackgroundColor, const Color(0xFFF6F7F4));
    expect(IronColors.hero, const Color(0xFF141B17));
    expect(IronColors.heroSub, const Color(0xFF222B26));
    expect(IronColors.accentLime, const Color(0xFFD2F85E));
    expect(IronColors.card, const Color(0xFFFFFFFF));
    expect(IronColors.borderCard, const Color(0xFFECEEE9));
    expect(IronTypography.fontFamily, 'Inter');
    expect(
      IronTypography.displayHeroMetric.fontFeatures,
      contains(const FontFeature.tabularFigures()),
    );
    expect(IronMotion.masterCurve.a, closeTo(0.22, 0.0001));
    expect(IronMotion.masterCurve.b, closeTo(1.0, 0.0001));
    expect(IronMotion.masterCurve.c, closeTo(0.36, 0.0001));
    expect(IronMotion.masterCurve.d, closeTo(1.0, 0.0001));
  });

  test(
    'Drift AppDatabase persists SI tables + LocalPersonalRecords and purges private rows while retaining global catalogs',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      final nowMs = DateTime.utc(2026, 11, 30, 22, 15, 30, 999).millisecondsSinceEpoch;
      const userId = '01937e50-0000-7000-8000-000000000001';

      await db.into(db.localUsers).insert(
            LocalUsersCompanion.insert(
              id: userId,
              email: 'elena@iron.app',
              handle: 'elena456',
              displayName: 'Elena Morales',
              createdAtMs: nowMs,
              updatedAtMs: nowMs,
            ),
          );

      // 1 global system food (ownerUserId == null) + 1 private user food (ownerUserId == userId)
      await db.into(db.localFoods).insert(
            LocalFoodsCompanion.insert(
              id: '01937e50-0000-7000-8000-000000000010',
              name: 'Avena molida (Catálogo)',
              source: 'system',
              kcal: 375,
              proteinG: 15,
              carbsG: 60,
              fatsG: 7,
              createdAtMs: nowMs,
              updatedAtMs: nowMs,
            ),
          );
      await db.into(db.localFoods).insert(
            LocalFoodsCompanion.insert(
              id: '01937e50-0000-7000-8000-000000000011',
              ownerUserId: const Value<String?>(userId),
              name: 'Batido privado Elena',
              source: 'user',
              kcal: 420,
              proteinG: 40,
              carbsG: 45,
              fatsG: 8,
              createdAtMs: nowMs,
              updatedAtMs: nowMs,
            ),
          );

      // 1 global wger exercise + 1 private user exercise + 1 personal record
      const wgerExerciseId = '01937e50-0000-7000-8000-000000000020';
      await db.into(db.localExercises).insert(
            LocalExercisesCompanion.insert(
              id: wgerExerciseId,
              name: 'Press de banca con barra',
              source: 'wger',
              equipment: 'barbell',
              primaryMuscle: 'chest',
              createdAtMs: nowMs,
              updatedAtMs: nowMs,
            ),
          );
      await db.into(db.localExercises).insert(
            LocalExercisesCompanion.insert(
              id: '01937e50-0000-7000-8000-000000000021',
              ownerUserId: const Value<String?>(userId),
              name: 'Ejercicio secreto Elena',
              source: 'user',
              equipment: 'dumbbells',
              primaryMuscle: 'shoulders',
              createdAtMs: nowMs,
              updatedAtMs: nowMs,
            ),
          );
      await db.into(db.localPersonalRecords).insert(
            LocalPersonalRecordsCompanion.insert(
              id: '01937e50-0000-7000-8000-000000000030',
              userId: userId,
              exerciseId: wgerExerciseId,
              sessionId: '01937e50-0000-7000-8000-000000000040',
              recordType: 'max_weight_kg',
              valueKg: 82.5,
              achievedAtMs: nowMs,
              createdAtMs: nowMs,
              updatedAtMs: nowMs,
            ),
          );

      await db.into(db.syncOutbox).insert(
            SyncOutboxCompanion.insert(
              operationId: '01937e50-0000-7000-8000-000000000099',
              entityType: 'personal_record',
              entityId: '01937e50-0000-7000-8000-000000000030',
              opType: 'UPSERT',
              payloadJson: '{"value_kg":82.5}',
              clientUpdatedAtMs: nowMs,
            ),
          );

      await db.into(db.syncMetadata).insert(
            SyncMetadataCompanion.insert(
              streamKey: 'global_pull',
            ),
          );

      final user = await db.watchPrimaryUser().first;
      expect(user?.updatedAtMs, nowMs); // Exact .999 ms preserved without truncation
      expect((await db.select(db.localPersonalRecords).get()).length, 1);
      expect(await db.watchPendingOutboxCount().first, 1);

      await db.purgeUserSessionData();

      expect(await db.watchPendingOutboxCount().first, 0);
      expect(await db.watchPrimaryUser().first, isNull);
      expect(await db.select(db.localPersonalRecords).get(), isEmpty);

      // Private user foods/exercises purged; system/wger catalog retained offline:
      final remainingFoods = await db.select(db.localFoods).get();
      expect(remainingFoods.map((LocalFood f) => f.source).toList(), <String>['system']);

      final remainingExercises = await db.select(db.localExercises).get();
      expect(remainingExercises.map((LocalExercise e) => e.source).toList(), <String>['wger']);
    },
  );

  testWidgets('IronApp boots cleanly, renders reactive Hub state, and navigates GoRouter shells', (
    WidgetTester tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    final nowMs = DateTime.utc(2026, 11, 30, 21, 0, 0, 123).millisecondsSinceEpoch;
    const userId = '01937e50-0000-7000-8000-000000000001';
    await db.into(db.localUsers).insert(
          LocalUsersCompanion.insert(
            id: userId,
            email: 'elena@iron.app',
            handle: 'elena456',
            displayName: 'Elena Morales',
            biologicalSex: const Value<String?>('female'),
            heightCm: const Value<double?>(168.0),
            startWeightKg: const Value<double?>(64.0),
            goalWeightKg: const Value<double?>(60.0),
            createdAtMs: nowMs,
            updatedAtMs: nowMs,
          ),
        );
    await db.into(db.syncOutbox).insert(
          SyncOutboxCompanion.insert(
            operationId: 'op-1',
            entityType: 'weight_entry',
            entityId: 'w-1',
            opType: 'UPSERT',
            payloadJson: '{}',
            clientUpdatedAtMs: nowMs,
          ),
        );
    await db.into(db.syncOutbox).insert(
          SyncOutboxCompanion.insert(
            operationId: 'op-2',
            entityType: 'weight_entry',
            entityId: 'w-2',
            opType: 'UPSERT',
            payloadJson: '{}',
            clientUpdatedAtMs: nowMs,
          ),
        );

    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          appDatabaseProvider.overrideWithValue(db),
        ],
        child: const IronApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Hola, Elena'), findsOneWidget);
    expect(find.text('Outbox: 2'), findsOneWidget);
    expect(find.text('Resumen general'), findsOneWidget);
    expect(find.text('Nutrición'), findsOneWidget);
    expect(find.text('Gym'), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, -250));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Gym'));
    await tester.pumpAndSettle();

    expect(find.text('Gym · Tu plan'), findsOneWidget);
    expect(find.text('Biblioteca'), findsOneWidget);
    expect(find.text('Libre'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(Duration.zero);
    await tester.pump(Duration.zero);
  });
}
