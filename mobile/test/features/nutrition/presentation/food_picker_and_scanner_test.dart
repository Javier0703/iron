import 'dart:async';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:iron_mobile/core/database/app_database.dart';
import 'package:iron_mobile/core/network/dio_client.dart';
import 'package:iron_mobile/core/providers/core_providers.dart';
import 'package:iron_mobile/core/router/iron_routes.dart';
import 'package:iron_mobile/core/sync/connectivity_monitor.dart';
import 'package:iron_mobile/core/theme/iron_theme.dart';
import 'package:iron_mobile/features/nutrition/data/nutrition_providers.dart';
import 'package:iron_mobile/features/nutrition/domain/ports/barcode_scanner_port.dart';
import 'package:iron_mobile/features/nutrition/presentation/foods/barcode_scanner_screen.dart';
import 'package:iron_mobile/features/nutrition/presentation/foods/create_edit_food_screen.dart';
import 'package:iron_mobile/features/nutrition/presentation/foods/food_detail_screen.dart';
import 'package:iron_mobile/features/nutrition/presentation/foods/food_picker_screen.dart';
import 'package:iron_mobile/features/nutrition/presentation/shared/nutrition_route_args.dart';

import '../../../support/test_fakes.dart';

final class _FakeUiBarcodePort implements BarcodeScannerPort {
  final StreamController<BarcodeDetection> _controller =
      StreamController<BarcodeDetection>.broadcast();

  BarcodeScannerFailure? nextStartFailure;
  bool torch = false;
  int startCalls = 0;
  int disposeCalls = 0;

  @override
  Stream<BarcodeDetection> get detections => _controller.stream;

  @override
  bool get isTorchEnabled => torch;

  @override
  Future<void> start() async {
    startCalls++;
    if (nextStartFailure != null) {
      throw nextStartFailure!;
    }
  }

  @override
  Future<void> stop() async {}

  @override
  Future<void> toggleTorch() async {
    torch = !torch;
  }

  @override
  Future<void> switchCamera() async {}

  void emitCode(String code) {
    _controller.add(
      BarcodeDetection(
        rawValue: code,
        format: BarcodeFormatType.ean13,
        detectedAtMs: 0,
      ),
    );
  }

  @override
  Future<void> dispose() async {
    disposeCalls++;
    if (!_controller.isClosed) {
      await _controller.close();
    }
  }
}

Future<AppDatabase> _seedPickerDb(FakeIronClock clock) async {
  final db = AppDatabase(NativeDatabase.memory());
  final nowMs = clock.nowUtcMs();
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
  await db.into(db.localUserMealSlots).insert(
        LocalUserMealSlotsCompanion.insert(
          id: 'slot-desayuno',
          userId: userId,
          slotIndex: 0,
          name: 'Desayuno',
          createdAtMs: nowMs,
          updatedAtMs: nowMs,
        ),
      );
  await db.into(db.localFoods).insert(
        LocalFoodsCompanion.insert(
          id: 'food-local',
          ownerUserId: const Value<String?>(userId),
          name: 'Avena Local',
          brand: const Value<String?>('Hacendado'),
          barcode: const Value<String?>('8400000000001'),
          source: 'user',
          kcal: 375,
          proteinG: 15,
          carbsG: 55,
          fatsG: 7,
          createdAtMs: nowMs,
          updatedAtMs: nowMs,
        ),
      );
  await db.into(db.localFoods).insert(
        LocalFoodsCompanion.insert(
          id: 'food-public',
          name: 'Claras Pascual',
          brand: const Value<String?>('Pascual'),
          source: 'system',
          servingLabel: const Value<String>('ml'),
          kcal: 52,
          proteinG: 11,
          carbsG: 1,
          fatsG: 0,
          createdAtMs: nowMs,
          updatedAtMs: nowMs,
        ),
      );
  await db.into(db.localRecipes).insert(
        LocalRecipesCompanion.insert(
          id: 'recipe-1',
          userId: userId,
          name: 'Bowl Proteico',
          createdAtMs: nowMs,
          updatedAtMs: nowMs,
        ),
      );
  await db.into(db.localRecipeIngredients).insert(
        LocalRecipeIngredientsCompanion.insert(
          id: 'ing-1',
          recipeId: 'recipe-1',
          foodId: 'food-local',
          amountG: 60,
          createdAtMs: nowMs,
          updatedAtMs: nowMs,
        ),
      );
  return db;
}

Widget _buildRouterApp({
  required AppDatabase db,
  required FakeIronClock clock,
  required Dio dio,
  required ConnectivityMonitor connectivity,
  required _FakeUiBarcodePort Function() portFactory,
}) {
  final router = GoRouter(
    initialLocation: IronRoutes.nutritionFoodPicker,
    routes: <RouteBase>[
      GoRoute(
        path: IronRoutes.nutritionFoodPicker,
        builder: (_, _) => const FoodPickerScreen(
          args: FoodPickerArgs(
            diaryDateIso: '2026-11-30',
            mealSlotId: 'slot-desayuno',
            mealSlotName: 'Desayuno',
          ),
        ),
      ),
      GoRoute(
        path: IronRoutes.nutritionBarcodeScanner,
        builder: (_, _) => const BarcodeScannerScreen(),
      ),
      GoRoute(
        path: IronRoutes.nutritionFoodDetail,
        builder: (_, GoRouterState state) => FoodDetailScreen(
          args: state.extra! as FoodDetailArgs,
        ),
      ),
      GoRoute(
        path: IronRoutes.nutritionCreateFood,
        builder: (_, GoRouterState state) => CreateEditFoodScreen(
          args: state.extra as CreateEditFoodArgs? ?? const CreateEditFoodArgs(),
        ),
      ),
    ],
  );

  return ProviderScope(
    overrides: <Override>[
      appDatabaseProvider.overrideWithValue(db),
      ironClockProvider.overrideWithValue(clock),
      authenticatedDioProvider.overrideWithValue(dio),
      connectivityMonitorProvider.overrideWithValue(connectivity),
      barcodeScannerPortFactoryProvider.overrideWithValue(portFactory),
    ],
    child: MaterialApp.router(
      theme: IronTheme.light,
      routerConfig: router,
    ),
  );
}

Future<void> _flushDispose(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(Duration.zero);
  await tester.pump(Duration.zero);
}

void main() {
  testWidgets(
    'FoodPicker tabs + simulated scanner cascade (local hit, remote OFF hit, miss -> pre-filled CreateEditFoodScreen, permission denied + clean dispose)',
    (WidgetTester tester) async {
      final clock = FakeIronClock(DateTime.utc(2026, 11, 30, 12, 0, 0));
      final db = await _seedPickerDb(clock);
      addTearDown(db.close);

      final connectivity = NetworkConnectivityMonitor(initialOnline: true);
      addTearDown(connectivity.dispose);

      final dio = createIronDioClient(
        httpClientAdapter: FakeHttpAdapter((RequestOptions opts, int _) async {
          if (opts.path == '/nutrition/foods/barcode/8400000000002') {
            return jsonResponseBody(<String, Object?>{
              'id': 'food-off-2',
              'name': 'Yogur Griego OFF',
              'brand': 'Danone',
              'barcode': '8400000000002',
              'source': 'openfoodfacts',
              'base_amount_g': 100.0,
              'default_serving_g': 125.0,
              'serving_label': 'g',
              'kcal': 60.0,
              'protein_g': 10.0,
              'carbs_g': 4.0,
              'fats_g': 0.2,
              'version': 1,
              'created_at_ms': clock.nowUtcMs(),
              'updated_at_ms': clock.nowUtcMs(),
            });
          }
          if (opts.path == '/nutrition/foods/barcode/8400000000999') {
            return emptyResponseBody(statusCode: 404);
          }
          return emptyResponseBody(statusCode: 404);
        }),
      );
      addTearDown(dio.close);

      late _FakeUiBarcodePort activePort;
      BarcodeScannerFailure? nextError;

      await tester.pumpWidget(
        _buildRouterApp(
          db: db,
          clock: clock,
          dio: dio,
          connectivity: connectivity,
          portFactory: () {
            activePort = _FakeUiBarcodePort()..nextStartFailure = nextError;
            return activePort;
          },
        ),
      );
      await tester.pumpAndSettle();

      // Verify 3 Picker tabs & search filter
      expect(find.text('Avena Local'), findsOneWidget);
      await tester.tap(find.text('Mis Recetas'));
      await tester.pumpAndSettle();
      expect(find.text('Bowl Proteico'), findsOneWidget);

      await tester.tap(find.text('Biblioteca'));
      await tester.pumpAndSettle();
      expect(find.text('Claras Pascual'), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('picker_search_input')),
        'Pascual',
      );
      await tester.pumpAndSettle();
      expect(find.text('Claras Pascual'), findsOneWidget);

      // 1) Local Drift hit via scanner
      await tester.tap(find.byKey(const Key('picker_scan_btn')));
      await tester.pumpAndSettle();
      expect(find.byType(BarcodeScannerScreen), findsOneWidget);

      activePort.emitCode('8400000000001');
      await tester.pumpAndSettle();
      for (var i = 0; i < 4; i++) {
        await tester.pump(Duration.zero);
      }
      expect(find.byType(FoodDetailScreen), findsOneWidget);
      expect(find.text('Avena Local'), findsOneWidget);
      expect(activePort.disposeCalls, 1);

      await tester.tap(find.byKey(const Key('subview_back_btn')));
      await tester.pumpAndSettle();

      // 2) Remote OpenFoodFacts hit cached locally -> opens FoodDetailScreen
      await tester.tap(find.byKey(const Key('picker_scan_btn')));
      await tester.pumpAndSettle();
      activePort.emitCode('8400000000002');
      await tester.pumpAndSettle();
      expect(find.byType(FoodDetailScreen), findsOneWidget);
      expect(find.text('Yogur Griego OFF'), findsOneWidget);

      await tester.tap(find.byKey(const Key('subview_back_btn')));
      await tester.pumpAndSettle();

      // 3) Barcode notFound (404) -> offers 'Crear producto con este código' -> CreateEditFoodScreen pre-filled
      await tester.tap(find.byKey(const Key('picker_scan_btn')));
      await tester.pumpAndSettle();
      activePort.emitCode('8400000000999');
      await tester.pumpAndSettle();
      expect(find.text('Producto no encontrado'), findsOneWidget);
      await tester.tap(find.byKey(const Key('scanner_create_manual_btn')));
      await tester.pumpAndSettle();

      expect(find.byType(CreateEditFoodScreen), findsOneWidget);
      final barcodeField = tester.widget<TextField>(
        find.byKey(const Key('cf_barcode_input')),
      );
      expect(barcodeField.controller?.text, '8400000000999');

      await tester.tap(find.byKey(const Key('subview_back_btn')));
      await tester.pumpAndSettle();

      // 4) Camera permission denied -> Spanish fallback card + clean dispose on back
      nextError = const BarcodeScannerFailure(
        code: 'CAMERA_PERMISSION_DENIED',
        message: 'Permiso de cámara denegado.',
        isPermissionDenied: true,
      );
      await tester.tap(find.byKey(const Key('picker_scan_btn')));
      await tester.pumpAndSettle();
      expect(find.text('Permiso de cámara denegado'), findsWidgets);
      await tester.tap(find.byKey(const Key('scanner_permission_back_btn')));
      await tester.pumpAndSettle();
      for (var i = 0; i < 4; i++) {
        await tester.pump(Duration.zero);
      }
      expect(activePort.disposeCalls, 1);
      expect(find.byType(FoodPickerScreen), findsOneWidget);

      await _flushDispose(tester);
    },
  );
}
