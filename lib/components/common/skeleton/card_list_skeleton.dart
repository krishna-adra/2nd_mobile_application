import 'package:flutter/material.dart';

import '../../../stylesheet/app_spacing.dart';
import '../cards/surface_card.dart';
import 'skeleton.dart';
import 'skeleton_box.dart';

const int _kDefaultCards = 4;

/// Placeholder for a vertical list of job-style cards: logo tile, title and
/// company lines, pill row, description lines and footer.
class CardListSkeleton extends StatelessWidget {
  const CardListSkeleton({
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
      child: ListView.separated(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.gutter,
          AppSpacing.md,
          AppSpacing.gutter,
          0,
        ),
        itemCount: count,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.cardGap),
        itemBuilder: (_, _) => const _JobCardShape(),
      ),
    );
  }
}

class _JobCardShape extends StatelessWidget {
  const _JobCardShape();

  @override
  Widget build(BuildContext context) {
    return const SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SkeletonBox(width: 48, height: 48, radius: 14),
              SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SkeletonBox(height: 16),
                    SizedBox(height: 8),
                    SkeletonBox(width: 120, height: 12),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 14),
          Row(
            children: [
              SkeletonBox(width: 76, height: 26, radius: 13),
              SizedBox(width: 6),
              SkeletonBox(width: 110, height: 26, radius: 13),
            ],
          ),
          SizedBox(height: 14),
          SkeletonBox(height: 12),
          SizedBox(height: 6),
          SkeletonBox(width: 220, height: 12),
          SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SkeletonBox(width: 90, height: 26, radius: 13),
              SkeletonBox(width: 100, height: 12),
            ],
          ),
        ],
      ),
    );
  }
}
