import 'package:flutter/material.dart';

import '../../../stylesheet/app_spacing.dart';
import '../../common/cards/surface_card.dart';
import '../../common/skeleton/skeleton.dart';
import '../../common/skeleton/skeleton_box.dart';

/// Placeholder for the applicant page: the header card and two sections.
class ApplicantDetailSkeleton extends StatelessWidget {
  const ApplicantDetailSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Skeleton(
      label: 'Loading applicant',
      child: Column(
        children: [
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    SkeletonBox(width: 64, height: 64, radius: 20),
                    SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SkeletonBox(width: 150, height: 20),
                          SizedBox(height: 8),
                          SkeletonBox(width: 110, height: 14),
                          SizedBox(height: 10),
                          SkeletonBox(width: 90, height: 26, radius: 13),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: AppSpacing.md),
                SkeletonBox(height: 14),
                SizedBox(height: 14),
                SkeletonBox(width: 120, height: 14),
                SizedBox(height: 14),
                SkeletonBox(width: 160, height: 14),
                SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(child: SkeletonBox(height: 44, radius: 12)),
                    SizedBox(width: 8),
                    Expanded(child: SkeletonBox(height: 44, radius: 12)),
                    SizedBox(width: 8),
                    Expanded(child: SkeletonBox(height: 44, radius: 12)),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(height: AppSpacing.cardGap),
          _SectionShape(),
          SizedBox(height: AppSpacing.cardGap),
          _SectionShape(),
        ],
      ),
    );
  }
}

class _SectionShape extends StatelessWidget {
  const _SectionShape();

  @override
  Widget build(BuildContext context) {
    return const SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SkeletonBox(width: 36, height: 36, radius: 10),
              SizedBox(width: 12),
              SkeletonBox(width: 110, height: 18),
            ],
          ),
          SizedBox(height: AppSpacing.md),
          SkeletonBox(height: 14),
          SizedBox(height: 8),
          SkeletonBox(height: 14),
          SizedBox(height: 8),
          SkeletonBox(width: 200, height: 14),
        ],
      ),
    );
  }
}
