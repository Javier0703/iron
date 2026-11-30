import 'package:flutter/material.dart';

import 'package:iron_mobile/core/theme/iron_theme.dart';

export 'package:iron_mobile/core/theme/iron_theme.dart';

/// Signature `#141B17` dark Hero Card container with subtle internal border.
class IronHeroCard extends StatelessWidget {
  const IronHeroCard({
    required this.child,
    this.padding = const EdgeInsets.all(IronSpacing.heroPadding),
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: IronColors.hero,
        borderRadius: IronRadii.heroBorder,
        border: Border.all(color: IronColors.heroBorderSubtle),
      ),
      child: Padding(
        padding: padding,
        child: child,
      ),
    );
  }
}

/// Signature `#D2F85E` Volt-Lime full-width CTA button.
class IronPrimaryCtaButton extends StatelessWidget {
  const IronPrimaryCtaButton({
    required this.label,
    required this.onPressed,
    this.trailingIcon,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? trailingIcon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: IronSpacing.ctaHeight,
      child: ElevatedButton(
        onPressed: onPressed,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Text(label),
            if (trailingIcon != null) ...<Widget>[
              const SizedBox(width: IronSpacing.sm),
              Icon(trailingIcon, size: 18, color: IronColors.hero),
            ],
          ],
        ),
      ),
    );
  }
}
