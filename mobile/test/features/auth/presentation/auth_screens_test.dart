import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:iron_mobile/app.dart';
import 'package:iron_mobile/core/auth/auth_models.dart';
import 'package:iron_mobile/core/auth/auth_repository.dart';
import 'package:iron_mobile/core/database/app_database.dart';
import 'package:iron_mobile/core/providers/core_providers.dart';
import 'package:iron_mobile/features/auth/domain/biometric_auth_service.dart';
import 'package:iron_mobile/features/auth/presentation/screens/login_screen.dart';
import 'package:iron_mobile/features/auth/presentation/screens/register_screen.dart';

import '../../../support/test_fakes.dart';

final class _RecordingAuthRepository implements AuthRepository {
  int loginCalls = 0;
  int registerCalls = 0;
  int googleCalls = 0;
  int appleCalls = 0;
  int forgotCalls = 0;
  String? lastRegisteredEmail;
  bool? lastAcceptLegal;

  UserProfileDto _fakeProfile({String displayName = 'Elena Morales', String email = 'elena@iron.app'}) {
    return UserProfileDto.fromJson(
      sampleUserProfileMap(displayName: displayName, email: email),
    );
  }

  @override
  Future<UserProfileDto> login({
    required String email,
    required String password,
    bool rememberMe = true,
  }) async {
    loginCalls++;
    return _fakeProfile(email: email);
  }

  @override
  Future<UserProfileDto> register({
    required String displayName,
    required String email,
    required String password,
    required bool acceptLegal,
  }) async {
    registerCalls++;
    lastRegisteredEmail = email;
    lastAcceptLegal = acceptLegal;
    return _fakeProfile(displayName: displayName, email: email);
  }

  @override
  Future<UserProfileDto> signInWithApple({String? displayName}) async {
    appleCalls++;
    return _fakeProfile();
  }

  @override
  Future<UserProfileDto> signInWithGoogle({String? displayName}) async {
    googleCalls++;
    return _fakeProfile();
  }

  @override
  Future<String> forgotPassword({required String email}) async {
    forgotCalls++;
    return 'Hemos enviado instrucciones de recuperación a $email.';
  }

  @override
  Future<void> resetPassword({
    required String token,
    required String newPassword,
  }) async {}

  @override
  Future<void> logout() async {}
}

final class _SupportedBiometricAuthService implements BiometricAuthService {
  @override
  Future<bool> isSupported() async => true;

  @override
  Future<BiometricAuthResult> authenticate({required String reason}) async {
    return const BiometricAuthResult(status: BiometricAuthStatus.success);
  }
}

void main() {
  testWidgets(
    'LoginScreen validates, supports 2-state ForgotPasswordSheet, degrades Face ID safely, and fires OAuth',
    (WidgetTester tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final authRepo = _RecordingAuthRepository();

      await tester.pumpWidget(
        ProviderScope(
          overrides: <Override>[
            appDatabaseProvider.overrideWithValue(db),
            authRepositoryProvider.overrideWithValue(authRepo),
            biometricAuthServiceProvider.overrideWithValue(
              const UnsupportedBiometricAuthService(),
            ),
          ],
          child: const MaterialApp(
            home: LoginScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Bienvenido de nuevo'), findsOneWidget);

      // Submit empty form -> inline validation errors
      await tester.ensureVisible(find.text('Iniciar sesión'));
      await tester.tap(find.text('Iniciar sesión'));
      await tester.pumpAndSettle();
      expect(find.text('Introduce un correo electrónico válido.'), findsOneWidget);
      expect(find.text('Introduce tu contraseña.'), findsOneWidget);
      expect(authRepo.loginCalls, 0);

      // OAuth Apple & Google buttons
      await tester.ensureVisible(find.text('Apple'));
      await tester.tap(find.text('Apple'));
      await tester.pumpAndSettle();
      expect(authRepo.appleCalls, 1);

      await tester.tap(find.text('Google'));
      await tester.pumpAndSettle();
      expect(authRepo.googleCalls, 1);

      // Forgot Password bottom sheet (2 states)
      await tester.ensureVisible(find.text('¿Olvidaste tu contraseña?'));
      await tester.tap(find.text('¿Olvidaste tu contraseña?'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byType(TextField).last,
        'elena@iron.app',
      );
      await tester.tap(find.text('Enviar enlace de recuperación'));
      await tester.pumpAndSettle();
      expect(authRepo.forgotCalls, 1);
      expect(find.text('Enlace enviado'), findsOneWidget);

      await tester.tap(find.text('Volver a iniciar sesión'));
      await tester.pumpAndSettle();

      // Face ID safe degradation when device has no biometrics
      await tester.ensureVisible(find.text('Face ID'));
      await tester.tap(find.text('Face ID'));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.text('Biometría no disponible'), findsOneWidget);
      await tester.ensureVisible(find.text('Usar correo y contraseña'));
      await tester.pump();
      await tester.tap(find.text('Usar correo y contraseña'));
      await tester.pumpAndSettle();
    },
  );

  testWidgets(
    'Face ID succeeds cleanly when platform biometrics report success',
    (WidgetTester tester) async {
      final authRepo = _RecordingAuthRepository();

      await tester.pumpWidget(
        ProviderScope(
          overrides: <Override>[
            authRepositoryProvider.overrideWithValue(authRepo),
            biometricAuthServiceProvider.overrideWithValue(
              _SupportedBiometricAuthService(),
            ),
          ],
          child: const MaterialApp(home: LoginScreen()),
        ),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Face ID'));
      await tester.tap(find.text('Face ID'));
      await tester.pumpAndSettle();

      expect(find.text('Biometría verificada'), findsOneWidget);
    },
  );

  testWidgets(
    'RegisterScreen displays 4-level password strength, 3 requirement chips, live match badge, and LegalSheet',
    (WidgetTester tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final authRepo = _RecordingAuthRepository();

      await tester.pumpWidget(
        ProviderScope(
          overrides: <Override>[
            appDatabaseProvider.overrideWithValue(db),
            authRepositoryProvider.overrideWithValue(authRepo),
          ],
          child: const MaterialApp(home: RegisterScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Crea tu cuenta IRON'), findsOneWidget);
      expect(find.text('8+ caracteres'), findsOneWidget);
      expect(find.text('1 mayúscula'), findsOneWidget);
      expect(find.text('1 número'), findsOneWidget);

      final fields = find.byType(TextField);
      await tester.enterText(fields.at(0), 'Elena Morales');
      await tester.enterText(fields.at(1), 'elena@iron.app');

      // Level 1: Débil
      await tester.enterText(fields.at(2), 'clave');
      await tester.pump();
      expect(find.text('Débil'), findsOneWidget);

      // Level 2: Media
      await tester.enterText(fields.at(2), 'clave123');
      await tester.pump();
      expect(find.text('Media'), findsOneWidget);

      // Level 3: Buena
      await tester.enterText(fields.at(2), 'Clave123');
      await tester.pump();
      expect(find.text('Buena'), findsOneWidget);

      // Level 4: Fuerte
      await tester.enterText(fields.at(2), 'Clave1234!');
      await tester.pump();
      expect(find.text('Fuerte'), findsOneWidget);

      // Live confirm mismatch -> match
      await tester.enterText(fields.at(3), 'OtraClave');
      await tester.pump();
      expect(find.text('No coinciden'), findsOneWidget);

      await tester.enterText(fields.at(3), 'Clave1234!');
      await tester.pump();
      expect(find.text('Coinciden'), findsOneWidget);

      // Ensure terms error triggers if not checked:
      await tester.ensureVisible(find.text('Crear cuenta'));
      await tester.tap(find.text('Crear cuenta'));
      await tester.pumpAndSettle();
      expect(
        find.text('Debes aceptar los términos y la política de privacidad.'),
        findsOneWidget,
      );

      // Open LegalSheet via 'Términos', switch to 'Privacidad', and accept
      await tester.ensureVisible(find.text('Términos'));
      await tester.tap(find.text('Términos'));
      await tester.pumpAndSettle();
      expect(find.text('Términos y condiciones'), findsOneWidget);

      await tester.tap(find.text('Privacidad'));
      await tester.pumpAndSettle();
      expect(find.text('Política de privacidad'), findsWidgets);

      await tester.tap(find.text('Entendido y aceptar'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Crear cuenta'));
      await tester.tap(find.text('Crear cuenta'));
      await tester.pumpAndSettle();

      expect(authRepo.registerCalls, 1);
      expect(authRepo.lastRegisteredEmail, 'elena@iron.app');
      expect(authRepo.lastAcceptLegal, isTrue);
    },
  );

  testWidgets(
    'Unauthenticated IronApp redirects automatically to LoginScreen',
    (WidgetTester tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      await tester.pumpWidget(
        ProviderScope(
          overrides: <Override>[
            appDatabaseProvider.overrideWithValue(db),
          ],
          child: const IronApp(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Bienvenido de nuevo'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(Duration.zero);
      await tester.pump(Duration.zero);
    },
  );
}
