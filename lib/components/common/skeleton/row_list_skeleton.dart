import 'package:flutter/material.dart';

import '../../../stylesheet/app_spacing.dart';
import '../cards/surface_card.dart';
import 'skeleton.dart';
import 'skeleton_box.dart';

const int _kDefaultRows = 6;

/// Placeholder for settings-style lists inside one card: icon tile plus a
/// title line and a caption line per row (personal details, skills, ...).
class RowListSkeleton extends StatelessWidget {
  const RowListSkeleton({
    super.key,
    this.rows = _kDefaultRows,
    this.label = 'Loading',
    this.padding = const EdgeInsets.all(AppSpacing.gutter),
  });

  final int rows;
  final String label;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Skeleton(
      label: label,
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        padding: padding,
        child: SurfaceCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [for (var i = 0; i < rows; i++) const _Row()],
          ),
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 14),
      child: Row(
        children: [
          SkeletonBox(width: 40, height: 40, radius: 12),
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonBox(width: 110, height: 12),
                SizedBox(height: 8),
                SkeletonBox(height: 15),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
