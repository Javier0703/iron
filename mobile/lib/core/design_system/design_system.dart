import 'package:flutter/material.dart';

import 'package:iron_mobile/core/theme/iron_theme.dart';

export 'package:iron_mobile/core/design_system/widgets/iron_brand_logo.dart';
export 'package:iron_mobile/core/design_system/widgets/iron_buttons.dart';
export 'package:iron_mobile/core/design_system/widgets/iron_charts.dart';
export 'package:iron_mobile/core/design_system/widgets/iron_headers.dart';
export 'package:iron_mobile/core/design_system/widgets/iron_inputs.dart';
export 'package:iron_mobile/core/design_system/widgets/iron_nutrition_bottom_bar.dart';
export 'package:iron_mobile/core/design_system/widgets/iron_overlays.dart';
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
