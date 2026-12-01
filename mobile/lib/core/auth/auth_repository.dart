import 'package:dio/dio.dart';

import 'package:iron_mobile/core/auth/auth_models.dart';
import 'package:iron_mobile/core/auth/oauth_providers.dart';
import 'package:iron_mobile/core/auth/session_lifecycle_manager.dart';
import 'package:iron_mobile/core/auth/token_storage.dart';
import 'package:iron_mobile/core/database/app_database.dart';
import 'package:iron_mobile/core/network/dio_client.dart';

/// Authentication repository contract matching `/api/v1/auth/*` in `/contracts/openapi.yaml`.
abstract interface class AuthRepository {
  Future<UserProfileDto> register({
    required String displayName,
    required String email,
    required String password,
    required bool acceptLegal,
  });

  Future<UserProfileDto> login({
    required String email,
    required String password,
    bool rememberMe = true,
  });

  Future<UserProfileDto> signInWithGoogle({String? displayName});

  Future<UserProfileDto> signInWithApple({String? displayName});

  Future<String> forgotPassword({required String email});

  Future<void> resetPassword({
    required String token,
    required String newPassword,
  });

  Future<void> logout();
}

/// Production [AuthRepository] backed by Dio, [TokenStorage], Drift [AppDatabase],
/// decoupled OAuth providers, and [SessionLifecycleManager].
final class IronAuthRepository implements AuthRepository {
  IronAuthRepository({
    required Dio dio,
    required AppDatabase db,
    required TokenStorage tokenStorage,
    required SessionLifecycleManager sessionLifecycle,
    GoogleOAuthProvider? googleOAuthProvider,
    AppleOAuthProvider? appleOAuthProvider,
  })  : _dio = dio,
        _db = db,
        _tokenStorage = tokenStorage,
        _sessionLifecycle = sessionLifecycle,
        _googleOAuthProvider =
            googleOAuthProvider ?? const UnavailableGoogleOAuthProvider(),
        _appleOAuthProvider =
            appleOAuthProvider ?? const UnavailableAppleOAuthProvider();

  final Dio _dio;
  final AppDatabase _db;
  final TokenStorage _tokenStorage;
  final SessionLifecycleManager _sessionLifecycle;
  final GoogleOAuthProvider _googleOAuthProvider;
  final AppleOAuthProvider _appleOAuthProvider;

  @override
  Future<UserProfileDto> register({
    required String displayName,
    required String email,
    required String password,
    required bool acceptLegal,
  }) async {
    return _authenticate(() async {
      final response = await _dio.post<Map<String, Object?>>(
        '/auth/register',
        data: <String, Object?>{
          'display_name': displayName.trim(),
          'email': email.trim(),
          'password': password,
          'accept_legal': acceptLegal,
        },
      );
      return _parseSessionResponse(response);
    });
  }

  @override
  Future<UserProfileDto> login({
    required String email,
    required String password,
    bool rememberMe = true,
  }) async {
    return _authenticate(() async {
      final response = await _dio.post<Map<String, Object?>>(
        '/auth/login',
        data: <String, Object?>{
          'email': email.trim(),
          'password': password,
          'remember_me': rememberMe,
        },
      );
      return _parseSessionResponse(response);
    });
  }

  @override
  Future<UserProfileDto> signInWithGoogle({String? displayName}) async {
    final credential = await _googleOAuthProvider.signIn();
    return _authenticate(() async {
      final response = await _dio.post<Map<String, Object?>>(
        '/auth/oauth/google',
        data: <String, Object?>{
          'id_token': credential.idToken,
          if ((displayName ?? credential.displayName) != null)
            'display_name': displayName ?? credential.displayName,
        },
      );
      return _parseSessionResponse(response);
    });
  }

  @override
  Future<UserProfileDto> signInWithApple({String? displayName}) async {
    final credential = await _appleOAuthProvider.signIn();
    return _authenticate(() async {
      final response = await _dio.post<Map<String, Object?>>(
        '/auth/oauth/apple',
        data: <String, Object?>{
          'id_token': credential.idToken,
          if ((displayName ?? credential.displayName) != null)
            'display_name': displayName ?? credential.displayName,
        },
      );
      return _parseSessionResponse(response);
    });
  }

  @override
  Future<String> forgotPassword({required String email}) async {
    try {
      final response = await _dio.post<Map<String, Object?>>(
        '/auth/forgot-password',
        data: <String, Object?>{'email': email.trim()},
      );
      final data = response.data;
      final message = data?['message'];
      if (message is String && message.isNotEmpty) {
        return message;
      }
      return 'Si existe una cuenta asociada, recibirás las instrucciones de recuperación.';
    } on DioException catch (err) {
      throw ApiFailure.fromDioException(err);
    }
  }

  @override
  Future<void> resetPassword({
    required String token,
    required String newPassword,
  }) async {
    try {
      await _dio.post<void>(
        '/auth/reset-password',
        data: <String, Object?>{
          'token': token.trim(),
          'new_password': newPassword,
        },
      );
    } on DioException catch (err) {
      throw ApiFailure.fromDioException(err);
    }
  }

  @override
  Future<void> logout() async {
    final stored = await _tokenStorage.readTokens();
    if (stored != null && stored.accessToken.isNotEmpty) {
      try {
        await _dio.post<void>(
          '/auth/logout',
          data: <String, Object?>{'refresh_token': stored.refreshToken},
          options: Options(
            headers: <String, Object?>{
              'Authorization': 'Bearer ${stored.accessToken}',
            },
          ),
        );
      } on DioException {
        // Offline or already-revoked remote logout must still complete local purge.
      }
    }

    try {
      await _googleOAuthProvider.signOut();
    } on ApiFailure {
      // Ignore unavailable OAuth provider during logout.
    }

    await _sessionLifecycle.revokeSessionAndPurge();
  }

  Future<UserProfileDto> _authenticate(
    Future<AuthSessionDto> Function() remoteCall,
  ) async {
    try {
      final session = await remoteCall();
      await _persistAuthenticatedSession(session);
      return session.user;
    } on DioException catch (err) {
      throw ApiFailure.fromDioException(err);
    } on FormatException catch (err) {
      throw ApiFailure(
        code: 'INVALID_RESPONSE',
        message: err.message,
      );
    }
  }

  AuthSessionDto _parseSessionResponse(Response<Map<String, Object?>> response) {
    final data = response.data;
    if (data == null) {
      throw const FormatException('Empty authentication response.');
    }
    return AuthSessionDto.fromJson(data);
  }

  Future<void> _persistAuthenticatedSession(AuthSessionDto session) async {
    final existingUsers = await _db.select(_db.localUsers).get();
    final switchedAccount = existingUsers.any(
      (LocalUser row) => row.id != session.user.id,
    );
    if (switchedAccount) {
      await _db.purgeUserSessionData();
    }

    await _tokenStorage.writeTokens(
      AuthTokens(
        accessToken: session.accessToken,
        refreshToken: session.refreshToken,
        expiresAtMs: session.expiresAtMs,
        userId: session.user.id,
      ),
    );

    await _db
        .into(_db.localUsers)
        .insertOnConflictUpdate(session.user.toLocalUserCompanion());

    _sessionLifecycle.markAuthenticated(session.user.id);
  }
}
