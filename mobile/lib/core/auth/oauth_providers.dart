import 'package:iron_mobile/core/network/dio_client.dart';

/// Credential returned by a native Google or Apple Sign-In adapter.
final class OAuthCredential {
  const OAuthCredential({
    required this.idToken,
    this.displayName,
  });

  final String idToken;
  final String? displayName;
}

/// Decoupled Google Sign-In provider interface for testing, CI, and platform injection.
abstract interface class GoogleOAuthProvider {
  Future<OAuthCredential> signIn();
  Future<void> signOut();
}

/// Decoupled Apple Sign-In provider interface for testing, CI, and platform injection.
abstract interface class AppleOAuthProvider {
  Future<OAuthCredential> signIn();
}

/// Default adapter when native Google Sign-In SDK is not yet wired in the platform shell.
final class UnavailableGoogleOAuthProvider implements GoogleOAuthProvider {
  const UnavailableGoogleOAuthProvider();

  @override
  Future<OAuthCredential> signIn() {
    return Future<OAuthCredential>.error(
      const ApiFailure(
        code: 'OAUTH_PROVIDER_UNAVAILABLE',
        message: 'Google Sign-In is not configured on this build.',
      ),
    );
  }

  @override
  Future<void> signOut() async {}
}

/// Default adapter when native Apple Sign-In SDK is not yet wired in the platform shell.
final class UnavailableAppleOAuthProvider implements AppleOAuthProvider {
  const UnavailableAppleOAuthProvider();

  @override
  Future<OAuthCredential> signIn() {
    return Future<OAuthCredential>.error(
      const ApiFailure(
        code: 'OAUTH_PROVIDER_UNAVAILABLE',
        message: 'Apple Sign-In is not configured on this build.',
      ),
    );
  }
}
