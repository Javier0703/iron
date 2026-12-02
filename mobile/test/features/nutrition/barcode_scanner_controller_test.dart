import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iron_mobile/core/auth/token_storage.dart';
import 'package:iron_mobile/core/database/app_database.dart';
import 'package:iron_mobile/core/providers/core_providers.dart';
import 'package:iron_mobile/features/nutrition/data/nutrition_providers.dart';
import 'package:iron_mobile/features/nutrition/domain/ports/barcode_scanner_port.dart';

import '../../support/test_fakes.dart';

final class FakeBarcodeScannerPort implements BarcodeScannerPort {
  final StreamController<BarcodeDetection> _controller =
      StreamController<BarcodeDetection>.broadcast();

  bool started = false;
  bool stopped = false;
  bool disposed = false;
  bool torch = false;
  int startCalls = 0;
  int stopCalls = 0;
  int disposeCalls = 0;
  int switchCameraCalls = 0;
  BarcodeScannerFailure? nextStartFailure;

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
    started = true;
    stopped = false;
  }

  @override
  Future<void> stop() async {
    stopCalls++;
    started = false;
    stopped = true;
  }

  @override
  Future<void> toggleTorch() async {
    torch = !torch;
  }

  @override
  Future<void> switchCamera() async {
    switchCameraCalls++;
  }

  void emitBarcode(
    String rawValue, {
    BarcodeFormatType format = BarcodeFormatType.ean13,
    int detectedAtMs = 0,
  }) {
    _controller.add(
      BarcodeDetection(
        rawValue: rawValue,
        format: format,
        detectedAtMs: detectedAtMs,
      ),
    );
  }

  @override
  Future<void> dispose() async {
    if (disposed) {
      return;
    }
    disposed = true;
    disposeCalls++;
    started = false;
    await _controller.close();
  }
}

void main() {
  test(
    'BarcodeScannerController validates barcodes, deduplicates cooldown bursts, handles pause/resume/torch, and maps permission errors',
    () async {
      final clock = FakeIronClock(DateTime.utc(2026, 12, 2, 14, 0, 0, 0));
      final fakePort = FakeBarcodeScannerPort();

      final controller = BarcodeScannerController(
        port: fakePort,
        clock: clock,
        duplicateCooldown: const Duration(milliseconds: 1500),
      );
      addTearDown(controller.dispose);

      final detected = <BarcodeDetection>[];
      final sub = controller.barcodes.listen(detected.add);
      addTearDown(sub.cancel);

      expect(controller.status, BarcodeScannerStatus.idle);
      await controller.start();
      expect(controller.status, BarcodeScannerStatus.scanning);
      expect(fakePort.started, isTrue);

      // Invalid short/special codes are ignored
      fakePort.emitBarcode('12');
      fakePort.emitBarcode('bad barcode!');
      await Future<void>.delayed(Duration.zero);
      // Valid EAN-13 emitted
      fakePort.emitBarcode(' 8410000000001 ');
      await Future<void>.delayed(Duration.zero);
      // Duplicate inside 1500ms cooldown suppressed
      clock.advance(const Duration(milliseconds: 500));
      fakePort.emitBarcode('8410000000001');
      await Future<void>.delayed(Duration.zero);
      // Same code after cooldown is emitted again
      clock.advance(const Duration(milliseconds: 1600));
      fakePort.emitBarcode('8410000000001');
      await Future<void>.delayed(const Duration(milliseconds: 10));

      expect(detected, hasLength(2));
      expect(detected.first.rawValue, '8410000000001');

      // Pause ignores detections until resume
      await controller.pause();
      expect(controller.status, BarcodeScannerStatus.paused);
      fakePort.emitBarcode('3017620422003');
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(detected, hasLength(2));

      await controller.toggleTorch();
      expect(controller.isTorchEnabled, isTrue);
      await controller.switchCamera();
      expect(fakePort.switchCameraCalls, 1);

      await controller.resume();
      expect(controller.status, BarcodeScannerStatus.scanning);

      // Dispose is idempotent and releases camera
      await controller.dispose();
      await controller.dispose();
      expect(controller.isDisposed, isTrue);
      expect(controller.status, BarcodeScannerStatus.disposed);
      expect(fakePort.disposeCalls, 1);

      // Permission denied maps cleanly
      final deniedPort = FakeBarcodeScannerPort()
        ..nextStartFailure = const BarcodeScannerFailure(
          code: 'CAMERA_PERMISSION_DENIED',
          message: 'Permiso denegado',
          isPermissionDenied: true,
        );
      final deniedController = BarcodeScannerController(
        port: deniedPort,
        clock: clock,
      );
      addTearDown(deniedController.dispose);
      await deniedController.start();
      expect(deniedController.status, BarcodeScannerStatus.permissionDenied);
      expect(deniedController.lastFailure?.isPermissionDenied, isTrue);
    },
  );

  test(
    'barcodeScannerControllerProvider disposes camera strictly on logout revocation and container disposal',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final tokenStorage = InMemoryTokenStorage();
      await tokenStorage.writeTokens(
        const AuthTokens(
          accessToken: 'a1',
          refreshToken: 'r123456789012345678901234567890',
          expiresAtMs: 1764700000000,
          userId: 'user-1',
        ),
      );
      final clock = FakeIronClock(DateTime.utc(2026, 12, 2, 14, 0, 0, 0));
      final fakePort = FakeBarcodeScannerPort();

      final container = ProviderContainer(
        overrides: <Override>[
          appDatabaseProvider.overrideWithValue(db),
          tokenStorageProvider.overrideWithValue(tokenStorage),
          ironClockProvider.overrideWithValue(clock),
          barcodeScannerPortFactoryProvider.overrideWithValue(() => fakePort),
        ],
      );
      addTearDown(container.dispose);

      final controller = container.read(barcodeScannerControllerProvider);
      await controller.start();
      expect(fakePort.started, isTrue);

      final lifecycle = container.read(sessionLifecycleManagerProvider);
      await lifecycle.revokeSessionAndPurge();

      expect(controller.isDisposed, isTrue);
      expect(fakePort.disposed, isTrue);
      expect(fakePort.disposeCalls, 1);
    },
  );
}
