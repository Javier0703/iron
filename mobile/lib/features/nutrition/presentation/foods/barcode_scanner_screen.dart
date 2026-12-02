import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iron_mobile/core/database/app_database.dart';
import 'package:iron_mobile/core/design_system/design_system.dart';
import 'package:iron_mobile/core/errors/error_message.dart';
import 'package:iron_mobile/features/nutrition/data/nutrition_providers.dart';
import 'package:iron_mobile/features/nutrition/data/scanner/mobile_scanner_barcode_port.dart';
import 'package:iron_mobile/features/nutrition/domain/entities/nutrition_entities.dart';
import 'package:iron_mobile/features/nutrition/domain/ports/barcode_scanner_port.dart';
import 'package:iron_mobile/features/nutrition/presentation/shared/nutrition_route_args.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

/// Native EAN/QR barcode scanner screen wired cleanly to [BarcodeScannerController]
/// and the 3-tier hybrid barcode lookup (`Drift -> Backend/OpenFoodFacts -> Manual`).
class BarcodeScannerScreen extends ConsumerStatefulWidget {
  const BarcodeScannerScreen({super.key});

  @override
  ConsumerState<BarcodeScannerScreen> createState() =>
      _BarcodeScannerScreenState();
}

class _BarcodeScannerScreenState extends ConsumerState<BarcodeScannerScreen> {
  final TextEditingController _manualCodeController = TextEditingController();

  BarcodeScannerController? _scannerController;
  StreamSubscription<BarcodeScannerStatus>? _statusSub;
  StreamSubscription<BarcodeDetection>? _barcodesSub;

  BarcodeScannerStatus _status = BarcodeScannerStatus.starting;
  bool _torchOn = false;
  bool _lookingUp = false;
  String? _statusMessage;
  BarcodeLookupResult? _missResult;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _bindController();
      }
    });
  }

  void _bindController() {
    final controller = ref.read(barcodeScannerControllerProvider);
    _scannerController = controller;
    _status = controller.status;
    _torchOn = controller.isTorchEnabled;

    _statusSub = controller.statusStream.listen((BarcodeScannerStatus next) {
      if (!mounted) {
        return;
      }
      setState(() {
        _status = next;
        _torchOn = controller.isTorchEnabled;
        if (next == BarcodeScannerStatus.permissionDenied) {
          _statusMessage = controller.lastFailure?.message ??
              'Permiso de cámara denegado. Actívalo o introduce el código manualmente.';
        } else if (next == BarcodeScannerStatus.unavailable) {
          _statusMessage = controller.lastFailure?.message ??
              'No hay cámara disponible en este dispositivo.';
        } else if (next == BarcodeScannerStatus.error) {
          _statusMessage = controller.lastFailure?.message ??
              'No se pudo iniciar la cámara.';
        } else {
          _statusMessage = null;
        }
      });
    });

    _barcodesSub = controller.barcodes.listen((BarcodeDetection detection) {
      unawaited(_handleBarcodeDetected(detection.rawValue));
    });

    unawaited(controller.start());
  }

  void _detachAndDisposeScanner() {
    unawaited(_statusSub?.cancel());
    _statusSub = null;
    unawaited(_barcodesSub?.cancel());
    _barcodesSub = null;
    final controller = _scannerController;
    _scannerController = null;
    if (controller != null) {
      unawaited(controller.dispose());
    }
  }

  void _closeWithOutcome([BarcodeScanOutcome? outcome]) {
    _detachAndDisposeScanner();
    if (!mounted) {
      return;
    }
    if (GoRouter.maybeOf(context) != null) {
      context.pop(outcome);
    } else {
      Navigator.of(context).pop(outcome);
    }
  }

  @override
  void dispose() {
    _detachAndDisposeScanner();
    _manualCodeController.dispose();
    super.dispose();
  }

  Future<void> _handleBarcodeDetected(String rawBarcode) async {
    if (!mounted || _lookingUp) {
      return;
    }
    final user = ref.read(primaryUserStreamProvider).valueOrNull;
    if (user == null) {
      return;
    }

    setState(() {
      _lookingUp = true;
      _missResult = null;
      _statusMessage = null;
    });

    await _scannerController?.pause();

    try {
      final result = await ref
          .read(foodsRepositoryProvider)
          .lookupByBarcode(user.id, rawBarcode);

      if (!mounted) {
        return;
      }

      if (result.isFound && result.food != null) {
        _closeWithOutcome(
          BarcodeScanOutcome.found(
            food: result.food!,
            fromRemote: result.status == BarcodeLookupStatus.foundRemoteCached,
          ),
        );
        return;
      }

      setState(() {
        _lookingUp = false;
        _missResult = result;
      });
    } catch (err) {
      if (!mounted) {
        return;
      }
      setState(() {
        _lookingUp = false;
        _statusMessage = describeUiError(err);
      });
      await _scannerController?.resume();
    }
  }

  Future<void> _submitManualCode() async {
    final code = _manualCodeController.text.trim();
    if (!BarcodeScannerController.validBarcodePattern.hasMatch(code)) {
      setState(() {
        _statusMessage = 'Introduce un código válido (4 a 64 caracteres).';
      });
      return;
    }
    await _handleBarcodeDetected(code);
  }

  Future<void> _scanAnother() async {
    setState(() {
      _missResult = null;
      _statusMessage = null;
    });
    await _scannerController?.resume();
  }

  @override
  Widget build(BuildContext context) {
    final controller = ref.watch(barcodeScannerControllerProvider);
    final port = controller.port;
    final hasCameraIssue =
        _status == BarcodeScannerStatus.permissionDenied ||
        _status == BarcodeScannerStatus.unavailable ||
        _status == BarcodeScannerStatus.error;

    return Scaffold(
      backgroundColor: IronColors.hero,
      body: SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            if (!hasCameraIssue &&
                !controller.isDisposed &&
                port is MobileScannerBarcodePort)
              MobileScanner(controller: port.nativeController)
            else
              Container(
                color: IronColors.hero,
                alignment: Alignment.center,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      hasCameraIssue
                          ? Icons.videocam_off_outlined
                          : Icons.qr_code_scanner_rounded,
                      size: 48,
                      color: IronColors.textDarkMuted,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      hasCameraIssue
                          ? 'Cámara no disponible'
                          : 'Visor de código de barras activo',
                      style: IronTypography.bodySecondary.copyWith(
                        color: IronColors.textDarkMuted,
                      ),
                    ),
                  ],
                ),
              ),
            IgnorePointer(
              child: Container(
                color: hasCameraIssue
                    ? IronColors.hero
                    : IronColors.scannerScrim,
                alignment: Alignment.center,
                child: hasCameraIssue
                    ? const SizedBox.shrink()
                    : Container(
                        width: 230,
                        height: 156,
                        decoration: BoxDecoration(
                          borderRadius: const BorderRadius.all(
                            Radius.circular(20),
                          ),
                          border: Border.all(
                            color: IronColors.accentLime,
                            width: 2.2,
                          ),
                          boxShadow: const <BoxShadow>[
                            BoxShadow(
                              color: IronColors.scannerReticleGlow,
                              blurRadius: 24,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                      ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      _ScannerCircleButton(
                        key: const Key('scanner_close_btn'),
                        icon: Icons.close_rounded,
                        tooltip: 'Cerrar escáner',
                        onTap: _closeWithOutcome,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Escanear código',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: IronTypography.cardTitle.copyWith(
                            color: IronColors.card,
                            fontSize: 17,
                          ),
                        ),
                      ),
                      if (!hasCameraIssue) ...<Widget>[
                        _ScannerCircleButton(
                          key: const Key('scanner_torch_btn'),
                          icon: _torchOn
                              ? Icons.flash_on_rounded
                              : Icons.flash_off_rounded,
                          tooltip: _torchOn ? 'Apagar linterna' : 'Linterna',
                          isActive: _torchOn,
                          onTap: () async {
                            await controller.toggleTorch();
                            if (mounted) {
                              setState(
                                () => _torchOn = controller.isTorchEnabled,
                              );
                            }
                          },
                        ),
                        const SizedBox(width: 8),
                        _ScannerCircleButton(
                          key: const Key('scanner_switch_camera_btn'),
                          icon: Icons.cameraswitch_outlined,
                          tooltip: 'Cambiar cámara',
                          onTap: () => unawaited(controller.switchCamera()),
                        ),
                      ],
                    ],
                  ),
                  const Spacer(),
                  if (_lookingUp)
                    _ScannerOverlayCard(
                      child: Row(
                        children: <Widget>[
                          const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.4,
                              color: IronColors.accentLime,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Buscando producto en catálogo y OpenFoodFacts...',
                              style: IronTypography.bodySecondary.copyWith(
                                color: IronColors.card,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  else if (_missResult != null)
                    _BarcodeMissCard(
                      result: _missResult!,
                      onCreateManual: () => _closeWithOutcome(
                        BarcodeScanOutcome.createManual(_missResult!.barcode),
                      ),
                      onScanAnother: _scanAnother,
                    )
                  else if (hasCameraIssue)
                    _ScannerErrorCard(
                      status: _status,
                      message: _statusMessage ??
                          'No se pudo acceder a la cámara del dispositivo.',
                      manualController: _manualCodeController,
                      onRetry: () => unawaited(controller.start()),
                      onSubmitManual: () => unawaited(_submitManualCode()),
                      onBack: _closeWithOutcome,
                    )
                  else
                    _ScannerOverlayCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text(
                            'Apunta al código de barras EAN o QR del envase',
                            textAlign: TextAlign.center,
                            style: IronTypography.labelCompact.copyWith(
                              color: IronColors.card,
                              fontSize: 13,
                            ),
                          ),
                          if (_statusMessage != null) ...<Widget>[
                            const SizedBox(height: 6),
                            Text(
                              _statusMessage!,
                              textAlign: TextAlign.center,
                              style: IronTypography.bodySecondary.copyWith(
                                color: IronColors.macroFats,
                                fontSize: 12,
                              ),
                            ),
                          ],
                          const SizedBox(height: 10),
                          _ManualBarcodeRow(
                            controller: _manualCodeController,
                            onSubmit: () => unawaited(_submitManualCode()),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScannerCircleButton extends StatelessWidget {
  const _ScannerCircleButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.isActive = false,
    super.key,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isActive ? IronColors.accentLime : IronColors.heroSub,
      shape: CircleBorder(
        side: BorderSide(
          color: isActive ? IronColors.accentLime : IronColors.heroWhiteBorder,
        ),
      ),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Tooltip(
          message: tooltip,
          child: SizedBox(
            width: 40,
            height: 40,
            child: Icon(
              icon,
              size: 19,
              color: isActive ? IronColors.hero : IronColors.card,
            ),
          ),
        ),
      ),
    );
  }
}

class _ScannerOverlayCard extends StatelessWidget {
  const _ScannerOverlayCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: IronColors.heroSub,
        borderRadius: const BorderRadius.all(Radius.circular(20)),
        border: Border.all(color: IronColors.heroWhiteBorder),
      ),
      child: child,
    );
  }
}

class _BarcodeMissCard extends StatelessWidget {
  const _BarcodeMissCard({
    required this.result,
    required this.onCreateManual,
    required this.onScanAnother,
  });

  final BarcodeLookupResult result;
  final VoidCallback onCreateManual;
  final VoidCallback onScanAnother;

  @override
  Widget build(BuildContext context) {
    final isOffline = result.status == BarcodeLookupStatus.offlineMiss;
    final title = isOffline
        ? 'Sin conexión para consultar OpenFoodFacts'
        : 'Producto no encontrado';
    final body = isOffline
        ? 'Este código no está en tu catálogo local. Puedes crearlo ahora mismo offline con el código pre-rellenado.'
        : 'El código no figura en IRON ni en OpenFoodFacts. Puedes darlo de alta en segundos.';

    return _ScannerOverlayCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: const BoxDecoration(
                  color: IronColors.heroLimeTintBg,
                  borderRadius: IronRadii.pillBorder,
                ),
                child: Text(
                  result.barcode,
                  style: IronTypography.labelCompact.tabular.copyWith(
                    color: IronColors.accentLime,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  isOffline ? 'Modo offline' : 'Nuevo producto',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: IronTypography.bodySecondary.copyWith(
                    color: IronColors.textDarkMuted,
                    fontSize: 11.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            title,
            style: IronTypography.cardTitle.copyWith(
              color: IronColors.card,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            body,
            style: IronTypography.bodySecondary.copyWith(
              color: IronColors.textDarkMuted,
            ),
          ),
          const SizedBox(height: 14),
          IronPrimaryCtaButton(
            key: const Key('scanner_create_manual_btn'),
            label: 'Crear producto con este código',
            leadingIcon: Icons.add_rounded,
            onPressed: onCreateManual,
          ),
          const SizedBox(height: 8),
          TextButton(
            key: const Key('scanner_retry_scan_btn'),
            onPressed: onScanAnother,
            child: Text(
              'Escanear otro código',
              style: IronTypography.labelCompact.copyWith(
                color: IronColors.card,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ScannerErrorCard extends StatelessWidget {
  const _ScannerErrorCard({
    required this.status,
    required this.message,
    required this.manualController,
    required this.onRetry,
    required this.onSubmitManual,
    required this.onBack,
  });

  final BarcodeScannerStatus status;
  final String message;
  final TextEditingController manualController;
  final VoidCallback onRetry;
  final VoidCallback onSubmitManual;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final title = status == BarcodeScannerStatus.permissionDenied
        ? 'Permiso de cámara denegado'
        : 'Cámara no disponible';

    return _ScannerOverlayCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            title,
            style: IronTypography.cardTitle.copyWith(
              color: IronColors.card,
              fontSize: 16.5,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            message,
            style: IronTypography.bodySecondary.copyWith(
              color: IronColors.textDarkMuted,
            ),
          ),
          const SizedBox(height: 12),
          _ManualBarcodeRow(
            controller: manualController,
            onSubmit: onSubmitManual,
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Expanded(
                child: OutlinedButton(
                  key: const Key('scanner_permission_back_btn'),
                  onPressed: onBack,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: IronColors.card,
                    side: const BorderSide(color: IronColors.heroWhiteBorder),
                    minimumSize: const Size.fromHeight(44),
                    shape: const RoundedRectangleBorder(
                      borderRadius: IronRadii.ctaBorder,
                    ),
                  ),
                  child: const Text('Volver'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: IronPrimaryCtaButton(
                  key: const Key('scanner_permission_retry_btn'),
                  label: 'Reintentar',
                  onPressed: onRetry,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ManualBarcodeRow extends StatelessWidget {
  const _ManualBarcodeRow({
    required this.controller,
    required this.onSubmit,
  });

  final TextEditingController controller;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: TextField(
            key: const Key('scanner_manual_barcode_input'),
            controller: controller,
            keyboardType: TextInputType.text,
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => onSubmit(),
            style: IronTypography.bodyInput.tabular.copyWith(
              color: IronColors.card,
            ),
            decoration: InputDecoration(
              hintText: 'Introducir EAN manualmente...',
              hintStyle: IronTypography.bodySecondary.copyWith(
                color: IronColors.textDarkMuted,
              ),
              filled: true,
              fillColor: IronColors.darkFieldBg,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
              enabledBorder: const OutlineInputBorder(
                borderRadius: IronRadii.inputBorder,
                borderSide: BorderSide(color: IronColors.darkFieldBorder),
              ),
              focusedBorder: const OutlineInputBorder(
                borderRadius: IronRadii.inputBorder,
                borderSide: BorderSide(color: IronColors.accentLime),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Material(
          color: IronColors.accentLime,
          borderRadius: IronRadii.inputBorder,
          child: InkWell(
            key: const Key('scanner_manual_lookup_btn'),
            borderRadius: IronRadii.inputBorder,
            onTap: onSubmit,
            child: const SizedBox(
              width: 44,
              height: 44,
              child: Icon(
                Icons.search_rounded,
                size: 20,
                color: IronColors.hero,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
