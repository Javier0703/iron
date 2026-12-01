import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:iron_mobile/core/design_system/design_system.dart';
import 'package:iron_mobile/core/errors/error_message.dart';
import 'package:iron_mobile/core/providers/core_providers.dart';
import 'package:iron_mobile/features/auth/domain/password_strength.dart';

/// 2-state Recover Password bottom sheet (`form` -> `link sent`).
class ForgotPasswordSheet extends ConsumerStatefulWidget {
  const ForgotPasswordSheet({
    this.initialEmail = '',
    super.key,
  });

  final String initialEmail;

  @override
  ConsumerState<ForgotPasswordSheet> createState() =>
      _ForgotPasswordSheetState();
}

class _ForgotPasswordSheetState extends ConsumerState<ForgotPasswordSheet> {
  late final TextEditingController _emailController;
  String? _errorText;
  String? _sentMessage;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: widget.initialEmail.trim());
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final email = _emailController.text.trim();
    if (!AuthValidators.isValidEmail(email)) {
      setState(() => _errorText = 'Introduce un correo electrónico válido.');
      return;
    }

    setState(() {
      _errorText = null;
      _isSubmitting = true;
    });

    try {
      final msg =
          await ref.read(authRepositoryProvider).forgotPassword(email: email);
      if (!mounted) {
        return;
      }
      setState(() {
        _isSubmitting = false;
        _sentMessage = msg;
      });
    } on Object catch (err) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isSubmitting = false;
        _errorText = describeUiError(err);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final sent = _sentMessage != null;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        IronSheetHeader(
          title: 'Recuperar contraseña',
          subtitle: sent
              ? 'Revisa tu bandeja de entrada'
              : 'Te enviaremos un enlace seguro de restablecimiento',
        ),
        if (!sent) ...<Widget>[
          IronTextField(
            label: 'Correo electrónico',
            controller: _emailController,
            placeholder: 'tu@email.com',
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.send,
            prefixIcon: Icons.mail_outline_rounded,
            errorText: _errorText,
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: 16),
          IronPrimaryCtaButton(
            label: 'Enviar enlace de recuperación',
            isLoading: _isSubmitting,
            onPressed: _submit,
          ),
        ] else ...<Widget>[
          IronSurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Container(
                      width: 40,
                      height: 40,
                      decoration: const BoxDecoration(
                        color: IronColors.tintOlive,
                        borderRadius: BorderRadius.all(
                          Radius.circular(IronRadii.iconBox),
                        ),
                      ),
                      child: const Icon(
                        Icons.mark_email_read_outlined,
                        color: IronColors.accentOlive,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          const Text('Enlace enviado', style: IronTypography.cardTitle),
                          const SizedBox(height: 2),
                          Text(
                            _emailController.text.trim(),
                            style: IronTypography.bodySecondary.copyWith(
                              color: IronColors.accentOlive,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  _sentMessage!,
                  style: IronTypography.bodySecondary,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          IronPrimaryCtaButton(
            label: 'Volver a iniciar sesión',
            onPressed: () => Navigator.of(context).pop(),
          ),
          const SizedBox(height: 10),
          IronOutlineButton(
            label: 'Reenviar correo',
            onPressed: () => setState(() => _sentMessage = null),
          ),
        ],
      ],
    );
  }
}
