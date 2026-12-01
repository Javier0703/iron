import 'package:flutter/material.dart';

import 'package:iron_mobile/core/theme/iron_theme.dart';

/// Canonical 4-tab bottom navigation bar for the Nutrition module:
/// `Perfil`, `Objetivos`, `Nutrición`, `Configuración`.
class IronNutritionBottomBar extends StatelessWidget {
  const IronNutritionBottomBar({
    required this.selectedIndex,
    required this.onSelected,
    super.key,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  static const List<_NavTabItem> _tabs = <_NavTabItem>[
    _NavTabItem(
      label: 'Perfil',
      icon: Icons.person_outline_rounded,
      activeIcon: Icons.person_rounded,
    ),
    _NavTabItem(
      label: 'Objetivos',
      icon: Icons.track_changes_outlined,
      activeIcon: Icons.track_changes_rounded,
    ),
    _NavTabItem(
      label: 'Nutrición',
      icon: Icons.restaurant_outlined,
      activeIcon: Icons.restaurant_rounded,
    ),
    _NavTabItem(
      label: 'Configuración',
      icon: Icons.tune_outlined,
      activeIcon: Icons.tune_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: IronColors.tabBarBg,
        border: Border(
          top: BorderSide(color: IronColors.tabBarBorder),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
          child: Row(
            children: List<Widget>.generate(_tabs.length, (int index) {
              final item = _tabs[index];
              final isActive = index == selectedIndex;
              return Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onSelected(index),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      AnimatedContainer(
                        duration: IronMotion.controlTransition,
                        curve: IronMotion.masterCurve,
                        width: 44,
                        height: 30,
                        decoration: BoxDecoration(
                          color: isActive
                              ? IronColors.hero
                              : IronColors.transparent,
                          borderRadius: IronRadii.pillBorder,
                        ),
                        child: Icon(
                          isActive ? item.activeIcon : item.icon,
                          size: 19,
                          color: isActive
                              ? IronColors.accentLime
                              : IronColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: IronTypography.tabBarLabel.copyWith(
                          fontWeight:
                              isActive ? FontWeight.w700 : FontWeight.w600,
                          color: isActive
                              ? IronColors.textPrimary
                              : IronColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

final class _NavTabItem {
  const _NavTabItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
}
