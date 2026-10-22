import 'package:flutter/material.dart';

import '../../common/skeleton/skeleton.dart';
import '../../common/skeleton/skeleton_box.dart';

const double _kCardHeight = 64;
const double _kCardRadius = 16;

/// Placeholder for the two allowance cards while the Home tab loads.
class HomeSummarySkeleton extends StatelessWidget {
  const HomeSummarySkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Skeleton(
      label: 'Loading plan allowances',
      child: Row(
        children: [
          Expanded(
            child: SkeletonBox(height: _kCardHeight, radius: _kCardRadius),
          ),
          SizedBox(width: 10),
          Expanded(
            child: SkeletonBox(height: _kCardHeight, radius: _kCardRadius),
          ),
        ],
      ),
    );
  }
}
