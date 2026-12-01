import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:iron_mobile/core/auth/token_storage.dart';
import 'package:iron_mobile/core/time/iron_clock.dart';

/// Deterministic UTC clock for tests.
final class FakeIronClock implements IronClock {
  FakeIronClock(DateTime initialUtc) : _now = initialUtc.toUtc();

  DateTime _now;

  void advance(Duration delta) {
    _now = _now.add(delta);
  }

  void setNow(DateTime nextUtc) {
    _now = nextUtc.toUtc();
  }

  @override
  DateTime nowUtc() => _now;

  @override
  int nowUtcMs() => _now.millisecondsSinceEpoch;
}

/// In-memory [TokenStorage] for unit/integration tests without platform channels.
final class InMemoryTokenStorage implements TokenStorage {
  AuthTokens? _tokens;
  int clearCalls = 0;

  @override
  Future<AuthTokens?> readTokens() async => _tokens;

  @override
  Future<void> writeTokens(AuthTokens tokens) async {
    _tokens = tokens;
  }

  @override
  Future<void> clearTokens() async {
    clearCalls++;
    _tokens = null;
  }
}

typedef FakeHttpHandler = FutureOr<ResponseBody> Function(
  RequestOptions options,
  int callIndex,
);

/// Programmable [HttpClientAdapter] for testing Dio interceptors, SyncEngine, and repositories.
final class FakeHttpAdapter implements HttpClientAdapter {
  FakeHttpAdapter(this._handler);

  final FakeHttpHandler _handler;
  final List<RequestOptions> recordedRequests = <RequestOptions>[];
  var _callCount = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    recordedRequests.add(options);
    final idx = ++_callCount;
    return _handler(options, idx);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody jsonResponseBody(
  Object? payload, {
  int statusCode = 200,
  Map<String, List<String>>? headers,
}) {
  final mergedHeaders = <String, List<String>>{
    Headers.contentTypeHeader: <String>[Headers.jsonContentType],
    ...?headers,
  };
  final body = payload == null ? '' : jsonEncode(payload);
  return ResponseBody.fromString(
    body,
    statusCode,
    headers: mergedHeaders,
  );
}

ResponseBody emptyResponseBody({
  required int statusCode,
  Map<String, List<String>>? headers,
}) {
  return ResponseBody.fromString(
    '',
    statusCode,
    headers: headers ?? const <String, List<String>>{},
  );
}

Map<String, Object?> sampleUserProfileMap({
  String id = '01937e50-0000-7000-8000-000000000001',
  String email = 'elena@iron.app',
  String handle = 'elena456',
  String displayName = 'Elena Morales',
  String planTier = 'free',
  int? maxCustomExercises = 6,
  int? maxCustomWorkouts = 4,
  int version = 1,
  int createdAtMs = 1764500000123,
  int updatedAtMs = 1764500000123,
}) {
  return <String, Object?>{
    'id': id,
    'email': email,
    'display_name': displayName,
    'handle': handle,
    'bio': 'Fuerza y nutrición',
    'specialty': 'hypertrophy',
    'avatar_preset': 'kettlebell_lime',
    'avatar_url': null,
    'birth_date': '1997-05-14',
    'age_years': 29,
    'biological_sex': 'female',
    'height_cm': 168.0,
    'start_weight_kg': 64.5,
    'goal_weight_kg': 60.0,
    'current_weight_kg': 64.5,
    'bmi': 22.9,
    'entitlements': <String, Object?>{
      'plan_tier': planTier,
      'max_custom_exercises': maxCustomExercises,
      'max_custom_workouts': maxCustomWorkouts,
      'valid_until_ms': null,
    },
    'version': version,
    'created_at_ms': createdAtMs,
    'updated_at_ms': updatedAtMs,
  };
}

Map<String, Object?> sampleAuthSessionMap({
  String accessToken = 'access-tok-1',
  String refreshToken = 'refresh-tok-123456789012345678901234',
  int expiresAtMs = 1764500900123,
  Map<String, Object?>? user,
}) {
  return <String, Object?>{
    'access_token': accessToken,
    'refresh_token': refreshToken,
    'expires_at_ms': expiresAtMs,
    'user': user ?? sampleUserProfileMap(),
  };
}
