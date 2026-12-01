import 'package:flutter/material.dart';

import 'package:iron_mobile/core/design_system/widgets/iron_buttons.dart';
import 'package:iron_mobile/core/theme/iron_theme.dart';

/// Shows an IRON rounded bottom sheet (`radius: 30` top, `#F6F7F4` canvas, handle bar,
/// keyboard inset padding, and SafeArea bottom).
Future<T?> showIronBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isScrollControlled = true,
  bool isDismissible = true,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: isScrollControlled,
    isDismissible: isDismissible,
    enableDrag: isDismissible,
    backgroundColor: IronColors.canvas,
    barrierColor: IronColors.scrimModal,
    shape: const RoundedRectangleBorder(borderRadius: IronRadii.sheetTopBorder),
    builder: (BuildContext sheetContext) {
      final bottomInset = MediaQuery.viewInsetsOf(sheetContext).bottom;
      return SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.only(bottom: bottomInset),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.90,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const SizedBox(height: 10),
                Container(
                  width: 40,
                  height: 4,
                  decoration: const BoxDecoration(
                    color: IronColors.sheetHandle,
                    borderRadius: IronRadii.pillBorder,
                  ),
                ),
                const SizedBox(height: 10),
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                    child: builder(sheetContext),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

/// Standard sheet header (`title`, optional `subtitle`, and circular close button).
class IronSheetHeader extends StatelessWidget {
  const IronSheetHeader({
    required this.title,
    this.subtitle,
    this.onClose,
    super.key,
  });

  final String title;
  final String? subtitle;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(title, style: IronTypography.sectionTitle),
                if (subtitle != null && subtitle!.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 3),
                  Text(subtitle!, style: IronTypography.bodySecondary),
                ],
              ],
            ),
          ),
          const SizedBox(width: 12),
          IronCircleIconButton(
            icon: Icons.close_rounded,
            size: 32,
            tooltip: 'Cerrar',
            backgroundColor: IronColors.card,
            onPressed: onClose ?? () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}

/// Shows an IRON centered modal dialog (`radius: 26`, `centerModal` shadow, `masterCurve` transition).
Future<T?> showIronCenterModal<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
}) {
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: 'Cerrar modal',
    barrierColor: IronColors.scrimModal,
    transitionDuration: IronMotion.sheetTransition,
    pageBuilder: (
      BuildContext dialogContext,
      Animation<double> animation,
      Animation<double> secondaryAnimation,
    ) {
      return Center(
        child: Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            bottom: MediaQuery.viewInsetsOf(dialogContext).bottom,
          ),
          child: Material(
            color: IronColors.card,
            borderRadius: const BorderRadius.all(Radius.circular(IronRadii.modal)),
            elevation: 0,
            child: Container(
              width: double.infinity,
              constraints: const BoxConstraints(maxWidth: 420),
              decoration: BoxDecoration(
                color: IronColors.card,
                borderRadius: const BorderRadius.all(Radius.circular(IronRadii.modal)),
                border: Border.all(color: IronColors.borderCard),
                boxShadow: IronShadows.centerModal,
              ),
              padding: const EdgeInsets.all(20),
              child: SingleChildScrollView(
                child: builder(dialogContext),
              ),
            ),
          ),
        ),
      );
    },
    transitionBuilder: (
      BuildContext context,
      Animation<double> animation,
      Animation<double> secondaryAnimation,
      Widget child,
    ) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: IronMotion.masterCurve,
      );
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.94, end: 1.0).animate(curved),
          child: child,
        ),
      );
    },
  );
}

/// Shows IRON's dark `#141B17` floating pill toast with a `#D2F85E` Volt-Lime status dot.
void showIronToast(BuildContext context, String message) {
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) {
    return;
  }
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        duration: IronMotion.toastAutoDismiss,
        behavior: SnackBarBehavior.floating,
        backgroundColor: IronColors.hero,
        elevation: 0,
        margin: const EdgeInsets.fromLTRB(24, 0, 24, 16),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: const RoundedRectangleBorder(
          borderRadius: IronRadii.pillBorder,
          side: BorderSide(color: IronColors.heroBorderSubtle),
        ),
        content: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: IronColors.accentLime,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: IronTypography.labelCompact.copyWith(
                  fontSize: 12.5,
                  color: IronColors.card,
                ),
              ),
            ),
          ],
        ),
      ),
    );
}
