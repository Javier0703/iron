import 'package:flutter_riverpod/flutter_riverpod.dart';

enum BiometricAuthStatus {
  success,
  unsupported,
  cancelled,
  failed,
}

final class BiometricAuthResult {
  const BiometricAuthResult({
    required this.status,
    this.message,
  });

  final BiometricAuthStatus status;
  final String? message;

  bool get isSuccess => status == BiometricAuthStatus.success;
}

/// Decoupled biometric port so presentation degrades safely when hardware/platform
/// biometrics are unavailable without coupling to native plugins in CI/headless builds.
abstract interface class BiometricAuthService {
  Future<bool> isSupported();

  Future<BiometricAuthResult> authenticate({required String reason});
}

/// Default safe fallback returning [BiometricAuthStatus.unsupported] cleanly.
final class UnsupportedBiometricAuthService implements BiometricAuthService {
  const UnsupportedBiometricAuthService();

  @override
  Future<bool> isSupported() async => false;

  @override
  Future<BiometricAuthResult> authenticate({required String reason}) async {
    return const BiometricAuthResult(
      status: BiometricAuthStatus.unsupported,
      message: 'Biometría no disponible en este dispositivo o entorno.',
    );
  }
}

final Provider<BiometricAuthService> biometricAuthServiceProvider =
    Provider<BiometricAuthService>(
  (Ref ref) => const UnsupportedBiometricAuthService(),
);
