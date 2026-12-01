import 'package:flutter/material.dart';

import 'package:iron_mobile/core/theme/iron_theme.dart';

/// White surface card matching IRON's `20px` radius, `1px borderCard`, and subtle shadow.
class IronSurfaceCard extends StatelessWidget {
  const IronSurfaceCard({
    required this.child,
    this.padding = const EdgeInsets.all(IronSpacing.cardPadding),
    this.borderColor = IronColors.borderCard,
    this.backgroundColor = IronColors.card,
    this.radius = IronRadii.card,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color borderColor;
  final Color backgroundColor;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(radius)),
      side: BorderSide(color: borderColor),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.all(Radius.circular(radius)),
        boxShadow: IronShadows.cardSubtle,
      ),
      child: Material(
        color: backgroundColor,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: padding,
          child: child,
        ),
      ),
    );
  }
}

/// IRON styled form field with label row, optional right action/status badge,
/// optional clear/visibility icons, and inline error message.
class IronTextField extends StatelessWidget {
  const IronTextField({
    required this.label,
    required this.controller,
    this.placeholder,
    this.errorText,
    this.labelTrailing,
    this.prefixIcon,
    this.prefixText,
    this.suffixWidget,
    this.obscureText = false,
    this.showClearButton = false,
    this.onClear,
    this.keyboardType,
    this.textInputAction,
    this.onChanged,
    this.onSubmitted,
    this.maxLines = 1,
    this.tabular = false,
    this.autofillHints,
    this.focusNode,
    super.key,
  });

  final String label;
  final TextEditingController controller;
  final String? placeholder;
  final String? errorText;
  final Widget? labelTrailing;
  final IconData? prefixIcon;
  final String? prefixText;
  final Widget? suffixWidget;
  final bool obscureText;
  final bool showClearButton;
  final VoidCallback? onClear;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final int maxLines;
  final bool tabular;
  final Iterable<String>? autofillHints;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final hasError = errorText != null && errorText!.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Flexible(
              flex: 2,
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: IronTypography.labelCompact.copyWith(
                  color: IronColors.textPrimary,
                ),
              ),
            ),
            if (labelTrailing != null) ...<Widget>[
              const SizedBox(width: 8),
              Flexible(
                flex: 3,
                child: labelTrailing!,
              ),
            ],
          ],
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          focusNode: focusNode,
          obscureText: obscureText,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          onChanged: onChanged,
          onSubmitted: onSubmitted,
          maxLines: maxLines,
          autofillHints: autofillHints,
          style: tabular
              ? IronTypography.bodyInput.tabular
              : IronTypography.bodyInput,
          decoration: InputDecoration(
            hintText: placeholder,
            prefixText: prefixText,
            prefixStyle: IronTypography.bodyInput.copyWith(
              color: IronColors.textSecondary,
              fontWeight: FontWeight.w700,
            ),
            prefixIcon: prefixIcon != null
                ? Icon(
                    prefixIcon,
                    size: 17,
                    color: hasError
                        ? IronColors.formError
                        : IronColors.textSubtle,
                  )
                : null,
            suffixIcon: _buildSuffix(),
            filled: true,
            fillColor: hasError ? IronColors.dangerBg : IronColors.card,
            enabledBorder: OutlineInputBorder(
              borderRadius: IronRadii.inputBorder,
              borderSide: BorderSide(
                color: hasError ? IronColors.formError : IronColors.borderInput,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: IronRadii.inputBorder,
              borderSide: BorderSide(
                color: hasError ? IronColors.formError : IronColors.hero,
                width: 1.5,
              ),
            ),
          ),
        ),
        if (hasError) ...<Widget>[
          const SizedBox(height: 5),
          Text(
            errorText!,
            style: IronTypography.labelCompact.copyWith(
              fontSize: 11.5,
              color: IronColors.formError,
            ),
          ),
        ],
      ],
    );
  }

  Widget? _buildSuffix() {
    if (suffixWidget == null && !showClearButton) {
      return null;
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (showClearButton)
          IconButton(
            tooltip: 'Limpiar',
            onPressed: onClear,
            icon: const Icon(
              Icons.close_rounded,
              size: 16,
              color: IronColors.textSecondary,
            ),
          ),
        ?suffixWidget,
      ],
    );
  }
}

/// Option descriptor for [IronSegmentedControl].
final class IronSegmentOption<T> {
  const IronSegmentOption({
    required this.value,
    required this.label,
  });

  final T value;
  final String label;
}

/// Segmented control supporting light (`#F6F7F4` track, `#141B17` active + lime text)
/// and dark (`isDark: true`, `#222B26` track, `#D2F85E` active + `#141B17` text) variants.
class IronSegmentedControl<T> extends StatelessWidget {
  const IronSegmentedControl({
    required this.options,
    required this.selected,
    required this.onChanged,
    this.isDark = false,
    this.isFullWidth = false,
    this.tabular = false,
    super.key,
  });

  final List<IronSegmentOption<T>> options;
  final T selected;
  final ValueChanged<T> onChanged;
  final bool isDark;
  final bool isFullWidth;
  final bool tabular;

  @override
  Widget build(BuildContext context) {
    final trackColor = isDark ? IronColors.heroSub : IronColors.canvas;
    final borderColor =
        isDark ? IronColors.heroWhiteBorder : IronColors.borderCard;

    final items = options.map((IronSegmentOption<T> opt) {
      final active = opt.value == selected;
      final activeBg = isDark ? IronColors.accentLime : IronColors.hero;
      final activeFg = isDark ? IronColors.hero : IronColors.accentLime;
      final inactiveFg =
          isDark ? IronColors.textDarkMuted : IronColors.textSecondary;

      final button = GestureDetector(
        onTap: () => onChanged(opt.value),
        child: AnimatedContainer(
          duration: IronMotion.controlTransition,
          curve: IronMotion.masterCurve,
          padding: EdgeInsets.symmetric(
            horizontal: isFullWidth ? 8 : 11,
            vertical: isDark ? 6 : 7,
          ),
          decoration: BoxDecoration(
            color: active ? activeBg : IronColors.transparent,
            borderRadius: BorderRadius.all(
              Radius.circular(isDark ? 999 : 9),
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            opt.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: (tabular
                    ? IronTypography.labelCompact.tabular
                    : IronTypography.labelCompact)
                .copyWith(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: active ? activeFg : inactiveFg,
            ),
          ),
        ),
      );

      return isFullWidth ? Expanded(child: button) : button;
    }).toList(growable: false);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: trackColor,
        borderRadius: BorderRadius.all(Radius.circular(isDark ? 999 : 12)),
        border: Border.all(color: borderColor),
      ),
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: Row(
          mainAxisSize: isFullWidth ? MainAxisSize.max : MainAxisSize.min,
          children: items,
        ),
      ),
    );
  }
}

/// Custom IRON animated switch matching `#141B17` track + `#D2F85E` knob when active.
class IronSwitch extends StatelessWidget {
  const IronSwitch({
    required this.value,
    required this.onChanged,
    this.semanticLabel,
    super.key,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      toggled: value,
      label: semanticLabel,
      child: GestureDetector(
        onTap: () => onChanged(!value),
        child: AnimatedContainer(
          duration: IronMotion.controlTransition,
          curve: IronMotion.masterCurve,
          width: 46,
          height: 26,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: value ? IronColors.hero : IronColors.switchTrackOff,
            borderRadius: IronRadii.pillBorder,
          ),
          child: AnimatedAlign(
            duration: IronMotion.controlTransition,
            curve: IronMotion.masterCurve,
            alignment: value ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: value ? IronColors.accentLime : IronColors.card,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
