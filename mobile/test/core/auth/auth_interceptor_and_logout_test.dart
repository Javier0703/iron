import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart' show TargetPlatform;
import 'package:flutter_test/flutter_test.dart';
import 'package:iron_mobile/core/auth/auth_repository.dart';
import 'package:iron_mobile/core/auth/oauth_providers.dart';
import 'package:iron_mobile/core/auth/session_lifecycle_manager.dart';
import 'package:iron_mobile/core/auth/token_storage.dart';
import 'package:iron_mobile/core/database/app_database.dart';
import 'package:iron_mobile/core/network/dio_client.dart';
import 'package:iron_mobile/core/sync/sync_constants.dart';

import '../../support/test_fakes.dart';

final class _FakeGoogleOAuthProvider implements GoogleOAuthProvider {
  bool signOutCalled = false;

  @override
  Future<OAuthCredential> signIn() async {
    return const OAuthCredential(
      idToken: 'google-oauth-id-token-0123456789abcdef',
      displayName: 'Elena Google',
    );
  }

  @override
  Future<void> signOut() async {
    signOutCalled = true;
  }
}

final class _FakeAppleOAuthProvider implements AppleOAuthProvider {
  @override
  Future<OAuthCredential> signIn() async {
    return const OAuthCredential(
      idToken: 'apple-oauth-id-token-0123456789abcdef',
      displayName: 'Elena Apple',
    );
  }
}

void main() {
  test(
    '3 parallel 401 requests trigger exactly 1 /auth/refresh and all 3 retry with rotated token',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final tokenStorage = InMemoryTokenStorage();
      final lifecycle = SessionLifecycleManager(
        tokenStorage: tokenStorage,
        db: db,
      );
      addTearDown(lifecycle.dispose);

      await tokenStorage.writeTokens(
        const AuthTokens(
          accessToken: 'expired-access-token',
          refreshToken: 'valid-refresh-token-12345678901234567890',
          expiresAtMs: 1764500000000,
          userId: '01937e50-0000-7000-8000-000000000001',
        ),
      );

      var refreshCalls = 0;
      final adapter = FakeHttpAdapter((RequestOptions options, int _) async {
        if (options.path == '/auth/refresh') {
          refreshCalls++;
          // Simulate brief async network latency while 2 other 401s wait in queue.
          await Future<void>.delayed(const Duration(milliseconds: 25));
          return jsonResponseBody(
            sampleAuthSessionMap(
              accessToken: 'fresh-access-token-2',
              refreshToken: 'rotated-refresh-token-123456789012345678',
            ),
          );
        }

        final authHeader = options.headers['Authorization'] as String?;
        if (authHeader == 'Bearer fresh-access-token-2') {
          return jsonResponseBody(<String, Object?>{'ok': true, 'path': options.path});
        }
        return jsonResponseBody(
          <String, Object?>{
            'code': 'UNAUTHORIZED',
            'message': 'Access token expired',
            'request_id': 'req-401',
          },
          statusCode: 401,
        );
      });

      final dio = createIronDioClient(
        baseUrl: 'http://localhost:8080/api/v1',
        tokenStorage: tokenStorage,
        sessionLifecycle: lifecycle,
        httpClientAdapter: adapter,
      );
      addTearDown(dio.close);

      final responses = await Future.wait<Response<Map<String, Object?>>>(
        <Future<Response<Map<String, Object?>>>>[
          dio.get<Map<String, Object?>>('/users/me'),
          dio.get<Map<String, Object?>>('/users/me/preferences'),
          dio.get<Map<String, Object?>>('/users/me/goals'),
        ],
      );

      expect(refreshCalls, 1);
      for (final res in responses) {
        expect(res.statusCode, 200);
        expect(res.data?['ok'], isTrue);
      }

      final updatedTokens = await tokenStorage.readTokens();
      expect(updatedTokens?.accessToken, 'fresh-access-token-2');
      expect(
        updatedTokens?.refreshToken,
        'rotated-refresh-token-123456789012345678',
      );
    },
  );

  test(
    'Failed refresh (401 TOKEN_REUSE_DETECTED) cancels timers/streams and purges private Drift data while retaining public exercises',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final tokenStorage = InMemoryTokenStorage();
      final lifecycle = SessionLifecycleManager(
        tokenStorage: tokenStorage,
        db: db,
      );
      addTearDown(lifecycle.dispose);

      const userId = '01937e50-0000-7000-8000-000000000001';
      final nowMs = DateTime.utc(2026, 11, 30, 21, 0, 0, 123).millisecondsSinceEpoch;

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
      await db.into(db.localExercises).insert(
            LocalExercisesCompanion.insert(
              id: '01937e50-0000-7000-8000-000000000111',
              name: 'Dominadas',
              source: 'wger',
              equipment: 'bodyweight',
              primaryMuscle: 'back',
              createdAtMs: nowMs,
              updatedAtMs: nowMs,
            ),
          );
      await db.into(db.localExercises).insert(
            LocalExercisesCompanion.insert(
              id: '01937e50-0000-7000-8000-000000000112',
              ownerUserId: const Value<String?>(userId),
              name: 'Mi ejercicio privado',
              source: 'user',
              equipment: 'dumbbells',
              primaryMuscle: 'chest',
              createdAtMs: nowMs,
              updatedAtMs: nowMs,
            ),
          );

      await tokenStorage.writeTokens(
        const AuthTokens(
          accessToken: 'expired-access',
          refreshToken: 'reused-refresh-token-1234567890123456789',
          expiresAtMs: 1764500000000,
          userId: userId,
        ),
      );

      final timer = Timer.periodic(const Duration(seconds: 30), (_) {});
      final subController = StreamController<int>();
      addTearDown(subController.close);
      var subCancelled = false;
      subController.onCancel = () {
        subCancelled = true;
      };
      final sub = subController.stream.listen((_) {});
      lifecycle.registerTimer(timer);
      lifecycle.registerSubscription(sub);

      final adapter = FakeHttpAdapter((RequestOptions options, int _) async {
        if (options.path == '/auth/refresh') {
          return jsonResponseBody(
            <String, Object?>{
              'code': 'TOKEN_REUSE_DETECTED',
              'message': 'Refresh token reuse detected.',
              'request_id': 'req-reuse',
            },
            statusCode: 401,
          );
        }
        return jsonResponseBody(
          <String, Object?>{
            'code': 'UNAUTHORIZED',
            'message': 'Expired',
            'request_id': 'req-401',
          },
          statusCode: 401,
        );
      });

      final dio = createIronDioClient(
        baseUrl: 'http://localhost:8080/api/v1',
        tokenStorage: tokenStorage,
        sessionLifecycle: lifecycle,
        httpClientAdapter: adapter,
      );
      addTearDown(dio.close);

      await expectLater(
        dio.get<Map<String, Object?>>('/users/me'),
        throwsA(isA<DioException>()),
      );

      expect(timer.isActive, isFalse);
      expect(subCancelled, isTrue);
      expect(await tokenStorage.readTokens(), isNull);
      expect(lifecycle.currentState.status, AuthSessionStatus.unauthenticated);
      expect(await db.select(db.localUsers).get(), isEmpty);

      final remainingExercises = await db.select(db.localExercises).get();
      expect(remainingExercises.length, 1);
      expect(remainingExercises.first.ownerUserId, isNull);
      expect(remainingExercises.first.name, 'Dominadas');
    },
  );

  test(
    'AuthRepository supports register, login, Google/Apple OAuth, forgot/reset password, and full logout purge',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final tokenStorage = InMemoryTokenStorage();
      final lifecycle = SessionLifecycleManager(
        tokenStorage: tokenStorage,
        db: db,
      );
      addTearDown(lifecycle.dispose);

      final google = _FakeGoogleOAuthProvider();
      final apple = _FakeAppleOAuthProvider();

      final adapter = FakeHttpAdapter((RequestOptions options, int _) async {
        switch (options.path) {
          case '/auth/register':
            return jsonResponseBody(
              sampleAuthSessionMap(accessToken: 'reg-access'),
              statusCode: 201,
            );
          case '/auth/login':
            return jsonResponseBody(
              sampleAuthSessionMap(accessToken: 'login-access'),
            );
          case '/auth/oauth/google':
            final body = options.data as Map<String, Object?>;
            expect(body['id_token'], startsWith('google-oauth-id-token'));
            return jsonResponseBody(
              sampleAuthSessionMap(accessToken: 'google-access'),
            );
          case '/auth/oauth/apple':
            final body = options.data as Map<String, Object?>;
            expect(body['id_token'], startsWith('apple-oauth-id-token'));
            return jsonResponseBody(
              sampleAuthSessionMap(accessToken: 'apple-access'),
            );
          case '/auth/forgot-password':
            return jsonResponseBody(
              <String, Object?>{'message': 'Dispatched'},
              statusCode: 202,
            );
          case '/auth/reset-password':
            return emptyResponseBody(statusCode: 204);
          case '/auth/logout':
            expect(
              options.headers['Authorization'],
              startsWith('Bearer '),
            );
            return emptyResponseBody(statusCode: 204);
          default:
            return jsonResponseBody(
              <String, Object?>{'code': 'NOT_FOUND', 'message': 'nope', 'request_id': 'r1'},
              statusCode: 404,
            );
        }
      });

      final dio = createIronDioClient(
        baseUrl: 'http://localhost:8080/api/v1',
        tokenStorage: tokenStorage,
        sessionLifecycle: lifecycle,
        httpClientAdapter: adapter,
      );
      addTearDown(dio.close);

      final repo = IronAuthRepository(
        dio: dio,
        db: db,
        tokenStorage: tokenStorage,
        sessionLifecycle: lifecycle,
        googleOAuthProvider: google,
        appleOAuthProvider: apple,
      );

      final regUser = await repo.register(
        displayName: 'Elena Morales',
        email: 'elena@iron.app',
        password: 'SuperPassword123!',
        acceptLegal: true,
      );
      expect(regUser.handle, 'elena456');
      expect((await tokenStorage.readTokens())?.accessToken, 'reg-access');

      await repo.login(email: 'elena@iron.app', password: 'SuperPassword123!');
      expect((await tokenStorage.readTokens())?.accessToken, 'login-access');

      await repo.signInWithGoogle();
      expect((await tokenStorage.readTokens())?.accessToken, 'google-access');

      await repo.signInWithApple();
      expect((await tokenStorage.readTokens())?.accessToken, 'apple-access');

      final forgotMsg = await repo.forgotPassword(email: 'elena@iron.app');
      expect(forgotMsg, 'Dispatched');

      await repo.resetPassword(
        token: 'reset-token-0123456789abcdef',
        newPassword: 'NewPassword123!',
      );

      // Seed public wger exercise + catalog ETag + private weight entry + active timer/stream
      final nowMs = DateTime.utc(2026, 11, 30, 21, 0, 0, 123).millisecondsSinceEpoch;
      await db.into(db.localExercises).insert(
            LocalExercisesCompanion.insert(
              id: '01937e50-0000-7000-8000-000000000222',
              name: 'Peso muerto',
              source: 'wger',
              equipment: 'barbell',
              primaryMuscle: 'hamstrings',
              createdAtMs: nowMs,
              updatedAtMs: nowMs,
            ),
          );
      await db.into(db.syncMetadata).insert(
            SyncMetadataCompanion.insert(
              streamKey: SyncStreamKeys.exercisesCatalog,
              exercisesCatalogEtag: const Value<String?>('"keep-this-etag"'),
            ),
          );
      await db.into(db.localWeightEntries).insert(
            LocalWeightEntriesCompanion.insert(
              id: '01937e50-0000-7000-8000-000000000333',
              userId: regUser.id,
              weightKg: 64.2,
              loggedDateIso: '2026-11-30',
              recordedAtMs: nowMs,
              createdAtMs: nowMs,
              updatedAtMs: nowMs,
            ),
          );

      final activeTimer = Timer.periodic(const Duration(seconds: 10), (_) {});
      var cleanupInvoked = false;
      lifecycle.registerTimer(activeTimer);
      lifecycle.registerCleanupCallback(() {
        cleanupInvoked = true;
      });

      await repo.logout();

      expect(google.signOutCalled, isTrue);
      expect(cleanupInvoked, isTrue);
      expect(activeTimer.isActive, isFalse);
      expect(await tokenStorage.readTokens(), isNull);
      expect(lifecycle.currentState.status, AuthSessionStatus.unauthenticated);
      expect(await db.select(db.localUsers).get(), isEmpty);
      expect(await db.select(db.localWeightEntries).get(), isEmpty);

      // Public LocalExercises + catalog ETag metadata are preserved across logout
      final publicEx = await db.select(db.localExercises).get();
      expect(publicEx.length, 1);
      expect(publicEx.first.name, 'Peso muerto');
      final catalogMeta = await (db.select(db.syncMetadata)
            ..where(
              ($SyncMetadataTable t) =>
                  t.streamKey.equals(SyncStreamKeys.exercisesCatalog),
            ))
          .getSingle();
      expect(catalogMeta.exercisesCatalogEtag, '"keep-this-etag"');

      // Verify JSON error mapping on failed login
      final errorAdapter = FakeHttpAdapter((RequestOptions options, int _) async {
        return ResponseBody.fromString(
          jsonEncode(<String, Object?>{
            'code': 'INVALID_CREDENTIALS',
            'message': 'Invalid email or password.',
            'request_id': 'req-bad-login',
          }),
          401,
          headers: <String, List<String>>{
            Headers.contentTypeHeader: <String>[Headers.jsonContentType],
          },
        );
      });
      final errorDio = createIronDioClient(
        baseUrl: 'http://localhost:8080/api/v1',
        httpClientAdapter: errorAdapter,
      );
      addTearDown(errorDio.close);
      final errorRepo = IronAuthRepository(
        dio: errorDio,
        db: db,
        tokenStorage: tokenStorage,
        sessionLifecycle: lifecycle,
      );
      await expectLater(
        errorRepo.login(email: 'a@b.com', password: 'wrong'),
        throwsA(
          isA<ApiFailure>()
              .having((ApiFailure f) => f.code, 'code', 'INVALID_CREDENTIALS')
              .having((ApiFailure f) => f.isUnauthorized, 'isUnauthorized', isTrue),
        ),
      );
    },
  );

  test(
    'AuthInterceptor does not close shared HttpClientAdapter during 401 refresh + retry (C-01)',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final tokenStorage = InMemoryTokenStorage();
      final lifecycle = SessionLifecycleManager(
        tokenStorage: tokenStorage,
        db: db,
      );
      addTearDown(lifecycle.dispose);

      await tokenStorage.writeTokens(
        const AuthTokens(
          accessToken: 'expired-access-1',
          refreshToken: 'valid-refresh-1234567890123456789012345',
          expiresAtMs: 1764500000000,
          userId: '01937e50-0000-7000-8000-000000000001',
        ),
      );

      final inner = FakeHttpAdapter((RequestOptions options, int _) async {
        if (options.path == '/auth/refresh') {
          return jsonResponseBody(
            sampleAuthSessionMap(
              accessToken: 'fresh-access-2',
              refreshToken: 'rotated-refresh-2345678901234567890123',
            ),
          );
        }
        if (options.headers['Authorization'] == 'Bearer fresh-access-2') {
          return jsonResponseBody(<String, Object?>{'ok': true});
        }
        return jsonResponseBody(
          <String, Object?>{
            'code': 'UNAUTHORIZED',
            'message': 'Expired',
          },
          statusCode: 401,
        );
      });
      final spyAdapter = _ClosingSpyAdapter(inner);

      final dio = createIronDioClient(
        baseUrl: 'http://localhost:8080/api/v1',
        tokenStorage: tokenStorage,
        sessionLifecycle: lifecycle,
        httpClientAdapter: spyAdapter,
      );
      addTearDown(dio.close);

      final first = await dio.get<Map<String, Object?>>('/users/me');
      expect(first.data?['ok'], isTrue);
      expect(spyAdapter.closeCalls, 0);

      final second = await dio.get<Map<String, Object?>>('/users/me');
      expect(second.data?['ok'], isTrue);
      expect(spyAdapter.closeCalls, 0);
    },
  );

  test(
    '401 on POST /auth/logout skips /auth/refresh rotation (A-01)',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final tokenStorage = InMemoryTokenStorage();
      final lifecycle = SessionLifecycleManager(
        tokenStorage: tokenStorage,
        db: db,
      );
      addTearDown(lifecycle.dispose);

      await tokenStorage.writeTokens(
        const AuthTokens(
          accessToken: 'access-1',
          refreshToken: 'refresh-1234567890123456789012345678',
          expiresAtMs: 1764500000000,
          userId: '01937e50-0000-7000-8000-000000000001',
        ),
      );

      var refreshCalls = 0;
      var logoutCalls = 0;
      final adapter = FakeHttpAdapter((RequestOptions options, int _) async {
        if (options.path == '/auth/refresh') {
          refreshCalls++;
          return jsonResponseBody(sampleAuthSessionMap());
        }
        if (options.path == '/auth/logout') {
          logoutCalls++;
          return jsonResponseBody(
            <String, Object?>{'code': 'UNAUTHORIZED', 'message': 'Expired'},
            statusCode: 401,
          );
        }
        return emptyResponseBody(statusCode: 404);
      });

      final dio = createIronDioClient(
        baseUrl: 'http://localhost:8080/api/v1',
        tokenStorage: tokenStorage,
        sessionLifecycle: lifecycle,
        httpClientAdapter: adapter,
      );
      addTearDown(dio.close);

      final repo = IronAuthRepository(
        dio: dio,
        db: db,
        tokenStorage: tokenStorage,
        sessionLifecycle: lifecycle,
      );
      await repo.logout();

      expect(logoutCalls, 1);
      expect(refreshCalls, 0);
      expect(await tokenStorage.readTokens(), isNull);
    },
  );

  test(
    'resolveDefaultIronBaseUrl returns platform-appropriate loopback defaults and honors envOverride (M-01)',
    () {
      expect(
        resolveDefaultIronBaseUrl(
          envOverride: '',
          platformOverride: TargetPlatform.android,
          isWebOverride: false,
        ),
        'http://10.0.2.2:8080/api/v1',
      );
      expect(
        resolveDefaultIronBaseUrl(
          envOverride: '',
          platformOverride: TargetPlatform.iOS,
          isWebOverride: false,
        ),
        'http://127.0.0.1:8080/api/v1',
      );
      expect(
        resolveDefaultIronBaseUrl(
          envOverride: '',
          platformOverride: TargetPlatform.windows,
          isWebOverride: false,
        ),
        'http://127.0.0.1:8080/api/v1',
      );
      expect(
        resolveDefaultIronBaseUrl(
          envOverride: '',
          platformOverride: TargetPlatform.android,
          isWebOverride: true,
        ),
        'http://127.0.0.1:8080/api/v1',
      );
      expect(
        resolveDefaultIronBaseUrl(
          envOverride: 'https://api.iron.fit/api/v1',
          platformOverride: TargetPlatform.android,
          isWebOverride: false,
        ),
        'https://api.iron.fit/api/v1',
      );
    },
  );
}

final class _ClosingSpyAdapter implements HttpClientAdapter {
  _ClosingSpyAdapter(this._inner);

  final HttpClientAdapter _inner;
  int closeCalls = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    return _inner.fetch(options, requestStream, cancelFuture);
  }

  @override
  void close({bool force = false}) {
    closeCalls++;
    _inner.close(force: force);
  }
}
