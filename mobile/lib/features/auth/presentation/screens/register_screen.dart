import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:iron_mobile/core/design_system/design_system.dart';
import 'package:iron_mobile/core/errors/error_message.dart';
import 'package:iron_mobile/core/providers/core_providers.dart';
import 'package:iron_mobile/core/router/iron_routes.dart';
import 'package:iron_mobile/features/auth/domain/password_strength.dart';
import 'package:iron_mobile/features/auth/presentation/widgets/legal_sheet.dart';

/// Registration screen with 4-level password strength meter, 3 requirement chips,
/// live password match badge, Legal bottom sheet, and OAuth buttons.
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _acceptLegal = false;
  bool _isSubmitting = false;
  bool _isOAuthLoading = false;

  String? _nameError;
  String? _emailError;
  String? _passwordError;
  String? _confirmError;
  String? _legalError;
  String? _submitError;

  @override
  void initState() {
    super.initState();
    _nameController.addListener(() => setState(() => _nameError = null));
    _emailController.addListener(() => setState(() => _emailError = null));
    _passwordController.addListener(() => setState(() => _passwordError = null));
    _confirmController.addListener(() => setState(() => _confirmError = null));
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _openLegal(LegalTab tab) {
    showIronBottomSheet<void>(
      context: context,
      builder: (_) => LegalSheet(
        initialTab: tab,
        onAccept: () {
          setState(() {
            _acceptLegal = true;
            _legalError = null;
          });
        },
      ),
    );
  }

  bool _validate() {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final pass = _passwordController.text;
    final confirm = _confirmController.text;
    final strength = AuthValidators.assessPassword(pass);

    String? nameErr;
    String? emailErr;
    String? passErr;
    String? confirmErr;
    String? legalErr;

    if (name.length < 2) {
      nameErr = 'Introduce tu nombre (mínimo 2 caracteres).';
    }
    if (!AuthValidators.isValidEmail(email)) {
      emailErr = 'Introduce un correo electrónico válido.';
    }
    if (!strength.isValidForRegistration) {
      passErr = 'Cumple los 3 requisitos de seguridad de la contraseña.';
    }
    if (confirm.isEmpty || confirm != pass) {
      confirmErr = 'Las contraseñas no coinciden.';
    }
    if (!_acceptLegal) {
      legalErr = 'Debes aceptar los términos y la política de privacidad.';
    }

    setState(() {
      _nameError = nameErr;
      _emailError = emailErr;
      _passwordError = passErr;
      _confirmError = confirmErr;
      _legalError = legalErr;
    });

    return nameErr == null &&
        emailErr == null &&
        passErr == null &&
        confirmErr == null &&
        legalErr == null;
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
      await ref.read(authRepositoryProvider).register(
            displayName: _nameController.text.trim(),
            email: _emailController.text.trim(),
            password: _passwordController.text,
            acceptLegal: _acceptLegal,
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

  Future<void> _signUpOAuth({required bool apple}) async {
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

  @override
  Widget build(BuildContext context) {
    final emailValid = AuthValidators.isValidEmail(_emailController.text);
    final pass = _passwordController.text;
    final confirm = _confirmController.text;
    final strength = AuthValidators.assessPassword(pass);
    final showMatchBadge = confirm.isNotEmpty;
    final passwordsMatch = showMatchBadge && pass == confirm;

    final strengthColor = switch (strength.level) {
      1 => IronColors.formError,
      2 => IronColors.warningWarm,
      3 => IronColors.accentOlive,
      4 => IronColors.successGreen,
      _ => IronColors.trackLightEmpty,
    };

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
                  Row(
                    children: <Widget>[
                      IronCircleIconButton(
                        icon: Icons.arrow_back_rounded,
                        size: 40,
                        tooltip: 'Volver a Iniciar sesión',
                        backgroundColor: IronColors.card,
                        onPressed: () => context.go(IronRoutes.login),
                      ),
                      const SizedBox(width: 12),
                      const IronBrandPill(),
                    ],
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Crea tu cuenta IRON',
                    style: IronTypography.authTitle,
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Empieza a registrar tus comidas, macros y entreno.',
                    style: IronTypography.bodySecondary,
                  ),
                  const SizedBox(height: 20),
                  IronSurfaceCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        IronTextField(
                          label: 'Nombre',
                          controller: _nameController,
                          placeholder: 'Ej. Elena Morales',
                          textInputAction: TextInputAction.next,
                          prefixIcon: Icons.person_outline_rounded,
                          errorText: _nameError,
                        ),
                        const SizedBox(height: 14),
                        IronTextField(
                          label: 'Correo electrónico',
                          controller: _emailController,
                          placeholder: 'tu@email.com',
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          prefixIcon: Icons.mail_outline_rounded,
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
                          placeholder: 'Mínimo 8 caracteres',
                          obscureText: _obscurePassword,
                          textInputAction: TextInputAction.next,
                          prefixIcon: Icons.lock_outline_rounded,
                          labelTrailing: strength.level > 0
                              ? Text(
                                  strength.label,
                                  style: IronTypography.labelCompact.copyWith(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: strengthColor,
                                  ),
                                )
                              : null,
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
                        const SizedBox(height: 8),
                        Row(
                          children: List<Widget>.generate(4, (int idx) {
                            final active = idx < strength.level;
                            return Expanded(
                              child: AnimatedContainer(
                                duration: IronMotion.controlTransition,
                                curve: IronMotion.masterCurve,
                                height: 4,
                                margin: EdgeInsets.only(right: idx < 3 ? 6 : 0),
                                decoration: BoxDecoration(
                                  color: active
                                      ? strengthColor
                                      : IronColors.trackLightEmpty,
                                  borderRadius: IronRadii.pillBorder,
                                ),
                              ),
                            );
                          }),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: <Widget>[
                            _RequirementChip(
                              label: '8+ caracteres',
                              satisfied: strength.hasMinLength,
                            ),
                            _RequirementChip(
                              label: '1 mayúscula',
                              satisfied: strength.hasUppercase,
                            ),
                            _RequirementChip(
                              label: '1 número',
                              satisfied: strength.hasNumber,
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        IronTextField(
                          label: 'Confirmar contraseña',
                          controller: _confirmController,
                          placeholder: 'Repite tu contraseña',
                          obscureText: _obscureConfirm,
                          textInputAction: TextInputAction.done,
                          prefixIcon: Icons.lock_reset_rounded,
                          onSubmitted: (_) => _submit(),
                          labelTrailing: showMatchBadge
                              ? Text(
                                  passwordsMatch
                                      ? 'Coinciden'
                                      : 'No coinciden',
                                  style: IronTypography.labelCompact.copyWith(
                                    fontSize: 11.5,
                                    color: passwordsMatch
                                        ? IronColors.successGreen
                                        : IronColors.formError,
                                  ),
                                )
                              : null,
                          suffixWidget: IconButton(
                            tooltip: _obscureConfirm
                                ? 'Mostrar contraseña'
                                : 'Ocultar contraseña',
                            onPressed: () => setState(
                              () => _obscureConfirm = !_obscureConfirm,
                            ),
                            icon: Icon(
                              _obscureConfirm
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                              size: 18,
                              color: IronColors.textSecondary,
                            ),
                          ),
                          errorText: _confirmError,
                        ),
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: _legalError != null
                                ? IronColors.dangerBg
                                : IronColors.canvas,
                            borderRadius: IronRadii.inputBorder,
                            border: Border.all(
                              color: _legalError != null
                                  ? IronColors.formError
                                  : IronColors.borderCard,
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: <Widget>[
                              SizedBox(
                                width: 24,
                                height: 24,
                                child: Checkbox(
                                  value: _acceptLegal,
                                  activeColor: IronColors.hero,
                                  checkColor: IronColors.accentLime,
                                  shape: const RoundedRectangleBorder(
                                    borderRadius: BorderRadius.all(
                                      Radius.circular(IronRadii.checkbox),
                                    ),
                                  ),
                                  onChanged: (bool? v) {
                                    setState(() {
                                      _acceptLegal = v ?? false;
                                      if (_acceptLegal) {
                                        _legalError = null;
                                      }
                                    });
                                  },
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Wrap(
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: <Widget>[
                                    Text(
                                      'Acepto los ',
                                      style: IronTypography.bodySecondary.copyWith(
                                        fontSize: 12,
                                        color: IronColors.textPrimary,
                                      ),
                                    ),
                                    GestureDetector(
                                      onTap: () => _openLegal(LegalTab.terms),
                                      child: Text(
                                        'Términos',
                                        style: IronTypography.labelCompact
                                            .copyWith(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: IronColors.accentOlive,
                                          decoration: TextDecoration.underline,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      ' y la ',
                                      style: IronTypography.bodySecondary.copyWith(
                                        fontSize: 12,
                                        color: IronColors.textPrimary,
                                      ),
                                    ),
                                    GestureDetector(
                                      onTap: () => _openLegal(LegalTab.privacy),
                                      child: Text(
                                        'Política de privacidad',
                                        style: IronTypography.labelCompact
                                            .copyWith(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: IronColors.accentOlive,
                                          decoration: TextDecoration.underline,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      '.',
                                      style: IronTypography.bodySecondary.copyWith(
                                        fontSize: 12,
                                        color: IronColors.textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (_legalError != null) ...<Widget>[
                          const SizedBox(height: 5),
                          Text(
                            _legalError!,
                            style: IronTypography.labelCompact.copyWith(
                              fontSize: 11.5,
                              color: IronColors.formError,
                            ),
                          ),
                        ],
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
                          label: 'Crear cuenta',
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
                                'o regístrate con',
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
                                    : () => _signUpOAuth(apple: true),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: IronOutlineButton(
                                label: 'Google',
                                leading: const GoogleBrandIcon(),
                                onPressed: (_isSubmitting || _isOAuthLoading)
                                    ? null
                                    : () => _signUpOAuth(apple: false),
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
                          '¿Ya tienes cuenta?',
                          style: IronTypography.bodySecondary,
                        ),
                        GestureDetector(
                          onTap: () => context.go(IronRoutes.login),
                          child: Text(
                            'Iniciar sesión',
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

class _RequirementChip extends StatelessWidget {
  const _RequirementChip({
    required this.label,
    required this.satisfied,
  });

  final String label;
  final bool satisfied;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: IronMotion.controlTransition,
      curve: IronMotion.masterCurve,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: satisfied ? IronColors.tintOlive : IronColors.canvas,
        borderRadius: IronRadii.pillBorder,
        border: Border.all(
          color: satisfied
              ? IronColors.borderChipOlive
              : IronColors.borderCard,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(
            satisfied
                ? Icons.check_circle_rounded
                : Icons.radio_button_unchecked_rounded,
            size: 13,
            color: satisfied
                ? IronColors.accentOlive
                : IronColors.textSubtle,
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: IronTypography.labelCompact.copyWith(
              fontSize: 11,
              color: satisfied
                  ? IronColors.accentOlive
                  : IronColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
