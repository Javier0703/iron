import 'package:flutter/material.dart';

import 'package:iron_mobile/core/design_system/widgets/iron_brand_logo.dart';
import 'package:iron_mobile/core/theme/iron_theme.dart';

/// Module header pairing the `← IRON` black pill on the left with a module context badge on the right.
class IronModuleHeader extends StatelessWidget {
  const IronModuleHeader({
    required this.moduleLabel,
    required this.onBackToHub,
    super.key,
  });

  final String moduleLabel;
  final VoidCallback onBackToHub;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        IronBrandPill(
          showBackArrow: true,
          onTap: onBackToHub,
          semanticLabel: 'Volver al Hub de IRON',
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            color: IronColors.card,
            borderRadius: IronRadii.pillBorder,
            border: Border.all(color: IronColors.borderCard),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Text(
              moduleLabel,
              style: IronTypography.labelCompact,
            ),
          ),
        ),
      ],
    );
  }
}

/// Topbar used by detail subviews (`Evolución de peso`, etc.).
class IronSubviewTopbar extends StatelessWidget {
  const IronSubviewTopbar({
    required this.title,
    required this.onBack,
    this.subtitle,
    this.trailing,
    super.key,
  });

  final String title;
  final String? subtitle;
  final VoidCallback onBack;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Material(
          color: IronColors.card,
          shape: const CircleBorder(
            side: BorderSide(color: IronColors.borderCard),
          ),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onBack,
            child: const SizedBox(
              width: 40,
              height: 40,
              child: Icon(
                Icons.arrow_back_rounded,
                size: 18,
                color: IronColors.textPrimary,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(title, style: IronTypography.sectionTitle),
              if (subtitle != null) ...<Widget>[
                const SizedBox(height: 1),
                Text(subtitle!, style: IronTypography.bodySecondary.tabular),
              ],
            ],
          ),
        ),
        ?trailing,
      ],
    );
  }
}

/// Standard `screenTitle` header with optional metadata or status pill on the right.
class IronScreenHeader extends StatelessWidget {
  const IronScreenHeader({
    required this.title,
    this.metaText,
    this.trailing,
    super.key,
  });

  final String title;
  final String? metaText;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        Expanded(
          child: Text(title, style: IronTypography.screenTitle),
        ),
        if (trailing != null)
          trailing!
        else if (metaText != null)
          Text(
            metaText!,
            style: IronTypography.bodySecondary.copyWith(fontSize: 12.5).tabular,
          ),
      ],
    );
  }
}
