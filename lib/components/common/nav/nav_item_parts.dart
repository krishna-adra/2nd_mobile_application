import 'package:flutter/material.dart';

import '../../../stylesheet/app_text.dart';
import 'floating_bottom_nav.dart' show NavDestination;

const double _kPillHeight = 48;
const double _kPillRadius = 16;
const double _kActiveIcon = 22;
const double _kIdleIcon = 24;

class NavActivePill extends StatelessWidget {
  const NavActivePill({
    super.key,
    required this.destination,
    required this.pill,
    required this.content,
  });

  final NavDestination destination;
  final Color pill;
  final Color content;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Container(
        height: _kPillHeight,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: pill,
          borderRadius: BorderRadius.circular(_kPillRadius),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(destination.activeIcon, size: _kActiveIcon, color: content),
            const SizedBox(width: 8),
            Text(
              destination.label,
              style: AppText.labelLarge.copyWith(
                fontWeight: FontWeight.w800,
                color: content,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class NavIdleItem extends StatelessWidget {
  const NavIdleItem({
    super.key,
    required this.destination,
    required this.width,
    required this.content,
  });

  final NavDestination destination;
  final double width;
  final Color content;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: _kPillHeight,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(destination.icon, size: _kIdleIcon, color: content),
          const SizedBox(height: 3),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              destination.label,
              maxLines: 1,
              style: AppText.bodySmall.copyWith(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: content,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
