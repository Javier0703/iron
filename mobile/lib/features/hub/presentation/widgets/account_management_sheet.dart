import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:iron_mobile/core/design_system/design_system.dart';
import 'package:iron_mobile/core/errors/error_message.dart';
import 'package:iron_mobile/core/providers/core_providers.dart';
import 'package:iron_mobile/core/router/iron_routes.dart';
import 'package:iron_mobile/features/users/data/user_profile_repository.dart';
import 'package:iron_mobile/features/users/domain/entities/user_entities.dart';

/// Account Management bottom sheet with live display-name editing,
/// inline `@handle` drawer with debounced availability checking, and full Logout.
class AccountManagementSheet extends ConsumerStatefulWidget {
  const AccountManagementSheet({
    required this.profile,
    super.key,
  });

  final UserProfileEntity profile;

  @override
  ConsumerState<AccountManagementSheet> createState() =>
      _AccountManagementSheetState();
}

class _AccountManagementSheetState
    extends ConsumerState<AccountManagementSheet> {
  static final RegExp _handleRx = RegExp(r'^[a-zA-Z0-9_]{3,24}$');

  late final TextEditingController _nameController;
  late final TextEditingController _handleController;

  Timer? _debounceTimer;
  bool _savingName = false;
  bool _drawerOpen = false;
  bool _checkingHandle = false;
  bool _savingHandle = false;
  bool _loggingOut = false;

  String? _nameError;
  HandleAvailabilityEntity? _availability;
  String? _handleError;
  int _checkNonce = 0;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.profile.displayName)
      ..addListener(() {
        if (mounted) {
          setState(() => _nameError = null);
        }
      });
    _handleController = TextEditingController(text: widget.profile.handle);
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _nameController.dispose();
    _handleController.dispose();
    super.dispose();
  }

  String _initialsFrom(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((String s) => s.isNotEmpty)
        .toList(growable: false);
    if (parts.isEmpty) {
      return 'IR';
    }
    if (parts.length == 1) {
      final first = parts.first;
      return first.substring(0, first.length >= 2 ? 2 : 1).toUpperCase();
    }
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }

  Future<void> _saveName() async {
    final trimmed = _nameController.text.trim();
    if (trimmed.length < 2 || trimmed.length > 60) {
      setState(() {
        _nameError = 'El nombre debe tener entre 2 y 60 caracteres.';
      });
      return;
    }

    setState(() => _savingName = true);
    try {
      await ref.read(userProfileRepositoryProvider).updateProfile(
            widget.profile.id,
            UpdateUserProfileInput(displayName: trimmed),
          );
      if (!mounted) {
        return;
      }
      setState(() => _savingName = false);
      showIronToast(context, 'Nombre actualizado');
    } on Object catch (err) {
      if (!mounted) {
        return;
      }
      setState(() {
        _savingName = false;
        _nameError = describeUiError(err);
      });
    }
  }

  void _onHandleTextChanged(String raw, String currentHandle) {
    _debounceTimer?.cancel();
    var cleaned = raw.trim();
    if (cleaned.startsWith('@')) {
      cleaned = cleaned.substring(1);
    }

    if (cleaned.toLowerCase() == currentHandle.toLowerCase()) {
      setState(() {
        _checkingHandle = false;
        _availability = null;
        _handleError = 'Ese ya es tu @handle actual.';
      });
      return;
    }

    if (!_handleRx.hasMatch(cleaned)) {
      setState(() {
        _checkingHandle = false;
        _availability = null;
        _handleError =
            'Usa entre 3 y 24 caracteres: letras, números o guion bajo (_).';
      });
      return;
    }

    setState(() {
      _checkingHandle = true;
      _availability = null;
      _handleError = null;
    });

    final nonce = ++_checkNonce;
    _debounceTimer = Timer(const Duration(milliseconds: 350), () async {
      try {
        final res = await ref
            .read(userProfileRepositoryProvider)
            .checkHandleAvailability(cleaned);
        if (!mounted || nonce != _checkNonce) {
          return;
        }
        setState(() {
          _checkingHandle = false;
          _availability = res;
          _handleError = res.available ? null : _mapHandleReason(res.reason);
        });
      } on Object catch (err) {
        if (!mounted || nonce != _checkNonce) {
          return;
        }
        setState(() {
          _checkingHandle = false;
          _availability = null;
          _handleError = describeUiError(err);
        });
      }
    });
  }

  String _mapHandleReason(String? reason) {
    return switch (reason) {
      'already_taken' => 'Este @handle ya está en uso.',
      'reserved_handle' => 'Este @handle está reservado por IRON.',
      _ => (reason != null && reason.isNotEmpty)
          ? reason
          : 'Este @handle no está disponible.',
    };
  }

  Future<void> _saveHandle() async {
    final availability = _availability;
    if (availability == null || !availability.available) {
      return;
    }
    setState(() => _savingHandle = true);
    try {
      await ref
          .read(userProfileRepositoryProvider)
          .updateHandle(_handleController.text.trim());
      if (!mounted) {
        return;
      }
      setState(() {
        _savingHandle = false;
        _drawerOpen = false;
        _availability = null;
        _handleError = null;
      });
      showIronToast(context, 'Nombre de usuario actualizado');
    } on Object catch (err) {
      if (!mounted) {
        return;
      }
      setState(() {
        _savingHandle = false;
        _handleError = describeUiError(err);
      });
    }
  }

  Future<void> _logout() async {
    _debounceTimer?.cancel();
    setState(() => _loggingOut = true);
    final router = GoRouter.of(context);
    final navigator = Navigator.of(context);
    try {
      await ref.read(authRepositoryProvider).logout();
    } on Object {
      // Tokens and Drift tables are purged inside SessionLifecycleManager even if
      // an observer throws during teardown; always finish navigation to login.
    } finally {
      if (mounted) {
        setState(() => _loggingOut = false);
        if (navigator.canPop()) {
          navigator.pop();
        }
      }
      router.go(IronRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    final liveProfile = ref
            .watch(userProfileStreamProvider(widget.profile.id))
            .valueOrNull ??
        widget.profile;
    final liveName = _nameController.text.trim().isNotEmpty
        ? _nameController.text.trim()
        : liveProfile.displayName;
    final canSaveHandle =
        !_checkingHandle && (_availability?.available ?? false) && !_savingHandle;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const IronSheetHeader(
          title: 'Gestión de cuenta',
          subtitle: 'Perfil público, usuario y sesión',
        ),
        IronSurfaceCard(
          child: Row(
            children: <Widget>[
              Container(
                width: 48,
                height: 48,
                decoration: const BoxDecoration(
                  color: IronColors.hero,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  _initialsFrom(liveName),
                  style: IronTypography.cardTitle.copyWith(
                    color: IronColors.accentLime,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      liveName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: IronTypography.cardTitle,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '@${liveProfile.handle}',
                      style: IronTypography.bodySecondary.copyWith(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: liveProfile.entitlements.isVip
                      ? IronColors.hero
                      : IronColors.tintOlive,
                  borderRadius: IronRadii.pillBorder,
                ),
                child: Text(
                  liveProfile.entitlements.isVip ? 'IRON VIP' : 'Plan Free',
                  style: IronTypography.labelCompact.copyWith(
                    fontSize: 11,
                    color: liveProfile.entitlements.isVip
                        ? IronColors.accentLime
                        : IronColors.accentOlive,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        IronSurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              IronTextField(
                label: 'Nombre visible',
                controller: _nameController,
                placeholder: 'Tu nombre',
                errorText: _nameError,
                suffixWidget: TextButton(
                  onPressed: _savingName ? null : _saveName,
                  child: Text(
                    _savingName ? '...' : 'Guardar',
                    style: IronTypography.labelCompact.copyWith(
                      color: IronColors.accentOlive,
                    ),
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Divider(color: IronColors.dividerSubtle, height: 1),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const Text(
                          'Nombre de usuario',
                          style: IronTypography.labelCompact,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '@${liveProfile.handle}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: IronTypography.bodySecondary,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _drawerOpen = !_drawerOpen;
                        if (_drawerOpen) {
                          _handleController.text = liveProfile.handle;
                          _availability = null;
                          _handleError = null;
                        }
                      });
                    },
                    style: TextButton.styleFrom(
                      backgroundColor: IronColors.tintOlive,
                      foregroundColor: IronColors.accentOlive,
                      shape: const RoundedRectangleBorder(
                        borderRadius: IronRadii.pillBorder,
                      ),
                    ),
                    child: Text(
                      _drawerOpen ? 'Cerrar' : 'Cambiar',
                      style: IronTypography.labelCompact.copyWith(
                        color: IronColors.accentOlive,
                      ),
                    ),
                  ),
                ],
              ),
              AnimatedSize(
                duration: IronMotion.drawerExpand,
                curve: IronMotion.masterCurve,
                child: _drawerOpen
                    ? Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: IronColors.canvas,
                            borderRadius: IronRadii.inputBorder,
                            border: Border.all(color: IronColors.borderCard),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              IronTextField(
                                label: 'Nuevo @handle',
                                controller: _handleController,
                                prefixText: '@',
                                placeholder: 'atleta_iron',
                                onChanged: (String v) =>
                                    _onHandleTextChanged(v, liveProfile.handle),
                              ),
                              const SizedBox(height: 8),
                              if (_checkingHandle)
                                Row(
                                  children: <Widget>[
                                    const SizedBox(
                                      width: 14,
                                      height: 14,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: IronColors.hero,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Comprobando disponibilidad...',
                                      style: IronTypography.bodySecondary
                                          .copyWith(fontSize: 12),
                                    ),
                                  ],
                                )
                              else if (_availability != null &&
                                  _availability!.available)
                                Text(
                                  '@${_availability!.normalizedHandle} está disponible',
                                  style: IronTypography.labelCompact.copyWith(
                                    color: IronColors.successGreen,
                                  ),
                                )
                              else if (_handleError != null)
                                Text(
                                  _handleError!,
                                  style: IronTypography.labelCompact.copyWith(
                                    color: IronColors.formError,
                                  ),
                                ),
                              const SizedBox(height: 10),
                              IronPrimaryCtaButton(
                                label: 'Guardar @handle',
                                isLoading: _savingHandle,
                                onPressed: canSaveHandle ? _saveHandle : null,
                              ),
                            ],
                          ),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Divider(color: IronColors.dividerSubtle, height: 1),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  const Text('Correo electrónico', style: IronTypography.labelCompact),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      liveProfile.email,
                      overflow: TextOverflow.ellipsis,
                      style: IronTypography.bodySecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: <Widget>[
            Expanded(
              child: IronOutlineButton(
                label: 'Mi perfil',
                height: 44,
                onPressed: () {
                  Navigator.of(context).pop();
                  context.go(IronRoutes.nutritionProfile);
                },
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: IronOutlineButton(
                label: 'Configuración',
                height: 44,
                onPressed: () {
                  Navigator.of(context).pop();
                  context.go(IronRoutes.nutritionSettings);
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        IronOutlineButton(
          label: 'Cerrar sesión',
          leading: const Icon(
            Icons.logout_rounded,
            size: 18,
            color: IronColors.danger,
          ),
          isLoading: _loggingOut,
          foregroundColor: IronColors.danger,
          backgroundColor: IronColors.dangerBg,
          borderColor: IronColors.dangerBorder,
          onPressed: _loggingOut ? null : _logout,
        ),
      ],
    );
  }
}
