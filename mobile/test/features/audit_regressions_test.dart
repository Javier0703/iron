import 'package:dio/dio.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:iron_mobile/app.dart';
import 'package:iron_mobile/core/auth/token_storage.dart';
import 'package:iron_mobile/core/database/app_database.dart';
import 'package:iron_mobile/core/network/dio_client.dart';
import 'package:iron_mobile/core/providers/core_providers.dart';
import 'package:iron_mobile/core/router/iron_routes.dart';
import 'package:iron_mobile/core/sync/sync_constants.dart';
import 'package:iron_mobile/core/theme/iron_theme.dart';
import 'package:iron_mobile/features/auth/presentation/screens/login_screen.dart';
import 'package:iron_mobile/features/auth/presentation/screens/register_screen.dart';
import 'package:iron_mobile/features/hub/presentation/screens/hub_screen.dart';
import 'package:iron_mobile/features/nutrition/presentation/goals/goals_screen.dart';
import 'package:iron_mobile/features/nutrition/presentation/goals/widgets/calorie_calculator_sheet.dart';
import 'package:iron_mobile/features/nutrition/presentation/profile/profile_screen.dart';
import 'package:iron_mobile/features/nutrition/presentation/profile/weight_evolution_screen.dart';
import 'package:iron_mobile/features/nutrition/presentation/settings/settings_screen.dart';

import '../support/test_fakes.dart';

Future<void> _flushDriftDispose(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(Duration.zero);
  await tester.pump(Duration.zero);
}

Future<AppDatabase> _seedImperialLongProfileDb(FakeIronClock clock) async {
  final db = AppDatabase(NativeDatabase.memory());
  final nowMs = clock.nowUtcMs();
  const userId = '01937e50-0000-7000-8000-000000000001';

  await db.into(db.localUsers).insert(
        LocalUsersCompanion.insert(
          id: userId,
          email: 'alejandro.fernandez.largo@iron.app',
          handle: 'atleta_iron_super_largo1',
          displayName: 'Alejandro Maximiliano Fernández',
          birthDateIso: const Value<String?>('1994-03-22'),
          biologicalSex: const Value<String?>('male'),
          heightCm: const Value<double?>(185.0),
          startWeightKg: const Value<double?>(90.0),
          goalWeightKg: const Value<double?>(82.0),
          createdAtMs: nowMs,
          updatedAtMs: nowMs,
        ),
      );

  await db.into(db.localUserPreferences).insert(
        LocalUserPreferencesCompanion.insert(
          id: '01937e50-0000-7000-8000-000000000011',
          userId: userId,
          weightUnit: const Value<String>('lb'),
          heightUnit: const Value<String>('ft_in'),
          foodUnit: const Value<String>('oz'),
          energyUnit: const Value<String>('kj'),
          waterUnit: const Value<String>('fl_oz'),
          decimalSeparator: const Value<String>('dot'),
          createdAtMs: nowMs,
          updatedAtMs: nowMs,
        ),
      );

  await db.into(db.localNutritionGoals).insert(
        LocalNutritionGoalsCompanion.insert(
          id: '01937e50-0000-7000-8000-000000000012',
          userId: userId,
          targetKcal: 2650,
          maintenanceKcal: 2900,
          proteinPct: 30,
          carbsPct: 45,
          fatsPct: 25,
          waterGoalMl: const Value<int>(3200),
          createdAtMs: nowMs,
          updatedAtMs: nowMs,
        ),
      );

  await db.into(db.localWeightEntries).insert(
        LocalWeightEntriesCompanion.insert(
          id: '01937e50-0000-7000-8000-000000000013',
          userId: userId,
          weightKg: 86.2,
          loggedDateIso: '2026-11-29',
          recordedAtMs:
              clock.nowUtc().subtract(const Duration(days: 1)).millisecondsSinceEpoch,
          createdAtMs: nowMs,
          updatedAtMs: nowMs,
        ),
      );
  await db.into(db.localWeightEntries).insert(
        LocalWeightEntriesCompanion.insert(
          id: '01937e50-0000-7000-8000-000000000014',
          userId: userId,
          weightKg: 85.4,
          loggedDateIso: '2026-11-30',
          recordedAtMs: nowMs,
          createdAtMs: nowMs,
          updatedAtMs: nowMs,
        ),
      );

  await db.into(db.localDiaryEntries).insert(
        LocalDiaryEntriesCompanion.insert(
          id: '01937e50-0000-7000-8000-000000000015',
          userId: userId,
          diaryDateIso: '2026-11-30',
          mealSlotId: 'slot-1',
          itemNameSnapshot: 'Salmón y quinoa',
          quantityG: 420,
          kcal: 1980,
          proteinG: 145,
          carbsG: 185,
          fatsG: 62,
          createdAtMs: nowMs,
          updatedAtMs: nowMs,
        ),
      );

  await db.into(db.syncOutbox).insert(
        SyncOutboxCompanion.insert(
          operationId: '01937e50-0000-7000-8000-000000000016',
          entityType: SyncEntityTypes.weightEntry,
          entityId: '01937e50-0000-7000-8000-000000000014',
          opType: SyncOpTypes.upsert,
          payloadJson: '{}',
          clientUpdatedAtMs: nowMs,
        ),
      );

  return db;
}

void main() {
  for (final viewport in const <Size>[Size(360, 780), Size(375, 812)]) {
    testWidgets(
      'All Sprint 1 screens render cleanly without overflow at ${viewport.width.toInt()}x${viewport.height.toInt()} with Imperial+kJ units and 24-char handle',
      (WidgetTester tester) async {
        tester.view.physicalSize = viewport;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final clock = FakeIronClock(DateTime.utc(2026, 11, 30, 12, 0, 0));
        final db = await _seedImperialLongProfileDb(clock);
        addTearDown(db.close);
        final tokenStorage = InMemoryTokenStorage();
        final dio = createIronDioClient(
          httpClientAdapter: FakeHttpAdapter(
            (_, _) async => emptyResponseBody(statusCode: 204),
          ),
        );
        addTearDown(dio.close);

        Widget wrap(Widget child) {
          return ProviderScope(
            overrides: <Override>[
              appDatabaseProvider.overrideWithValue(db),
              ironClockProvider.overrideWithValue(clock),
              tokenStorageProvider.overrideWithValue(tokenStorage),
              authenticatedDioProvider.overrideWithValue(dio),
            ],
            child: MaterialApp(
              theme: IronTheme.light,
              home: child,
            ),
          );
        }

        // 1. LoginScreen
        await tester.pumpWidget(wrap(const LoginScreen()));
        await tester.pumpAndSettle();
        expect(find.text('Bienvenido de nuevo'), findsOneWidget);
        expect(tester.takeException(), isNull);

        // 2. RegisterScreen
        await tester.pumpWidget(wrap(const RegisterScreen()));
        await tester.pumpAndSettle();
        expect(find.text('Crear cuenta'), findsOneWidget);
        expect(tester.takeException(), isNull);

        // 3. IronHubScreen (24-char @handle, Outbox pill, Imperial+kJ metrics)
        await tester.pumpWidget(wrap(const IronHubScreen()));
        await tester.pumpAndSettle();
        expect(find.text('@atleta_iron_super_largo1'), findsOneWidget);
        expect(find.text('Outbox: 1'), findsOneWidget);
        expect(find.textContaining('kJ'), findsWidgets);
        expect(tester.takeException(), isNull);

        // 4. ProfileScreen (ft' in", lb, BMI card)
        await tester.pumpWidget(wrap(const ProfileScreen()));
        await tester.pumpAndSettle();
        expect(find.text('Mi perfil'), findsOneWidget);
        expect(tester.takeException(), isNull);

        // 5. WeightEvolutionScreen (lb, 0.1 lb stepper, goal progress row)
        await tester.pumpWidget(wrap(const WeightEvolutionScreen()));
        await tester.pumpAndSettle();
        expect(find.text('Evolución y registro diario'), findsOneWidget);
        expect(find.textContaining('0.1 lb'), findsWidgets);
        expect(tester.takeException(), isNull);

        // 6. GoalsScreen + CalorieCalculatorSheet (kJ + lb/wk)
        await tester.pumpWidget(wrap(const GoalsScreen()));
        await tester.pumpAndSettle();
        expect(find.text('Objetivos'), findsOneWidget);
        await tester.scrollUntilVisible(
          find.text('Calcular objetivo calórico'),
          -200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.ensureVisible(find.text('Calcular objetivo calórico'));
        await tester.tap(find.text('Calcular objetivo calórico'));
        await tester.pumpAndSettle();
        expect(find.byType(CalorieCalculatorSheet), findsOneWidget);
        expect(tester.takeException(), isNull);
        Navigator.of(
          tester.element(find.byType(CalorieCalculatorSheet)),
        ).pop();
        await tester.pumpAndSettle();

        // 7. SettingsScreen (Imperial+kJ preview, reminder row, library badges)
        await tester.pumpWidget(wrap(const SettingsScreen()));
        await tester.pumpAndSettle();
        expect(find.text('Configuración'), findsOneWidget);
        expect(tester.takeException(), isNull);

        await _flushDriftDispose(tester);
      },
    );
  }

  testWidgets(
    'Cross-account Logout -> Login User B isolates Hub, Goals, and WeightEvolution while preserving public wger catalog',
    (WidgetTester tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final clock = FakeIronClock(DateTime.utc(2026, 11, 30, 12, 0, 0));
      final nowMs = clock.nowUtcMs();
      final nowIso = DateTime.fromMillisecondsSinceEpoch(
        nowMs,
        isUtc: true,
      ).toIso8601String();

      const userA = '01937e50-0000-7000-8000-0000000000a1';
      const userB = '01937e50-0000-7000-8000-0000000000b2';

      final tokenStorage = InMemoryTokenStorage();
      await tokenStorage.writeTokens(
        const AuthTokens(
          accessToken: 'tok-user-a',
          refreshToken: 'ref-user-a-123456789012345678901234',
          expiresAtMs: 1764600000000,
          userId: userA,
        ),
      );

      // Seed User A private data + shared public wger exercise (ownerUserId == null)
      await db.into(db.localUsers).insert(
            LocalUsersCompanion.insert(
              id: userA,
              email: 'alicia@iron.app',
              handle: 'alicia_a',
              displayName: 'Alicia Primera',
              startWeightKg: const Value<double?>(61.5),
              goalWeightKg: const Value<double?>(59.0),
              createdAtMs: nowMs,
              updatedAtMs: nowMs,
            ),
          );
      await db.into(db.localNutritionGoals).insert(
            LocalNutritionGoalsCompanion.insert(
              id: '01937e50-0000-7000-8000-0000000000a2',
              userId: userA,
              targetKcal: 1850,
              maintenanceKcal: 2050,
              proteinPct: 30,
              carbsPct: 40,
              fatsPct: 30,
              createdAtMs: nowMs,
              updatedAtMs: nowMs,
            ),
          );
      await db.into(db.localWeightEntries).insert(
            LocalWeightEntriesCompanion.insert(
              id: '01937e50-0000-7000-8000-0000000000a3',
              userId: userA,
              weightKg: 61.5,
              loggedDateIso: '2026-11-30',
              recordedAtMs: nowMs,
              createdAtMs: nowMs,
              updatedAtMs: nowMs,
            ),
          );
      await db.into(db.syncOutbox).insert(
            SyncOutboxCompanion.insert(
              operationId: '01937e50-0000-7000-8000-0000000000a4',
              entityType: SyncEntityTypes.weightEntry,
              entityId: '01937e50-0000-7000-8000-0000000000a3',
              opType: SyncOpTypes.upsert,
              payloadJson: '{}',
              clientUpdatedAtMs: nowMs,
            ),
          );
      await db.into(db.localExercises).insert(
            LocalExercisesCompanion.insert(
              id: '01937e50-0000-7000-8000-00000000w999',
              name: 'Sentadilla wger',
              source: 'wger',
              equipment: 'barbell',
              primaryMuscle: 'quads',
              createdAtMs: nowMs,
              updatedAtMs: nowMs,
            ),
          );

      var userBLoggedIn = false;
      final fakeDio = createIronDioClient(
        httpClientAdapter: FakeHttpAdapter((RequestOptions options, int _) async {
          if (options.path == '/auth/logout') {
            return emptyResponseBody(statusCode: 204);
          }
          if (options.path == '/auth/login') {
            userBLoggedIn = true;
            final userBProfile = sampleUserProfileMap(
              id: userB,
              email: 'bruno@iron.app',
              handle: 'bruno_b',
              displayName: 'Bruno Segundo',
            )
              ..['start_weight_kg'] = 88.2
              ..['current_weight_kg'] = 88.2
              ..['goal_weight_kg'] = 82.0;
            return jsonResponseBody(
              sampleAuthSessionMap(
                accessToken: 'tok-user-b',
                refreshToken: 'ref-user-b-123456789012345678901234',
                user: userBProfile,
              ),
            );
          }
          if (options.path == '/sync/push') {
            return jsonResponseBody(<String, Object?>{
              'results': <Object?>[],
              'server_time_ms': nowMs,
            });
          }
          if (options.path == '/sync/pull') {
            if (!userBLoggedIn) {
              return jsonResponseBody(<String, Object?>{
                'changes': <Object?>[],
                'next_cursor_ts': null,
                'next_cursor_id': null,
                'has_more': false,
                'server_time_ms': nowMs,
              });
            }
            return jsonResponseBody(<String, Object?>{
              'changes': <Map<String, Object?>>[
                <String, Object?>{
                  'entity_type': 'nutrition_goal',
                  'entity_id': '01937e50-0000-7000-8000-0000000000b3',
                  'version': 1,
                  'updated_at': nowIso,
                  'updated_at_ms': nowMs + 1,
                  'deleted_at_ms': null,
                  'is_deleted': false,
                  'data': <String, Object?>{
                    'id': '01937e50-0000-7000-8000-0000000000b3',
                    'target_kcal': 2950,
                    'maintenance_kcal': 3100,
                    'diet_type': 'high_protein',
                    'protein_pct': 35,
                    'carbs_pct': 40,
                    'fats_pct': 25,
                    'water_goal_ml': 3400,
                    'bmr_kcal': 1850,
                  },
                },
                <String, Object?>{
                  'entity_type': 'weight_entry',
                  'entity_id': '01937e50-0000-7000-8000-0000000000b4',
                  'version': 1,
                  'updated_at': nowIso,
                  'updated_at_ms': nowMs + 2,
                  'deleted_at_ms': null,
                  'is_deleted': false,
                  'data': <String, Object?>{
                    'id': '01937e50-0000-7000-8000-0000000000b4',
                    'weight_kg': 88.2,
                    'logged_date': '2026-11-30',
                    'recorded_at_ms': nowMs,
                    'context_tag': 'morning',
                  },
                },
              ],
              'next_cursor_ts': nowIso,
              'next_cursor_id': '01937e50-0000-7000-8000-0000000000b4',
              'has_more': false,
              'server_time_ms': nowMs + 2,
            });
          }
          if (options.path == '/training/exercises/catalog') {
            return emptyResponseBody(statusCode: 304);
          }
          return emptyResponseBody(statusCode: 404);
        }),
      );
      addTearDown(fakeDio.close);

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

      // Verify User A Hub state
      expect(find.text('Hola, Alicia'), findsOneWidget);
      expect(find.text('@alicia_a'), findsOneWidget);
      expect(find.text('61,5 kg'), findsOneWidget);

      // Logout User A via AccountManagementSheet
      await tester.tap(find.text('@alicia_a'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Cerrar sesión'));
      await tester.tap(find.text('Cerrar sesión'));
      await tester.pumpAndSettle();

      // Verify clean purge preserving public wger exercise
      expect(find.text('Bienvenido de nuevo'), findsOneWidget);
      expect(await db.select(db.localUsers).get(), isEmpty);
      expect(await db.select(db.localNutritionGoals).get(), isEmpty);
      expect(await db.select(db.localWeightEntries).get(), isEmpty);
      expect(await db.select(db.syncOutbox).get(), isEmpty);
      expect(await db.select(db.localExercises).get(), hasLength(1));

      // Log in as User B
      final fields = find.byType(TextField);
      await tester.enterText(fields.at(0), 'bruno@iron.app');
      await tester.enterText(fields.at(1), 'IronStrong99!');
      final loginButton = find.widgetWithText(ElevatedButton, 'Iniciar sesión');
      await tester.ensureVisible(loginButton);
      await tester.tap(loginButton);
      await tester.pumpAndSettle();

      // Verify User B isolated Hub state with zero User A remnants
      expect(find.text('Hola, Bruno'), findsOneWidget);
      expect(find.text('@bruno_b'), findsOneWidget);
      expect(find.text('88,2 kg'), findsOneWidget);
      expect(find.text('0 kcal / 2.950 kcal'), findsOneWidget);
      expect(find.textContaining('Alicia'), findsNothing);
      expect(find.text('61,5 kg'), findsNothing);
      expect(find.textContaining('1.850'), findsNothing);

      // Navigate to Goals and WeightEvolution via GoRouter to check screen isolation
      final hubRouter = GoRouter.of(tester.element(find.byType(IronHubScreen)));
      hubRouter.go(IronRoutes.nutritionGoals);
      await tester.pumpAndSettle();
      expect(find.text('2.950 kcal'), findsOneWidget);
      expect(find.text('1.850 kcal'), findsNothing);

      final goalsRouter = GoRouter.of(tester.element(find.byType(GoalsScreen)));
      goalsRouter.go('${IronRoutes.nutritionProfile}/weight');
      await tester.pumpAndSettle();
      expect(find.text('88,2 kg'), findsWidgets);
      expect(find.text('61,5 kg'), findsNothing);

      await _flushDriftDispose(tester);
    },
  );

  testWidgets(
    'WeightEvolutionScreen computes directional goal progress as 0% when moving away from target',
    (WidgetTester tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final clock = FakeIronClock(DateTime.utc(2026, 11, 30, 12, 0, 0));
      final nowMs = clock.nowUtcMs();
      const userId = '01937e50-0000-7000-8000-0000000000c1';

      // Goal is to LOSE weight (80 kg -> 75 kg), but current weight went UP to 85 kg
      await db.into(db.localUsers).insert(
            LocalUsersCompanion.insert(
              id: userId,
              email: 'diego@iron.app',
              handle: 'diego_fit',
              displayName: 'Diego',
              startWeightKg: const Value<double?>(80.0),
              goalWeightKg: const Value<double?>(75.0),
              createdAtMs: nowMs,
              updatedAtMs: nowMs,
            ),
          );
      await db.into(db.localWeightEntries).insert(
            LocalWeightEntriesCompanion.insert(
              id: '01937e50-0000-7000-8000-0000000000c2',
              userId: userId,
              weightKg: 85.0,
              loggedDateIso: '2026-11-30',
              recordedAtMs: nowMs,
              createdAtMs: nowMs,
              updatedAtMs: nowMs,
            ),
          );

      await tester.pumpWidget(
        ProviderScope(
          overrides: <Override>[
            appDatabaseProvider.overrideWithValue(db),
            ironClockProvider.overrideWithValue(clock),
          ],
          child: MaterialApp(
            theme: IronTheme.light,
            home: const WeightEvolutionScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('0% · Restan'), findsOneWidget);
      expect(find.textContaining('100% · Restan'), findsNothing);

      await _flushDriftDispose(tester);
    },
  );
}
