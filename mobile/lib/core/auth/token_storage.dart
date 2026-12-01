import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Immutable persisted authentication token pair and identity metadata.
final class AuthTokens {
  const AuthTokens({
    required this.accessToken,
    required this.refreshToken,
    required this.expiresAtMs,
    required this.userId,
  });

  factory AuthTokens.fromJson(Map<String, Object?> json) {
    final accessToken = json['access_token'];
    final refreshToken = json['refresh_token'];
    final expiresAtMs = json['expires_at_ms'];
    final userId = json['user_id'];
    if (accessToken is! String ||
        accessToken.isEmpty ||
        refreshToken is! String ||
        refreshToken.isEmpty ||
        expiresAtMs is! int ||
        userId is! String ||
        userId.isEmpty) {
      throw const FormatException('Malformed stored AuthTokens payload.');
    }
    return AuthTokens(
      accessToken: accessToken,
      refreshToken: refreshToken,
      expiresAtMs: expiresAtMs,
      userId: userId,
    );
  }

  final String accessToken;
  final String refreshToken;
  final int expiresAtMs;
  final String userId;

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'access_token': accessToken,
      'refresh_token': refreshToken,
      'expires_at_ms': expiresAtMs,
      'user_id': userId,
    };
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is AuthTokens &&
            other.accessToken == accessToken &&
            other.refreshToken == refreshToken &&
            other.expiresAtMs == expiresAtMs &&
            other.userId == userId;
  }

  @override
  int get hashCode => Object.hash(accessToken, refreshToken, expiresAtMs, userId);
}

/// Secure credential persistence contract (Keychain / EncryptedSharedPreferences).
abstract interface class TokenStorage {
  Future<AuthTokens?> readTokens();
  Future<void> writeTokens(AuthTokens tokens);
  Future<void> clearTokens();
}

/// Production [TokenStorage] backed by `flutter_secure_storage`.
final class SecureTokenStorage implements TokenStorage {
  SecureTokenStorage({FlutterSecureStorage? storage})
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(encryptedSharedPreferences: true),
              iOptions: IOSOptions(
                accessibility: KeychainAccessibility.first_unlock_this_device,
              ),
            );

  static const String _sessionKey = 'iron_auth_session_v1';

  final FlutterSecureStorage _storage;

  @override
  Future<AuthTokens?> readTokens() async {
    final raw = await _storage.read(key: _sessionKey);
    if (raw == null || raw.isEmpty) {
      return null;
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, Object?>) {
        return null;
      }
      return AuthTokens.fromJson(decoded);
    } on FormatException {
      await _storage.delete(key: _sessionKey);
      return null;
    }
  }

  @override
  Future<void> writeTokens(AuthTokens tokens) async {
    await _storage.write(
      key: _sessionKey,
      value: jsonEncode(tokens.toJson()),
    );
  }

  @override
  Future<void> clearTokens() async {
    await _storage.delete(key: _sessionKey);
  }
}
