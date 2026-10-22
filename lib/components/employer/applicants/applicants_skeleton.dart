import 'package:flutter/material.dart';

import '../../../stylesheet/app_spacing.dart';
import '../../common/cards/surface_card.dart';
import '../../common/skeleton/skeleton.dart';
import '../../common/skeleton/skeleton_box.dart';

const int _kDefaultCards = 3;

/// Placeholder for the applicants list: a count line and cards shaped like
/// [ApplicantCard] (avatar, name lines, status pill, two action buttons).
class ApplicantsSkeleton extends StatelessWidget {
  const ApplicantsSkeleton({super.key, this.count = _kDefaultCards});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Skeleton(
      label: 'Loading applicants',
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SkeletonBox(width: 150, height: 16),
                SkeletonBox(width: 56, height: 16),
              ],
            ),
          ),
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
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SkeletonBox(width: 48, height: 48, radius: 14),
              SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SkeletonBox(width: 120, height: 16),
                    SizedBox(height: 8),
                    SkeletonBox(width: 150, height: 12),
                    SizedBox(height: 8),
                    SkeletonBox(width: 80, height: 12),
                  ],
                ),
              ),
              SizedBox(width: AppSpacing.xs),
              SkeletonBox(width: 84, height: 26, radius: 13),
            ],
          ),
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
