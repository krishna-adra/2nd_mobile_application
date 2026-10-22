import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import 'nav_item_parts.dart';

const double _kNavHeight = 72;
const double _kNavRadius = 24;
const double _kNavSideGap = 12;
const double _kNavBottomGap = 16;
const double _kNavPadding = 10;
const double _kPillRadius = 16;
const double _kItemWidth = 54;
const double _kMaxTextScale = 1.2;
const int _kActiveFlex = 5;
const int _kIdleFlex = 2;
const Duration _kSwitchDuration = Duration(milliseconds: 160);

const _navShadow = [
  BoxShadow(color: Color(0x2410202F), blurRadius: 32, offset: Offset(0, 12)),
];

/// One destination of [FloatingBottomNav].
typedef NavDestination = ({
  String label,
  IconData icon,
  IconData activeIcon,
  Key? key,
});

/// Floating 72px bottom bar: the active tab is an orange pill with its label
/// beside a filled icon, the others are an icon over a small label.
class FloatingBottomNav extends StatelessWidget {
  const FloatingBottomNav({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
    this.itemWidth = _kItemWidth,
  });

  final List<NavDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  /// Width of an inactive item; raise it for longer labels such as "Applicants".
  final double itemWidth;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: _kMaxTextScale,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            _kNavSideGap,
            0,
            _kNavSideGap,
            _kNavBottomGap + MediaQuery.paddingOf(context).bottom,
          ),
          child: Container(
            height: _kNavHeight,
            padding: const EdgeInsets.symmetric(horizontal: _kNavPadding),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(_kNavRadius),
              border: Border.all(color: AppColors.border),
              boxShadow: _navShadow,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (var i = 0; i < destinations.length; i++)
                  _NavItem(
                    destination: destinations[i],
                    isSelected: i == selectedIndex,
                    itemWidth: itemWidth,
                    onTap: () => onSelected(i),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One bar entry. Selection flips the layout at once; only the pill colour and
/// the content colour tween (a repaint, no per-frame layout).
class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.destination,
    required this.isSelected,
    required this.itemWidth,
    required this.onTap,
  });

  final NavDestination destination;
  final bool isSelected;
  final double itemWidth;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final label = destination.label;
    return Flexible(
      flex: isSelected ? _kActiveFlex : _kIdleFlex,
      child: Semantics(
        button: true,
        selected: isSelected,
        label: label,
        child: ExcludeSemantics(
          child: InkWell(
            key: destination.key,
            borderRadius: BorderRadius.circular(_kPillRadius),
            onTap: onTap,
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(end: isSelected ? 1 : 0),
              duration: _kSwitchDuration,
              curve: Curves.easeOut,
              builder: (_, t, _) {
                final pill = Color.lerp(AppColors.white, AppColors.action, t)!;
                final content = Color.lerp(
                  AppColors.subtle,
                  AppColors.white,
                  t,
                )!;
                return isSelected
                    ? NavActivePill(
                        destination: destination,
                        pill: pill,
                        content: content,
                      )
                    : NavIdleItem(
                        destination: destination,
                        width: itemWidth,
                        content: AppColors.subtle,
                      );
              },
            ),
          ),
        ),
      ),
    );
  }
}
