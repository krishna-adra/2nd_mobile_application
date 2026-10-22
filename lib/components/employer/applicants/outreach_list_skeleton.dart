import 'package:flutter/material.dart';

import '../../../stylesheet/app_spacing.dart';
import '../../common/cards/surface_card.dart';
import '../../common/skeleton/skeleton.dart';
import '../../common/skeleton/skeleton_box.dart';

const int _kDefaultCards = 3;

/// Placeholder for the Invited and Best fit lists: cards with a header line,
/// text lines and a footer row.
class OutreachListSkeleton extends StatelessWidget {
  const OutreachListSkeleton({
    super.key,
    this.count = _kDefaultCards,
    this.label = 'Loading',
  });

  final int count;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Skeleton(
      label: label,
      child: Column(
        children: [
          for (var i = 0; i < count; i++) ...[
            const _CardShape(),
            if (i < count - 1) const SizedBox(height: AppSpacing.cardGap),
          ],
        ],
      ),
    );
  }
}

class _CardShape extends StatelessWidget {
  const _CardShape();

  @override
  Widget build(BuildContext context) {
    return const SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SkeletonBox(width: 28, height: 28, radius: 14),
              SizedBox(width: 10),
              SkeletonBox(width: 130, height: 14),
              Spacer(),
              SkeletonBox(width: 80, height: 26, radius: 13),
            ],
          ),
          SizedBox(height: AppSpacing.md),
          SkeletonBox(width: 190, height: 16),
          SizedBox(height: 8),
          SkeletonBox(width: 150, height: 12),
          SizedBox(height: AppSpacing.sm),
          SkeletonBox(height: 12),
          SizedBox(height: 6),
          SkeletonBox(width: 220, height: 12),
          SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(child: SkeletonBox(height: 44, radius: 12)),
              SizedBox(width: 10),
              Expanded(child: SkeletonBox(height: 44, radius: 12)),
            ],
          ),
        ],
      ),
    );
  }
}
