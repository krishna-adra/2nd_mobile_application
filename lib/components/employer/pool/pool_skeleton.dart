import 'package:flutter/material.dart';

import '../../../stylesheet/app_spacing.dart';
import '../../common/cards/surface_card.dart';
import '../../common/skeleton/skeleton.dart';
import '../../common/skeleton/skeleton_box.dart';

const int _kDefaultCards = 3;

/// Placeholder for the pool list (board App-Emp-PoolLoading): the result line
/// and cards shaped like [PoolCard] (avatar, role lines, pills, about text,
/// skills, id row and two buttons).
class PoolSkeleton extends StatelessWidget {
  const PoolSkeleton({super.key, this.count = _kDefaultCards});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Skeleton(
      label: 'Loading profiles',
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SkeletonBox(width: 170, height: 16),
            const SizedBox(height: AppSpacing.sm),
            for (var i = 0; i < count; i++) ...[
              if (i > 0) const SizedBox(height: AppSpacing.sm),
              const _CardShape(),
            ],
          ],
        ),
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SkeletonBox(width: 52, height: 52, radius: 16),
              SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SkeletonBox(height: 16),
                    SizedBox(height: 8),
                    SkeletonBox(width: 130, height: 13),
                    SizedBox(height: 8),
                    SkeletonBox(width: 180, height: 12),
                  ],
                ),
              ),
              SizedBox(width: AppSpacing.xs),
              SkeletonBox.circle(size: 28),
            ],
          ),
          SizedBox(height: 14),
          Row(
            children: [
              SkeletonBox(width: 84, height: 26, radius: 13),
              SizedBox(width: 6),
              SkeletonBox(width: 130, height: 26, radius: 13),
            ],
          ),
          SizedBox(height: 14),
          SkeletonBox(height: 12),
          SizedBox(height: 6),
          SkeletonBox(height: 12),
          SizedBox(height: 6),
          SkeletonBox(width: 220, height: 12),
          SizedBox(height: 14),
          Row(
            children: [
              SkeletonBox(width: 84, height: 30, radius: 8),
              SizedBox(width: 6),
              SkeletonBox(width: 64, height: 30, radius: 8),
              SizedBox(width: 6),
              SkeletonBox(width: 76, height: 30, radius: 8),
            ],
          ),
          SizedBox(height: 14),
          SkeletonBox(height: 12),
          SizedBox(height: 14),
          Row(
            children: [
              Expanded(child: SkeletonBox(height: 46, radius: 12)),
              SizedBox(width: 10),
              Expanded(child: SkeletonBox(height: 46, radius: 12)),
            ],
          ),
        ],
      ),
    );
  }
}
