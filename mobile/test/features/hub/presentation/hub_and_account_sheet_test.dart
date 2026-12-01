import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:iron_mobile/app.dart';
import 'package:iron_mobile/core/auth/token_storage.dart';
import 'package:iron_mobile/core/database/app_database.dart';
import 'package:iron_mobile/core/network/dio_client.dart';
import 'package:iron_mobile/core/providers/core_providers.dart';

import '../../../support/test_fakes.dart';

void main() {
  testWidgets(
    'Hub displays reactive Drift metrics, edits name live, checks @handle availability, and purges on logout preserving public wger catalog',
    (WidgetTester tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final tokenStorage = InMemoryTokenStorage();
      await tokenStorage.writeTokens(
        const AuthTokens(
          accessToken: 'access-1',
          refreshToken: 'refresh-123456789012345678901234',
          expiresAtMs: 1764500900000,
          userId: '01937e50-0000-7000-8000-000000000001',
        ),
      );

      final clock = FakeIronClock(DateTime.utc(2026, 11, 30, 12, 0, 0));
      const userId = '01937e50-0000-7000-8000-000000000001';
      final nowMs = clock.nowUtcMs();

      // Seed active user, nutrition goal, diary entry, weight, session, and public wger exercise
      await db.into(db.localUsers).insert(
            LocalUsersCompanion.insert(
              id: userId,
              email: 'elena@iron.app',
              handle: 'elena456',
              displayName: 'Elena Morales',
              biologicalSex: const Value<String?>('female'),
              heightCm: const Value<double?>(168.0),
              startWeightKg: const Value<double?>(72.0),
              goalWeightKg: const Value<double?>(68.0),
              createdAtMs: nowMs,
              updatedAtMs: nowMs,
            ),
          );
      await db.into(db.localNutritionGoals).insert(
            LocalNutritionGoalsCompanion.insert(
              id: 'goal-1',
              userId: userId,
              targetKcal: 2200,
              maintenanceKcal: 2400,
              dietType: const Value<String>('balanced'),
              proteinPct: 30,
              carbsPct: 40,
              fatsPct: 30,
              createdAtMs: nowMs,
              updatedAtMs: nowMs,
            ),
          );
      await db.into(db.localDiaryEntries).insert(
            LocalDiaryEntriesCompanion.insert(
              id: 'diary-1',
              userId: userId,
              diaryDateIso: '2026-11-30',
              mealSlotId: 'slot-1',
              itemNameSnapshot: 'Bowl proteico',
              quantityG: 350,
              kcal: 1420,
              proteinG: 95,
              carbsG: 140,
              fatsG: 42,
              createdAtMs: nowMs,
              updatedAtMs: nowMs,
            ),
          );
      await db.into(db.localWeightEntries).insert(
            LocalWeightEntriesCompanion.insert(
              id: 'wt-1',
              userId: userId,
              weightKg: 70.0,
              loggedDateIso: '2026-11-30',
              recordedAtMs: nowMs,
              createdAtMs: nowMs,
              updatedAtMs: nowMs,
            ),
          );
      await db.into(db.localExercises).insert(
            LocalExercisesCompanion.insert(
              id: 'wger-bench',
              name: 'Press de banca',
              source: 'wger',
              equipment: 'barbell',
              primaryMuscle: 'chest',
              createdAtMs: nowMs,
              updatedAtMs: nowMs,
            ),
          );

      final checkedHandles = <String>[];
      final fakeDio = createIronDioClient(
        httpClientAdapter: FakeHttpAdapter((options, _) async {
          if (options.path == '/users/handles/availability') {
            final q = (options.queryParameters['handle'] as String?) ?? '';
            checkedHandles.add(q);
            final available = q != 'ocupado';
            return jsonResponseBody(<String, Object?>{
              'handle': q,
              'normalized_handle': q.toLowerCase(),
              'available': available,
              if (!available) 'reason': 'Ese @handle ya está registrado.',
            });
          }
          if (options.path == '/users/me/handle' && options.method == 'PATCH') {
            final body = options.data as Map<String, Object?>;
            final nextHandle = body['handle'] as String;
            return jsonResponseBody(
              sampleUserProfileMap(
                id: userId,
                handle: nextHandle,
                displayName: 'Elena Sofía',
              ),
            );
          }
          if (options.path == '/auth/logout') {
            return emptyResponseBody(statusCode: 204);
          }
          return emptyResponseBody(statusCode: 404);
        }),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: <Override>[
            appDatabaseProvider.overrideWithValue(db),
            ironClockProvider.overrideWithValue(clock),
            tokenStorageProvider.overrideWithValue(tokenStorage),
            authenticatedDioProvider.overrideWithValue(fakeDio),
          ],
          child: const IronApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Verify reactive Drift metrics
      expect(find.text('Hola, Elena'), findsOneWidget);
      expect(find.text('1.420 kcal'), findsOneWidget);
      expect(find.text('1.420 kcal / 2.200 kcal'), findsOneWidget);
      expect(find.text('70,0 kg'), findsOneWidget);
      expect(find.text('@elena456'), findsOneWidget);

      // Open Account Management bottom sheet
      await tester.tap(find.text('@elena456'));
      await tester.pumpAndSettle();
      expect(find.text('Gestión de cuenta'), findsOneWidget);

      // Edit visible name live
      await tester.enterText(find.byType(TextField).first, 'Elena Sofía');
      await tester.tap(find.text('Guardar'));
      await tester.pumpAndSettle();
      expect(find.text('Nombre actualizado'), findsOneWidget);

      // Open inline @handle drawer & test live debounce availability
      await tester.tap(find.text('Cambiar'));
      await tester.pumpAndSettle();

      final handleField = find.byType(TextField).last;
      await tester.enterText(handleField, 'ocupado');
      await tester.pump(const Duration(milliseconds: 420));
      await tester.pumpAndSettle();
      expect(find.text('Ese @handle ya está registrado.'), findsOneWidget);

      await tester.enterText(handleField, 'elena_pro');
      await tester.pump(const Duration(milliseconds: 420));
      await tester.pumpAndSettle();
      expect(checkedHandles, containsAll(<String>['ocupado', 'elena_pro']));
      expect(find.text('@elena_pro está disponible'), findsOneWidget);

      await tester.ensureVisible(find.text('Guardar @handle'));
      await tester.tap(find.text('Guardar @handle'));
      await tester.pumpAndSettle();
      expect(find.text('@elena_pro'), findsWidgets);

      // Logout -> purges private tables, preserves public wger exercise, redirects to LoginScreen
      await tester.ensureVisible(find.text('Cerrar sesión'));
      await tester.tap(find.text('Cerrar sesión'));
      await tester.pumpAndSettle();

      expect(find.text('Bienvenido de nuevo'), findsOneWidget);
      expect(await db.select(db.localUsers).get(), isEmpty);
      expect(await db.select(db.localNutritionGoals).get(), isEmpty);
      expect(await db.select(db.localDiaryEntries).get(), isEmpty);
      expect(await db.select(db.localExercises).get(), hasLength(1));
      expect(tokenStorage.clearCalls, greaterThanOrEqualTo(1));

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(Duration.zero);
      await tester.pump(Duration.zero);
    },
  );
}
