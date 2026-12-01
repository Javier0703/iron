import 'dart:async';

import 'package:dio/dio.dart';
import 'package:iron_mobile/core/auth/auth_models.dart';
import 'package:iron_mobile/core/auth/session_lifecycle_manager.dart';
import 'package:iron_mobile/core/auth/token_storage.dart';
import 'package:uuid/uuid.dart';

/// Serializes 401 refresh rotation via [QueuedInterceptor] so concurrent unauthorized
/// requests trigger exactly ONE `POST /api/v1/auth/refresh` without causing
/// refresh-token family reuse detection on the backend.
final class AuthInterceptor extends QueuedInterceptor {
  AuthInterceptor({
    required Dio ownerDio,
    required TokenStorage tokenStorage,
    required SessionLifecycleManager sessionLifecycle,
    Future<void> Function(AuthSessionDto session)? onSessionRefreshed,
    Uuid uuid = const Uuid(),
  })  : _ownerDio = ownerDio,
        _tokenStorage = tokenStorage,
        _sessionLifecycle = sessionLifecycle,
        _onSessionRefreshed = onSessionRefreshed,
        _uuid = uuid;

  static const String _retriedExtraKey = '_iron_auth_retried';

  static const Set<String> _publicPaths = <String>{
    '/health',
    '/auth/register',
    '/auth/login',
    '/auth/refresh',
    '/auth/oauth',
    '/auth/oauth/google',
    '/auth/oauth/apple',
    '/auth/forgot-password',
    '/auth/reset-password',
  };

  final Dio _ownerDio;
  final TokenStorage _tokenStorage;
  final SessionLifecycleManager _sessionLifecycle;
  final Future<void> Function(AuthSessionDto session)? _onSessionRefreshed;
  final Uuid _uuid;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (_isPublicPath(options.path)) {
      handler.next(options);
      return;
    }

    final existingAuth = options.headers['Authorization'];
    if (existingAuth is String && existingAuth.isNotEmpty) {
      handler.next(options);
      return;
    }

    final tokens = await _tokenStorage.readTokens();
    if (tokens != null && tokens.accessToken.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer ${tokens.accessToken}';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final statusCode = err.response?.statusCode;
    final requestOptions = err.requestOptions;

    if (statusCode != 401 ||
        _isPublicPath(requestOptions.path) ||
        _normalizePath(requestOptions.path) == '/auth/logout') {
      handler.next(err);
      return;
    }

    if (requestOptions.extra[_retriedExtraKey] == true) {
      await _safeRevokeAndPurge();
      handler.reject(err);
      return;
    }

    final stored = await _tokenStorage.readTokens();
    if (stored == null || stored.refreshToken.isEmpty) {
      if (_sessionLifecycle.currentState.status !=
          AuthSessionStatus.unauthenticated) {
        await _safeRevokeAndPurge();
      }
      handler.reject(err);
      return;
    }

    final failedToken = _extractBearerToken(requestOptions.headers['Authorization']);
    String activeAccessToken;

    // If another queued 401 already rotated the stored token, reuse it directly
    // instead of sending a second refresh request with an already-rotated token.
    if (failedToken != null &&
        failedToken.isNotEmpty &&
        failedToken != stored.accessToken) {
      activeAccessToken = stored.accessToken;
    } else {
      final refreshOutcome = await _performSingleRefresh(stored.refreshToken);
      if (refreshOutcome.error != null) {
        if (refreshOutcome.shouldRevokeSession) {
          await _safeRevokeAndPurge();
        }
        handler.reject(refreshOutcome.error!);
        return;
      }
      activeAccessToken = refreshOutcome.accessToken!;
    }

    try {
      final retryResponse = await _retryWithToken(requestOptions, activeAccessToken);
      handler.resolve(retryResponse);
    } on DioException catch (retryError) {
      if (retryError.response?.statusCode == 401) {
        await _safeRevokeAndPurge();
      }
      handler.reject(retryError);
    }
  }

  Future<_RefreshOutcome> _performSingleRefresh(String refreshToken) async {
    final refreshDio = _newBareDio();
    try {
      final response = await refreshDio.post<Map<String, Object?>>(
        '/auth/refresh',
        data: <String, Object?>{'refresh_token': refreshToken},
        options: Options(
          headers: <String, Object?>{'X-Request-ID': _uuid.v7()},
        ),
      );
      final data = response.data;
      if (data == null) {
        return _RefreshOutcome.failure(
          DioException(
            requestOptions: response.requestOptions,
            response: response,
            type: DioExceptionType.badResponse,
            message: 'Empty refresh response payload.',
          ),
          shouldRevokeSession: true,
        );
      }

      final session = AuthSessionDto.fromJson(data);
      await _tokenStorage.writeTokens(
        AuthTokens(
          accessToken: session.accessToken,
          refreshToken: session.refreshToken,
          expiresAtMs: session.expiresAtMs,
          userId: session.user.id,
        ),
      );
      _sessionLifecycle.markAuthenticated(session.user.id);
      final onRefreshed = _onSessionRefreshed;
      if (onRefreshed != null) {
        await onRefreshed(session);
      }
      return _RefreshOutcome.success(session.accessToken);
    } on DioException catch (dioErr) {
      final code = dioErr.response?.statusCode;
      final revoke = code == 400 || code == 401 || code == 403;
      return _RefreshOutcome.failure(dioErr, shouldRevokeSession: revoke);
    } on FormatException catch (formatErr) {
      return _RefreshOutcome.failure(
        DioException(
          requestOptions: RequestOptions(path: '/auth/refresh'),
          type: DioExceptionType.badResponse,
          error: formatErr,
          message: formatErr.message,
        ),
        shouldRevokeSession: true,
      );
    }
  }

  Future<Response<Object?>> _retryWithToken(
    RequestOptions original,
    String accessToken,
  ) async {
    final retryDio = _newBareDio();
    final headers = Map<String, Object?>.from(original.headers);
    headers['Authorization'] = 'Bearer $accessToken';
    headers['X-Request-ID'] = _uuid.v7();

    final extra = Map<String, Object?>.from(original.extra);
    extra[_retriedExtraKey] = true;

    return retryDio.request<Object?>(
      original.path,
      data: original.data,
      queryParameters: original.queryParameters,
      cancelToken: original.cancelToken,
      onSendProgress: original.onSendProgress,
      onReceiveProgress: original.onReceiveProgress,
      options: Options(
        method: original.method,
        sendTimeout: original.sendTimeout,
        receiveTimeout: original.receiveTimeout,
        extra: extra,
        headers: headers,
        responseType: original.responseType,
        contentType: original.contentType,
        validateStatus: original.validateStatus,
        receiveDataWhenStatusError: original.receiveDataWhenStatusError,
        followRedirects: original.followRedirects,
        maxRedirects: original.maxRedirects,
      ),
    );
  }

  // _ownerDio owns the shared HttpClientAdapter lifecycle; temporary bare Dio instances
  // share that adapter without closing it after refresh/retry calls.
  Dio _newBareDio() {
    final dio = Dio(
      BaseOptions(
        baseUrl: _ownerDio.options.baseUrl,
        connectTimeout: _ownerDio.options.connectTimeout,
        receiveTimeout: _ownerDio.options.receiveTimeout,
        sendTimeout: _ownerDio.options.sendTimeout,
        headers: Map<String, Object?>.from(_ownerDio.options.headers),
      ),
    );
    dio.httpClientAdapter = _ownerDio.httpClientAdapter;
    return dio;
  }

  Future<void> _safeRevokeAndPurge() async {
    try {
      await _sessionLifecycle.revokeSessionAndPurge();
    } on StateError {
      // Tokens and DB were already cleared inside revokeSessionAndPurge.
    }
  }

  bool _isPublicPath(String rawPath) {
    final normalized = _normalizePath(rawPath);
    return _publicPaths.contains(normalized);
  }

  String _normalizePath(String rawPath) {
    var path = rawPath.trim();
    if (path.startsWith('http://') || path.startsWith('https://')) {
      path = Uri.parse(path).path;
    }
    if (path.startsWith('/api/v1')) {
      path = path.substring('/api/v1'.length);
    }
    if (!path.startsWith('/')) {
      path = '/$path';
    }
    return path;
  }

  String? _extractBearerToken(Object? headerValue) {
    if (headerValue is! String) {
      return null;
    }
    const prefix = 'Bearer ';
    if (!headerValue.startsWith(prefix)) {
      return null;
    }
    return headerValue.substring(prefix.length).trim();
  }
}

final class _RefreshOutcome {
  const _RefreshOutcome._({
    this.accessToken,
    this.error,
    this.shouldRevokeSession = false,
  });

  const _RefreshOutcome.success(String accessToken)
      : this._(accessToken: accessToken);

  const _RefreshOutcome.failure(
    DioException error, {
    required bool shouldRevokeSession,
  }) : this._(error: error, shouldRevokeSession: shouldRevokeSession);

  final String? accessToken;
  final DioException? error;
  final bool shouldRevokeSession;
}
