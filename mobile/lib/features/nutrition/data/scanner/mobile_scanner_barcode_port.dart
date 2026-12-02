import 'dart:async';

import 'package:iron_mobile/core/time/iron_clock.dart';
import 'package:iron_mobile/features/nutrition/domain/ports/barcode_scanner_port.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

/// Production [BarcodeScannerPort] backed by `package:mobile_scanner`.
final class MobileScannerBarcodePort implements BarcodeScannerPort {
  MobileScannerBarcodePort({
    required IronClock clock,
    MobileScannerController? controller,
  })  : _clock = clock,
        _controller = controller ??
            MobileScannerController(
              autoStart: false,
              detectionSpeed: DetectionSpeed.normal,
              returnImage: false,
              formats: const <BarcodeFormat>[
                BarcodeFormat.ean13,
                BarcodeFormat.ean8,
                BarcodeFormat.upcA,
                BarcodeFormat.upcE,
                BarcodeFormat.code128,
                BarcodeFormat.code39,
                BarcodeFormat.qrCode,
              ],
            ) {
    _nativeSub = _controller.barcodes.listen(
      _onCapture,
      onError: _onNativeError,
    );
  }

  final IronClock _clock;
  final MobileScannerController _controller;
  final StreamController<BarcodeDetection> _detectionsController =
      StreamController<BarcodeDetection>.broadcast();

  StreamSubscription<BarcodeCapture>? _nativeSub;
  bool _disposed = false;

  /// Exposed exclusively for binding the `MobileScanner` widget in presentation (Part 2B-2).
  MobileScannerController get nativeController => _controller;

  @override
  Stream<BarcodeDetection> get detections => _detectionsController.stream;

  @override
  bool get isTorchEnabled =>
      !_disposed && _controller.value.torchState == TorchState.on;

  @override
  Future<void> start() async {
    if (_disposed) {
      throw const BarcodeScannerFailure(
        code: 'SCANNER_DISPOSED',
        message: 'El escáner ya ha sido cerrado.',
      );
    }
    try {
      await _controller.start();
      final stateError = _controller.value.error;
      if (stateError != null) {
        throw _mapMobileScannerException(stateError);
      }
    } on MobileScannerException catch (err) {
      throw _mapMobileScannerException(err);
    }
  }

  @override
  Future<void> stop() async {
    if (_disposed) {
      return;
    }
    try {
      await _controller.stop();
    } on MobileScannerException catch (err) {
      throw _mapMobileScannerException(err);
    }
  }

  @override
  Future<void> toggleTorch() async {
    if (_disposed) {
      return;
    }
    try {
      await _controller.toggleTorch();
    } on MobileScannerException catch (err) {
      throw _mapMobileScannerException(err);
    }
  }

  @override
  Future<void> switchCamera() async {
    if (_disposed) {
      return;
    }
    try {
      await _controller.switchCamera();
    } on MobileScannerException catch (err) {
      throw _mapMobileScannerException(err);
    }
  }

  @override
  Future<void> dispose() async {
    if (_disposed) {
      return;
    }
    _disposed = true;
    await _nativeSub?.cancel();
    _nativeSub = null;
    try {
      await _controller.dispose();
    } finally {
      if (!_detectionsController.isClosed) {
        await _detectionsController.close();
      }
    }
  }

  void _onCapture(BarcodeCapture capture) {
    if (_disposed || _detectionsController.isClosed) {
      return;
    }
    final nowMs = _clock.nowUtcMs();
    for (final barcode in capture.barcodes) {
      final raw = (barcode.rawValue ?? barcode.displayValue)?.trim();
      if (raw == null || raw.isEmpty) {
        continue;
      }
      _detectionsController.add(
        BarcodeDetection(
          rawValue: raw,
          format: _mapFormat(barcode.format),
          detectedAtMs: nowMs,
        ),
      );
      break;
    }
  }

  void _onNativeError(Object error, StackTrace stackTrace) {
    if (_disposed || _detectionsController.isClosed) {
      return;
    }
    if (error is MobileScannerException) {
      _detectionsController.addError(_mapMobileScannerException(error));
      return;
    }
    _detectionsController.addError(
      BarcodeScannerFailure(
        code: 'SCANNER_FRAME_ERROR',
        message: error.toString(),
      ),
    );
  }

  BarcodeScannerFailure _mapMobileScannerException(MobileScannerException err) {
    return switch (err.errorCode) {
      MobileScannerErrorCode.permissionDenied => const BarcodeScannerFailure(
          code: 'CAMERA_PERMISSION_DENIED',
          message: 'Permiso de cámara denegado.',
          isPermissionDenied: true,
        ),
      MobileScannerErrorCode.unsupported => const BarcodeScannerFailure(
          code: 'CAMERA_UNAVAILABLE',
          message: 'No hay cámara disponible en este dispositivo.',
          isHardwareUnavailable: true,
        ),
      _ => BarcodeScannerFailure(
          code: err.errorCode.name,
          message: err.errorDetails?.message ?? err.errorCode.message,
        ),
    };
  }

  BarcodeFormatType _mapFormat(BarcodeFormat format) {
    return switch (format) {
      BarcodeFormat.ean13 => BarcodeFormatType.ean13,
      BarcodeFormat.ean8 => BarcodeFormatType.ean8,
      BarcodeFormat.upcA => BarcodeFormatType.upcA,
      BarcodeFormat.upcE => BarcodeFormatType.upcE,
      BarcodeFormat.code128 => BarcodeFormatType.code128,
      BarcodeFormat.code39 => BarcodeFormatType.code39,
      BarcodeFormat.qrCode => BarcodeFormatType.qrCode,
      _ => BarcodeFormatType.unknown,
    };
  }
}
