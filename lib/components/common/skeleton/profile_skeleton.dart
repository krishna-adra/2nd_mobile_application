import 'package:flutter/material.dart';

import '../../../stylesheet/app_spacing.dart';
import '../cards/surface_card.dart';
import 'row_list_skeleton.dart';
import 'skeleton.dart';
import 'skeleton_box.dart';

/// Placeholder for the Profile tab: header card (avatar, name, progress),
/// resume card and the details list.
class ProfileSkeleton extends StatelessWidget {
  const ProfileSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Skeleton(
      label: 'Loading profile',
      child: SingleChildScrollView(
        physics: NeverScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
          AppSpacing.gutter,
          AppSpacing.xs,
          AppSpacing.gutter,
          0,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SurfaceCard(
              padding: EdgeInsets.zero,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SkeletonBox(height: 96, radius: 0),
                  Padding(
                    padding: EdgeInsets.all(AppSpacing.gutter),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SkeletonBox(width: 150, height: 22),
                        SizedBox(height: 8),
                        SkeletonBox(width: 200, height: 14),
                        SizedBox(height: 10),
                        SkeletonBox(width: 90, height: 26, radius: 13),
                        SizedBox(height: AppSpacing.md),
                        SkeletonBox(height: 40),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: AppSpacing.sm),
            SurfaceCard(
              padding: EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SkeletonBox(width: 130, height: 16),
                  SizedBox(height: 10),
                  SkeletonBox(height: 8, radius: 4),
                  SizedBox(height: 10),
                  SkeletonBox(height: 13),
                ],
              ),
            ),
            SizedBox(height: AppSpacing.sm),
            SurfaceCard(
              child: Row(
                children: [
                  SkeletonBox(width: 40, height: 40, radius: 12),
                  SizedBox(width: 14),
                  Expanded(child: SkeletonBox(height: 14)),
                  SizedBox(width: 14),
                  SkeletonBox.circle(size: 36),
                ],
              ),
            ),
            SizedBox(height: AppSpacing.section),
            SkeletonBox(width: 110, height: 18),
            SizedBox(height: AppSpacing.sm),
            SizedBox(
              height: 420,
              child: RowListSkeleton(rows: 5, padding: EdgeInsets.zero),
            ),
          ],
        ),
      ),
    );
  }
}
