import 'package:flutter/material.dart';

import '../../../stylesheet/app_spacing.dart';
import '../cards/surface_card.dart';
import 'skeleton.dart';
import 'skeleton_box.dart';

/// Placeholder for detail pages (job, event): header card with logo, title
/// and pills, an info grid card and paragraph lines.
class DetailSkeleton extends StatelessWidget {
  const DetailSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Skeleton(
      label: 'Loading details',
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpacing.gutter),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      SkeletonBox(width: 56, height: 56, radius: 16),
                      SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SkeletonBox(height: 18),
                            SizedBox(height: 8),
                            SkeletonBox(width: 120, height: 12),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      SkeletonBox(width: 80, height: 26, radius: 13),
                      SizedBox(width: 6),
                      SkeletonBox(width: 100, height: 26, radius: 13),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.cardGap),
            SurfaceCard(
              child: Column(
                children: [
                  for (var i = 0; i < 3; i++)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        children: [
                          SkeletonBox(width: 36, height: 36, radius: 10),
                          SizedBox(width: 12),
                          Expanded(child: SkeletonBox(height: 14)),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            const SkeletonBox(width: 140, height: 18),
            const SizedBox(height: AppSpacing.sm),
            for (var i = 0; i < 5; i++) ...[
              SkeletonBox(width: i == 4 ? 180 : null, height: 12),
              const SizedBox(height: 8),
            ],
          ],
        ),
      ),
    );
  }
}
