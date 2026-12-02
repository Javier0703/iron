import 'package:flutter/material.dart';

import 'package:iron_mobile/core/theme/iron_theme.dart';

/// Signature `#D2F85E` Volt-Lime full-width CTA button with loading state and tactile scale.
class IronPrimaryCtaButton extends StatefulWidget {
  const IronPrimaryCtaButton({
    required this.label,
    required this.onPressed,
    this.leadingIcon,
    this.trailingIcon,
    this.isLoading = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? leadingIcon;
  final IconData? trailingIcon;
  final bool isLoading;

  @override
  State<IronPrimaryCtaButton> createState() => _IronPrimaryCtaButtonState();
}

class _IronPrimaryCtaButtonState extends State<IronPrimaryCtaButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null && !widget.isLoading;
    return AnimatedScale(
      scale: (_pressed && enabled) ? 0.985 : 1.0,
      duration: IronMotion.tap,
      curve: IronMotion.masterCurve,
      child: SizedBox(
        width: double.infinity,
        height: IronSpacing.ctaHeight,
        child: Listener(
          onPointerDown: (_) => setState(() => _pressed = true),
          onPointerUp: (_) => setState(() => _pressed = false),
          onPointerCancel: (_) => setState(() => _pressed = false),
          child: ElevatedButton(
            onPressed: enabled ? widget.onPressed : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: IronColors.accentLime,
              disabledBackgroundColor: IronColors.tintOlive,
              foregroundColor: IronColors.hero,
              disabledForegroundColor: IronColors.textSecondary,
              elevation: 0,
              shape: const RoundedRectangleBorder(borderRadius: IronRadii.ctaBorder),
            ),
            child: widget.isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.3,
                      color: IronColors.hero,
                    ),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      if (widget.leadingIcon != null) ...<Widget>[
                        Icon(widget.leadingIcon, size: 18, color: IronColors.hero),
                        const SizedBox(width: IronSpacing.sm),
                      ],
                      Flexible(
                        child: Text(
                          widget.label,
                          overflow: TextOverflow.ellipsis,
                          style: IronTypography.buttonPrimary.tabular,
                        ),
                      ),
                      if (widget.trailingIcon != null) ...<Widget>[
                        const SizedBox(width: IronSpacing.sm),
                        Icon(widget.trailingIcon, size: 18, color: IronColors.hero),
                      ],
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

/// Secondary dark button (`#141B17` fill, white text) used for Apple OAuth and secondary confirmations.
class IronSecondaryDarkButton extends StatelessWidget {
  const IronSecondaryDarkButton({
    required this.label,
    required this.onPressed,
    this.leading,
    this.isLoading = false,
    this.height = IronSpacing.secondaryButtonHeight,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final Widget? leading;
  final bool isLoading;
  final double height;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !isLoading;
    return SizedBox(
      width: double.infinity,
      height: height,
      child: FilledButton(
        onPressed: enabled ? onPressed : null,
        style: FilledButton.styleFrom(
          backgroundColor: IronColors.hero,
          disabledBackgroundColor: IronColors.heroSub,
          foregroundColor: IronColors.card,
          elevation: 0,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(IronRadii.input)),
          ),
        ),
        child: isLoading
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  color: IronColors.card,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  if (leading != null) ...<Widget>[
                    leading!,
                    const SizedBox(width: 8),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: IronTypography.labelCompact.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: IronColors.card,
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

/// White bordered button (`#FFFFFF`, `borderCard`) used for Google OAuth, Cancel, etc.
class IronOutlineButton extends StatelessWidget {
  const IronOutlineButton({
    required this.label,
    required this.onPressed,
    this.leading,
    this.isLoading = false,
    this.height = IronSpacing.secondaryButtonHeight,
    this.foregroundColor = IronColors.textPrimary,
    this.borderColor = IronColors.borderCard,
    this.backgroundColor = IronColors.card,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final Widget? leading;
  final bool isLoading;
  final double height;
  final Color foregroundColor;
  final Color borderColor;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !isLoading;
    return SizedBox(
      width: double.infinity,
      height: height,
      child: OutlinedButton(
        onPressed: enabled ? onPressed : null,
        style: OutlinedButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: foregroundColor,
          side: BorderSide(color: borderColor),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(IronRadii.input)),
          ),
          elevation: 0,
        ),
        child: isLoading
            ? SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  color: foregroundColor,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  if (leading != null) ...<Widget>[
                    leading!,
                    const SizedBox(width: 8),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: IronTypography.labelCompact.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: foregroundColor,
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

/// Circular icon button (`36x36` default) used in subviews, sheets, and +/- steppers.
class IronCircleIconButton extends StatelessWidget {
  const IronCircleIconButton({
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.size = 36,
    this.backgroundColor = IronColors.canvas,
    this.foregroundColor = IronColors.textPrimary,
    this.borderColor = IronColors.borderCard,
    super.key,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final double size;
  final Color backgroundColor;
  final Color foregroundColor;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    final button = Material(
      color: onPressed == null ? IronColors.dividerSubtle : backgroundColor,
      shape: CircleBorder(side: BorderSide(color: borderColor)),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(
            icon,
            size: size * 0.48,
            color: onPressed == null ? IronColors.textSubtle : foregroundColor,
          ),
        ),
      ),
    );
    if (tooltip != null) {
      return Tooltip(message: tooltip!, child: button);
    }
    return button;
  }
}

/// Soft red danger action button (`#FDF1F1` background, `#C93B3B` text/icon).
class IronDangerSoftButton extends StatelessWidget {
  const IronDangerSoftButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.height = 44,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: Material(
        color: IronColors.dangerBg,
        borderRadius: const BorderRadius.all(Radius.circular(14)),
        child: InkWell(
          borderRadius: const BorderRadius.all(Radius.circular(14)),
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                if (icon != null) ...<Widget>[
                  Icon(icon, size: 17, color: IronColors.danger),
                  const SizedBox(width: 7),
                ],
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: IronTypography.labelCompact.copyWith(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: IronColors.danger,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
