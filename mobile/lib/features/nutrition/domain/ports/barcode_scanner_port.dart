import 'dart:async';

import 'package:iron_mobile/core/auth/session_lifecycle_manager.dart';
import 'package:iron_mobile/core/time/iron_clock.dart';

/// Lifecycle states of the decoupled barcode scanner.
enum BarcodeScannerStatus {
  idle,
  starting,
  scanning,
  paused,
  permissionDenied,
  unavailable,
  error,
  disposed,
}

/// Supported retail and QR barcode symbologies.
enum BarcodeFormatType {
  ean13,
  ean8,
  upcA,
  upcE,
  code128,
  code39,
  qrCode,
  unknown,
}

/// Validated barcode detection emitted by [BarcodeScannerPort].
final class BarcodeDetection {
  const BarcodeDetection({
    required this.rawValue,
    required this.format,
    required this.detectedAtMs,
  });

  final String rawValue;
  final BarcodeFormatType format;
  final int detectedAtMs;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is BarcodeDetection &&
            other.rawValue == rawValue &&
            other.format == format &&
            other.detectedAtMs == detectedAtMs;
  }

  @override
  int get hashCode => Object.hash(rawValue, format, detectedAtMs);
}

/// Typed failure emitted by [BarcodeScannerPort] implementations.
final class BarcodeScannerFailure implements Exception {
  const BarcodeScannerFailure({
    required this.code,
    required this.message,
    this.isPermissionDenied = false,
    this.isHardwareUnavailable = false,
  });

  final String code;
  final String message;
  final bool isPermissionDenied;
  final bool isHardwareUnavailable;

  @override
  String toString() => 'BarcodeScannerFailure($code): $message';
}

/// Hexagonal port abstracting native camera barcode scanning so scanning logic
/// can be verified 100% deterministically without camera hardware.
abstract interface class BarcodeScannerPort {
  Stream<BarcodeDetection> get detections;
  bool get isTorchEnabled;

  Future<void> start();
  Future<void> stop();
  Future<void> toggleTorch();
  Future<void> switchCamera();
  Future<void> dispose();
}

/// Hardware-decoupled controller managing scanner lifecycle, format validation,
/// burst deduplication, and strict camera disposal on screen exit or logout.
final class BarcodeScannerController {
  BarcodeScannerController({
    required BarcodeScannerPort port,
    required IronClock clock,
    SessionLifecycleManager? sessionLifecycle,
    Duration duplicateCooldown = const Duration(milliseconds: 1500),
  })  : _port = port,
        _clock = clock,
        _duplicateCooldownMs = duplicateCooldown.inMilliseconds {
    _unregisterLifecycleCleanup =
        sessionLifecycle?.registerCleanupCallback(dispose);
    _portSub = _port.detections.listen(
      _handleRawDetection,
      onError: _handlePortError,
    );
  }

  static final RegExp validBarcodePattern = RegExp(r'^[A-Za-z0-9._:-]{4,64}$');

  final BarcodeScannerPort _port;
  final IronClock _clock;
  final int _duplicateCooldownMs;

  final StreamController<BarcodeScannerStatus> _statusController =
      StreamController<BarcodeScannerStatus>.broadcast();
  final StreamController<BarcodeDetection> _barcodeController =
      StreamController<BarcodeDetection>.broadcast();

  StreamSubscription<BarcodeDetection>? _portSub;
  void Function()? _unregisterLifecycleCleanup;

  BarcodeScannerStatus _status = BarcodeScannerStatus.idle;
  BarcodeScannerFailure? _lastFailure;
  String? _lastEmittedCode;
  int? _lastEmittedAtMs;
  bool _disposed = false;

  BarcodeScannerPort get port => _port;
  BarcodeScannerStatus get status => _status;
  BarcodeScannerFailure? get lastFailure => _lastFailure;
  bool get isTorchEnabled => !_disposed && _port.isTorchEnabled;
  bool get isDisposed => _disposed;

  Stream<BarcodeScannerStatus> get statusStream => _statusController.stream;
  Stream<BarcodeDetection> get barcodes => _barcodeController.stream;

  Future<void> start() async {
    if (_disposed) {
      return;
    }
    _lastFailure = null;
    _setStatus(BarcodeScannerStatus.starting);
    try {
      await _port.start();
      if (_disposed) {
        await _port.stop();
        return;
      }
      _setStatus(BarcodeScannerStatus.scanning);
    } on BarcodeScannerFailure catch (err) {
      _applyFailure(err);
    } on Object catch (err) {
      _applyFailure(
        BarcodeScannerFailure(
          code: 'SCANNER_START_ERROR',
          message: err.toString(),
        ),
      );
    }
  }

  Future<void> pause() async {
    if (_disposed || _status != BarcodeScannerStatus.scanning) {
      return;
    }
    _setStatus(BarcodeScannerStatus.paused);
    try {
      await _port.stop();
    } on BarcodeScannerFailure catch (err) {
      _applyFailure(err);
    } on Object catch (err) {
      _applyFailure(
        BarcodeScannerFailure(
          code: 'SCANNER_PAUSE_ERROR',
          message: err.toString(),
        ),
      );
    }
  }

  Future<void> resume() async {
    if (_disposed || _status == BarcodeScannerStatus.scanning) {
      return;
    }
    await start();
  }

  Future<void> stop() async {
    if (_disposed) {
      return;
    }
    try {
      await _port.stop();
      if (!_disposed) {
        _setStatus(BarcodeScannerStatus.idle);
      }
    } on BarcodeScannerFailure catch (err) {
      _applyFailure(err);
    } on Object catch (err) {
      _applyFailure(
        BarcodeScannerFailure(
          code: 'SCANNER_STOP_ERROR',
          message: err.toString(),
        ),
      );
    }
  }

  Future<void> toggleTorch() async {
    if (_disposed) {
      return;
    }
    try {
      await _port.toggleTorch();
    } on BarcodeScannerFailure catch (err) {
      _applyFailure(err);
    } on Object catch (err) {
      _applyFailure(
        BarcodeScannerFailure(
          code: 'SCANNER_TORCH_ERROR',
          message: err.toString(),
        ),
      );
    }
  }

  Future<void> switchCamera() async {
    if (_disposed) {
      return;
    }
    try {
      await _port.switchCamera();
    } on BarcodeScannerFailure catch (err) {
      _applyFailure(err);
    } on Object catch (err) {
      _applyFailure(
        BarcodeScannerFailure(
          code: 'SCANNER_CAMERA_SWITCH_ERROR',
          message: err.toString(),
        ),
      );
    }
  }

  /// Idempotently stops and releases camera hardware and closes all streams.
  Future<void> dispose() async {
    if (_disposed) {
      return;
    }
    _disposed = true;
    _setStatus(BarcodeScannerStatus.disposed);

    final unregister = _unregisterLifecycleCleanup;
    _unregisterLifecycleCleanup = null;
    unregister?.call();

    unawaited(_portSub?.cancel());
    _portSub = null;

    try {
      await _port.dispose();
    } finally {
      if (!_statusController.isClosed) {
        unawaited(_statusController.close());
      }
      if (!_barcodeController.isClosed) {
        unawaited(_barcodeController.close());
      }
    }
  }

  void _handleRawDetection(BarcodeDetection detection) {
    if (_disposed || _status != BarcodeScannerStatus.scanning) {
      return;
    }
    final cleaned = detection.rawValue.trim();
    if (!validBarcodePattern.hasMatch(cleaned)) {
      return;
    }

    final nowMs =
        detection.detectedAtMs > 0 ? detection.detectedAtMs : _clock.nowUtcMs();
    if (_lastEmittedCode == cleaned &&
        _lastEmittedAtMs != null &&
        (nowMs - _lastEmittedAtMs!).abs() < _duplicateCooldownMs) {
      return;
    }

    _lastEmittedCode = cleaned;
    _lastEmittedAtMs = nowMs;

    if (!_barcodeController.isClosed) {
      _barcodeController.add(
        BarcodeDetection(
          rawValue: cleaned,
          format: detection.format,
          detectedAtMs: nowMs,
        ),
      );
    }
  }

  void _handlePortError(Object error, StackTrace stackTrace) {
    if (_disposed) {
      return;
    }
    if (error is BarcodeScannerFailure) {
      _applyFailure(error);
      return;
    }
    _applyFailure(
      BarcodeScannerFailure(
        code: 'SCANNER_STREAM_ERROR',
        message: error.toString(),
      ),
    );
  }

  void _applyFailure(BarcodeScannerFailure failure) {
    if (_disposed) {
      return;
    }
    _lastFailure = failure;
    if (failure.isPermissionDenied) {
      _setStatus(BarcodeScannerStatus.permissionDenied);
    } else if (failure.isHardwareUnavailable) {
      _setStatus(BarcodeScannerStatus.unavailable);
    } else {
      _setStatus(BarcodeScannerStatus.error);
    }
  }

  void _setStatus(BarcodeScannerStatus next) {
    _status = next;
    if (!_statusController.isClosed) {
      _statusController.add(next);
    }
  }
}
