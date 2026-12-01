import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:iron_mobile/core/design_system/design_system.dart';
import 'package:iron_mobile/core/errors/error_message.dart';
import 'package:iron_mobile/core/providers/core_providers.dart';
import 'package:iron_mobile/core/router/iron_routes.dart';
import 'package:iron_mobile/features/auth/domain/password_strength.dart';
import 'package:iron_mobile/features/auth/presentation/widgets/face_id_sheet.dart';
import 'package:iron_mobile/features/auth/presentation/widgets/forgot_password_sheet.dart';

/// Email/Password, OAuth, and Face ID Login screen matching `design/login_register.html`.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _rememberMe = true;
  bool _isSubmitting = false;
  bool _isOAuthLoading = false;
  String? _emailError;
  String? _passwordError;
  String? _submitError;

  @override
  void initState() {
    super.initState();
    _emailController.addListener(_onEmailChanged);
  }

  @override
  void dispose() {
    _emailController
      ..removeListener(_onEmailChanged)
      ..dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onEmailChanged() {
    setState(() {
      if (_emailError != null &&
          AuthValidators.isValidEmail(_emailController.text)) {
        _emailError = null;
      }
      _submitError = null;
    });
  }

  bool _validate() {
    final email = _emailController.text.trim();
    final pass = _passwordController.text;
    String? emailErr;
    String? passErr;

    if (!AuthValidators.isValidEmail(email)) {
      emailErr = 'Introduce un correo electrónico válido.';
    }
    if (pass.isEmpty) {
      passErr = 'Introduce tu contraseña.';
    }

    setState(() {
      _emailError = emailErr;
      _passwordError = passErr;
    });
    return emailErr == null && passErr == null;
  }

  Future<void> _submit() async {
    if (!_validate()) {
      return;
    }
    setState(() {
      _isSubmitting = true;
      _submitError = null;
    });

    try {
      await ref.read(authRepositoryProvider).login(
            email: _emailController.text.trim(),
            password: _passwordController.text,
            rememberMe: _rememberMe,
          );
      if (mounted) {
        context.go(IronRoutes.hub);
      }
    } on Object catch (err) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isSubmitting = false;
        _submitError = describeUiError(err);
      });
    }
  }

  Future<void> _signInOAuth({required bool apple}) async {
    setState(() {
      _isOAuthLoading = true;
      _submitError = null;
    });
    try {
      final repo = ref.read(authRepositoryProvider);
      if (apple) {
        await repo.signInWithApple();
      } else {
        await repo.signInWithGoogle();
      }
      if (mounted) {
        context.go(IronRoutes.hub);
      }
    } on Object catch (err) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isOAuthLoading = false;
        _submitError = describeUiError(err);
      });
    }
  }

  void _openForgotSheet() {
    showIronBottomSheet<void>(
      context: context,
      builder: (_) => ForgotPasswordSheet(initialEmail: _emailController.text),
    );
  }

  void _openFaceIdSheet() {
    showIronBottomSheet<void>(
      context: context,
      builder: (_) => FaceIdSheet(
        onAuthenticated: () {
          if (mounted) {
            showIronToast(context, 'Biometría verificada');
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final emailValid = AuthValidators.isValidEmail(_emailController.text);
    final hasEmail = _emailController.text.isNotEmpty;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                IronSpacing.screenHorizontal,
                16,
                IronSpacing.screenHorizontal,
                28,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const IronBrandPill(),
                  const SizedBox(height: 18),
                  const Text(
                    'Bienvenido de nuevo',
                    style: IronTypography.authTitle,
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Tu nutrición y entrenamiento, sincronizados.',
                    style: IronTypography.bodySecondary,
                  ),
                  const SizedBox(height: 20),
                  IronSurfaceCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        IronTextField(
                          label: 'Correo electrónico',
                          controller: _emailController,
                          placeholder: 'tu@email.com',
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          prefixIcon: Icons.mail_outline_rounded,
                          showClearButton: hasEmail,
                          onClear: () {
                            _emailController.clear();
                            setState(() => _emailError = null);
                          },
                          labelTrailing: emailValid
                              ? Text(
                                  'Válido',
                                  style: IronTypography.labelCompact.copyWith(
                                    fontSize: 11.5,
                                    color: IronColors.successGreen,
                                  ),
                                )
                              : null,
                          errorText: _emailError,
                        ),
                        const SizedBox(height: 14),
                        IronTextField(
                          label: 'Contraseña',
                          controller: _passwordController,
                          placeholder: '••••••••',
                          obscureText: _obscurePassword,
                          textInputAction: TextInputAction.done,
                          prefixIcon: Icons.lock_outline_rounded,
                          onChanged: (_) {
                            if (_passwordError != null || _submitError != null) {
                              setState(() {
                                _passwordError = null;
                                _submitError = null;
                              });
                            }
                          },
                          onSubmitted: (_) => _submit(),
                          labelTrailing: GestureDetector(
                            onTap: _openForgotSheet,
                            child: Text(
                              '¿Olvidaste tu contraseña?',
                              style: IronTypography.labelCompact.copyWith(
                                fontSize: 11.5,
                                color: IronColors.accentOlive,
                              ),
                            ),
                          ),
                          suffixWidget: IconButton(
                            tooltip: _obscurePassword
                                ? 'Mostrar contraseña'
                                : 'Ocultar contraseña',
                            onPressed: () => setState(
                              () => _obscurePassword = !_obscurePassword,
                            ),
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                              size: 18,
                              color: IronColors.textSecondary,
                            ),
                          ),
                          errorText: _passwordError,
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 8,
                          runSpacing: 6,
                          children: <Widget>[
                            InkWell(
                              borderRadius: IronRadii.pillBorder,
                              onTap: () =>
                                  setState(() => _rememberMe = !_rememberMe),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: Checkbox(
                                      value: _rememberMe,
                                      activeColor: IronColors.hero,
                                      checkColor: IronColors.accentLime,
                                      shape: const RoundedRectangleBorder(
                                        borderRadius: BorderRadius.all(
                                          Radius.circular(IronRadii.checkbox),
                                        ),
                                      ),
                                      onChanged: (bool? v) => setState(
                                        () => _rememberMe = v ?? true,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Text(
                                      'Mantener sesión iniciada',
                                      style: IronTypography.bodySecondary.copyWith(
                                        fontSize: 12.5,
                                        color: IronColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            TextButton.icon(
                              onPressed: _openFaceIdSheet,
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                backgroundColor: IronColors.tintOlive,
                                foregroundColor: IronColors.accentOlive,
                                shape: const RoundedRectangleBorder(
                                  borderRadius: IronRadii.pillBorder,
                                ),
                              ),
                              icon: const Icon(
                                Icons.face_unlock_outlined,
                                size: 15,
                              ),
                              label: Text(
                                'Face ID',
                                style: IronTypography.labelCompact.copyWith(
                                  fontSize: 11.5,
                                  color: IronColors.accentOlive,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (_submitError != null) ...<Widget>[
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: IronColors.dangerBg,
                              borderRadius: IronRadii.inputBorder,
                              border: Border.all(color: IronColors.dangerBorder),
                            ),
                            child: Text(
                              _submitError!,
                              style: IronTypography.labelCompact.copyWith(
                                color: IronColors.danger,
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 16),
                        IronPrimaryCtaButton(
                          label: 'Iniciar sesión',
                          isLoading: _isSubmitting,
                          onPressed: _isOAuthLoading ? null : _submit,
                        ),
                        const SizedBox(height: 18),
                        const Row(
                          children: <Widget>[
                            Expanded(
                              child: Divider(color: IronColors.dividerSubtle),
                            ),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 12),
                              child: Text(
                                'o continúa con',
                                style: IronTypography.bodySecondary,
                              ),
                            ),
                            Expanded(
                              child: Divider(color: IronColors.dividerSubtle),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: IronSecondaryDarkButton(
                                label: 'Apple',
                                leading: const AppleBrandIcon(),
                                onPressed: (_isSubmitting || _isOAuthLoading)
                                    ? null
                                    : () => _signInOAuth(apple: true),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: IronOutlineButton(
                                label: 'Google',
                                leading: const GoogleBrandIcon(),
                                onPressed: (_isSubmitting || _isOAuthLoading)
                                    ? null
                                    : () => _signInOAuth(apple: false),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Center(
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 4,
                      runSpacing: 4,
                      children: <Widget>[
                        const Text(
                          '¿Todavía no tienes cuenta?',
                          style: IronTypography.bodySecondary,
                        ),
                        GestureDetector(
                          onTap: () => context.go(IronRoutes.register),
                          child: Text(
                            'Crear cuenta',
                            style: IronTypography.labelCompact.copyWith(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: IronColors.accentOlive,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
