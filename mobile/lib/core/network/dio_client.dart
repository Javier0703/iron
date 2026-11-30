import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

/// Domain-level network failure mapped from remote Dio errors (never imported in UI).
class ApiFailure implements Exception {
  const ApiFailure({
    required this.code,
    required this.message,
    this.statusCode,
    this.requestId,
  });

  final String code;
  final String message;
  final int? statusCode;
  final String? requestId;

  @override
  String toString() => 'ApiFailure($code, status=$statusCode, req=$requestId): $message';
}

const String _defaultBaseUrl = String.fromEnvironment(
  'IRON_API_BASE_URL',
  defaultValue: 'http://10.0.2.2:8080/api/v1',
);

/// Builds the base Dio client exclusively for remote repositories and `SyncWorker`.
Dio createIronDioClient({String baseUrl = _defaultBaseUrl}) {
  const uuid = Uuid();
  final dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 8),
      receiveTimeout: const Duration(seconds: 12),
      sendTimeout: const Duration(seconds: 12),
      headers: const <String, String>{
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
    ),
  );

  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (RequestOptions options, RequestInterceptorHandler handler) {
        options.headers['X-Request-ID'] ??= uuid.v7();
        handler.next(options);
      },
    ),
  );

  return dio;
}

final Provider<Dio> ironDioProvider = Provider<Dio>((Ref ref) {
  final client = createIronDioClient();
  ref.onDispose(client.close);
  return client;
});
