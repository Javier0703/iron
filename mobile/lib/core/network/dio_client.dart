import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iron_mobile/core/auth/auth_models.dart';
import 'package:iron_mobile/core/auth/session_lifecycle_manager.dart';
import 'package:iron_mobile/core/auth/token_storage.dart';
import 'package:iron_mobile/core/network/auth_interceptor.dart';
import 'package:uuid/uuid.dart';

/// Domain-level network failure mapped from remote Dio errors (never imported in UI).
class ApiFailure implements Exception {
  const ApiFailure({
    required this.code,
    required this.message,
    this.statusCode,
    this.requestId,
    this.details,
  });

  /// Maps any [DioException] into a deterministic domain [ApiFailure].
  factory ApiFailure.fromDioException(DioException error) {
    final existing = error.error;
    if (existing is ApiFailure) {
      return existing;
    }

    final response = error.response;
    final statusCode = response?.statusCode;
    final data = response?.data;
    if (data is Map<String, Object?>) {
      final code = data['code'];
      final message = data['message'];
      final requestId = data['request_id'];
      final detailsRaw = data['details'];
      if (code is String && message is String) {
        return ApiFailure(
          code: code,
          message: message,
          statusCode: statusCode,
          requestId: requestId is String ? requestId : null,
          details: detailsRaw is Map<String, Object?> ? detailsRaw : null,
        );
      }
    }

    return switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout =>
        ApiFailure(
          code: 'NETWORK_TIMEOUT',
          message: 'La petición ha superado el tiempo de espera.',
          statusCode: statusCode,
        ),
      DioExceptionType.connectionError => ApiFailure(
          code: 'NETWORK_UNAVAILABLE',
          message: 'Sin conexión con el servidor de IRON.',
          statusCode: statusCode,
        ),
      DioExceptionType.cancel => ApiFailure(
          code: 'REQUEST_CANCELLED',
          message: 'La petición fue cancelada.',
          statusCode: statusCode,
        ),
      _ => ApiFailure(
          code: statusCode == 401 ? 'UNAUTHORIZED' : 'HTTP_ERROR',
          message: error.message ?? 'Error de comunicación con el servidor.',
          statusCode: statusCode,
        ),
    };
  }

  final String code;
  final String message;
  final int? statusCode;
  final String? requestId;
  final Map<String, Object?>? details;

  bool get isUnauthorized => statusCode == 401 || code == 'UNAUTHORIZED';
  bool get isConflict => statusCode == 409;
  bool get isValidationError => statusCode == 400 || statusCode == 422;
  bool get isEntitlementLimitReached => code == 'ENTITLEMENT_LIMIT_REACHED';
  bool get isNetworkError =>
      code == 'NETWORK_TIMEOUT' || code == 'NETWORK_UNAVAILABLE';

  @override
  String toString() =>
      'ApiFailure($code, status=$statusCode, req=$requestId): $message';
}

const String _envBaseUrl = String.fromEnvironment('IRON_API_BASE_URL');

/// Resolves the platform-appropriate default API base URL unless overridden via
/// `--dart-define=IRON_API_BASE_URL=...` or explicit test overrides.
String resolveDefaultIronBaseUrl({
  String? envOverride,
  TargetPlatform? platformOverride,
  bool? isWebOverride,
}) {
  final configured = (envOverride ?? _envBaseUrl).trim();
  if (configured.isNotEmpty) {
    return configured;
  }
  final isWeb = isWebOverride ?? kIsWeb;
  if (isWeb) {
    return 'http://127.0.0.1:8080/api/v1';
  }
  final platform = platformOverride ?? defaultTargetPlatform;
  if (platform == TargetPlatform.android) {
    return 'http://10.0.2.2:8080/api/v1';
  }
  return 'http://127.0.0.1:8080/api/v1';
}

/// Builds the IRON Dio client exclusively for remote repositories and `SyncEngine`.
/// When [tokenStorage] and [sessionLifecycle] are provided, attaches [AuthInterceptor]
/// for Bearer injection and serialized single-flight refresh token rotation.
Dio createIronDioClient({
  String? baseUrl,
  TokenStorage? tokenStorage,
  SessionLifecycleManager? sessionLifecycle,
  Future<void> Function(AuthSessionDto session)? onSessionRefreshed,
  HttpClientAdapter? httpClientAdapter,
  Uuid uuid = const Uuid(),
}) {
  final dio = Dio(
    BaseOptions(
      baseUrl: baseUrl ?? resolveDefaultIronBaseUrl(),
      connectTimeout: const Duration(seconds: 8),
      receiveTimeout: const Duration(seconds: 12),
      sendTimeout: const Duration(seconds: 12),
      headers: const <String, String>{
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
    ),
  );

  if (httpClientAdapter != null) {
    dio.httpClientAdapter = httpClientAdapter;
  }

  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (RequestOptions options, RequestInterceptorHandler handler) {
        options.headers['X-Request-ID'] ??= uuid.v7();
        handler.next(options);
      },
    ),
  );

  if (tokenStorage != null && sessionLifecycle != null) {
    dio.interceptors.add(
      AuthInterceptor(
        ownerDio: dio,
        tokenStorage: tokenStorage,
        sessionLifecycle: sessionLifecycle,
        onSessionRefreshed: onSessionRefreshed,
        uuid: uuid,
      ),
    );
  }

  return dio;
}

final Provider<Dio> ironDioProvider = Provider<Dio>((Ref ref) {
  final client = createIronDioClient();
  ref.onDispose(client.close);
  return client;
});
