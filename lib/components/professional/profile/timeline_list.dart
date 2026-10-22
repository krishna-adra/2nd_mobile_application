import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';

const double _kRailLeft = 9;
const double _kRailWidth = 2;
const double _kRailTop = 32;
const double _kRailBottom = 56;

/// Vertical stack of [TimelineEntry] cards joined by a thin rail.
class TimelineList extends StatelessWidget {
  const TimelineList({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned(
          left: _kRailLeft,
          top: _kRailTop,
          bottom: _kRailBottom,
          width: _kRailWidth,
          child: ColoredBox(color: AppColors.borderStrong),
        ),
        Column(
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) const SizedBox(height: AppSpacing.sm),
              children[i],
            ],
          ],
        ),
      ],
    );
  }
}
