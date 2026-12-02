import 'package:flutter/material.dart';
import 'package:iron_mobile/core/design_system/design_system.dart';

/// Shared IRON subview top navigation bar matching `.subview-topbar` in `nutricion.html`
/// and `configuracion.html`: square-rounded back button, title + subtitle, optional `+` CTA.
class NutritionSubviewTopbar extends StatelessWidget {
  const NutritionSubviewTopbar({
    required this.title,
    required this.subtitle,
    required this.onBack,
    this.trailingAction,
    super.key,
  });

  final String title;
  final String subtitle;
  final VoidCallback onBack;
  final Widget? trailingAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Material(
          color: IronColors.card,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(14)),
            side: BorderSide(color: IronColors.borderCard),
          ),
          child: InkWell(
            key: const Key('subview_back_btn'),
            borderRadius: const BorderRadius.all(Radius.circular(14)),
            onTap: onBack,
            child: const Tooltip(
              message: 'Volver',
              child: SizedBox(
                width: 40,
                height: 40,
                child: Icon(
                  Icons.arrow_back_rounded,
                  size: 19,
                  color: IronColors.textPrimary,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: IronTypography.heroCardTitle.copyWith(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: IronColors.textPrimary,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: IronTypography.bodySecondary.tabular.copyWith(
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
        if (trailingAction != null) ...<Widget>[
          const SizedBox(width: 10),
          trailingAction!,
        ],
      ],
    );
  }
}

/// Lime `+` square-rounded icon button used in `FoodPicker`, `MyFoods`, and `MyRecipes`.
class NutritionLimePlusButton extends StatelessWidget {
  const NutritionLimePlusButton({
    required this.tooltip,
    required this.onTap,
    super.key,
  });

  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: IronColors.accentLime,
      borderRadius: const BorderRadius.all(Radius.circular(14)),
      child: InkWell(
        borderRadius: const BorderRadius.all(Radius.circular(14)),
        onTap: onTap,
        child: Tooltip(
          message: tooltip,
          child: const SizedBox(
            width: 40,
            height: 40,
            child: Icon(
              Icons.add_rounded,
              size: 22,
              color: IronColors.hero,
            ),
          ),
        ),
      ),
    );
  }
}
