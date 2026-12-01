import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:iron_mobile/core/design_system/design_system.dart';
import 'package:iron_mobile/features/auth/domain/biometric_auth_service.dart';

/// Face ID / Biometrics bottom sheet with animated `scanRing` and safe degradation
/// when hardware/platform biometrics are unavailable.
class FaceIdSheet extends ConsumerStatefulWidget {
  const FaceIdSheet({
    required this.onAuthenticated,
    super.key,
  });

  final VoidCallback onAuthenticated;

  @override
  ConsumerState<FaceIdSheet> createState() => _FaceIdSheetState();
}

class _FaceIdSheetState extends ConsumerState<FaceIdSheet>
    with SingleTickerProviderStateMixin {
  late final AnimationController _scanController;
  BiometricAuthStatus? _status;
  String? _statusMessage;
  bool _scanning = true;

  @override
  void initState() {
    super.initState();
    _scanController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
    unawaited(_runBiometricCheck());
  }

  @override
  void dispose() {
    _scanController.dispose();
    super.dispose();
  }

  Future<void> _runBiometricCheck() async {
    setState(() {
      _scanning = true;
      _status = null;
      _statusMessage = null;
    });
    if (!_scanController.isAnimating) {
      unawaited(_scanController.repeat());
    }

    final service = ref.read(biometricAuthServiceProvider);
    final supported = await service.isSupported();
    if (!mounted) {
      return;
    }

    if (!supported) {
      _scanController.stop();
      setState(() {
        _scanning = false;
        _status = BiometricAuthStatus.unsupported;
        _statusMessage =
            'Este dispositivo o entorno no admite verificación biométrica.';
      });
      return;
    }

    final result = await service.authenticate(
      reason: 'Verifica tu identidad para entrar en IRON',
    );
    if (!mounted) {
      return;
    }

    _scanController.stop();
    setState(() {
      _scanning = false;
      _status = result.status;
      _statusMessage = result.message;
    });

    if (result.isSuccess) {
      widget.onAuthenticated();
      if (mounted) {
        Navigator.of(context).pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isUnsupported = _status == BiometricAuthStatus.unsupported;
    final isSuccess = _status == BiometricAuthStatus.success;
    final isRetryableError = _status == BiometricAuthStatus.cancelled ||
        _status == BiometricAuthStatus.failed;

    final titleText = isUnsupported
        ? 'Biometría no disponible'
        : isSuccess
            ? 'Identidad verificada'
            : isRetryableError
                ? 'No se pudo verificar'
                : 'Verificando Face ID...';

    final subtitleText = isUnsupported
        ? (_statusMessage ??
            'Usa tu correo electrónico y contraseña para acceder de forma segura.')
        : isSuccess
            ? 'Acceso autorizado correctamente.'
            : isRetryableError
                ? (_statusMessage ??
                    'Intenta de nuevo o accede con tu contraseña.')
                : 'Acerca tu rostro o sensor biométrico para continuar.';

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const IronSheetHeader(
          title: 'Acceso biométrico',
          subtitle: 'Face ID / Biometría del dispositivo',
        ),
        const SizedBox(height: 8),
        Center(
          child: SizedBox(
            width: 108,
            height: 108,
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                if (_scanning)
                  AnimatedBuilder(
                    animation: _scanController,
                    builder: (BuildContext context, Widget? child) {
                      final scale = 0.85 + (_scanController.value * 0.35);
                      final opacity = (1.0 - _scanController.value) * 0.7;
                      return Transform.scale(
                        scale: scale,
                        child: Container(
                          width: 92,
                          height: 92,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: IronColors.accentLime.withValues(
                                alpha: opacity,
                              ),
                              width: 2.5,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                Container(
                  width: 76,
                  height: 76,
                  decoration: BoxDecoration(
                    color: isUnsupported
                        ? IronColors.tintWarm
                        : IronColors.hero,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isUnsupported
                          ? IronColors.warningBorderLight
                          : IronColors.heroBorderSubtle,
                    ),
                  ),
                  child: Icon(
                    isUnsupported
                        ? Icons.info_outline_rounded
                        : isSuccess
                            ? Icons.check_rounded
                            : Icons.face_unlock_outlined,
                    size: 34,
                    color: isUnsupported
                        ? IronColors.warningWarm
                        : IronColors.accentLime,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          titleText,
          textAlign: TextAlign.center,
          style: IronTypography.sectionTitle,
        ),
        const SizedBox(height: 6),
        Text(
          subtitleText,
          textAlign: TextAlign.center,
          style: IronTypography.bodySecondary,
        ),
        const SizedBox(height: 20),
        if (isUnsupported)
          IronPrimaryCtaButton(
            label: 'Usar correo y contraseña',
            onPressed: () => Navigator.of(context).pop(),
          )
        else if (isRetryableError) ...<Widget>[
          IronPrimaryCtaButton(
            label: 'Reintentar biometría',
            onPressed: _runBiometricCheck,
          ),
          const SizedBox(height: 10),
          IronOutlineButton(
            label: 'Usar correo y contraseña',
            onPressed: () => Navigator.of(context).pop(),
          ),
        ] else
          IronOutlineButton(
            label: 'Cancelar',
            onPressed: () => Navigator.of(context).pop(),
          ),
      ],
    );
  }
}
