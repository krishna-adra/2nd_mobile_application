import 'package:flutter/material.dart';

import '../../../stylesheet/app_spacing.dart';
import '../../common/cards/surface_card.dart';
import '../../common/skeleton/skeleton.dart';
import '../../common/skeleton/skeleton_box.dart';

/// Placeholder for the Me tab: the logo card, the details card with four rows
/// and the team card.
class EmployerProfileSkeleton extends StatelessWidget {
  const EmployerProfileSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Skeleton(
      label: 'Loading organisation',
      child: SingleChildScrollView(
        physics: NeverScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
          AppSpacing.gutter,
          AppSpacing.xxs,
          AppSpacing.gutter,
          0,
        ),
        child: Column(
          children: [
            SurfaceCard(
              padding: EdgeInsets.all(18),
              child: SizedBox(
                width: double.infinity,
                child: Column(
                  children: [
                    SkeletonBox(width: 96, height: 96, radius: 21),
                    SizedBox(height: AppSpacing.sm),
                    SkeletonBox(width: 150, height: 20),
                    SizedBox(height: AppSpacing.sm),
                    SkeletonBox(width: 90, height: 28, radius: 14),
                  ],
                ),
              ),
            ),
            SizedBox(height: AppSpacing.md),
            SurfaceCard(
              padding: EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _HeadingShape(),
                  SizedBox(height: AppSpacing.md),
                  _RowShape(),
                  SizedBox(height: AppSpacing.md),
                  _RowShape(),
                  SizedBox(height: AppSpacing.md),
                  _RowShape(),
                  SizedBox(height: AppSpacing.md),
                  _RowShape(),
                ],
              ),
            ),
            SizedBox(height: AppSpacing.md),
            SurfaceCard(
              padding: EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _HeadingShape(),
                  SizedBox(height: AppSpacing.md),
                  SkeletonBox(height: 15),
                  SizedBox(height: 8),
                  SkeletonBox(width: 120, height: 24, radius: 12),
                  SizedBox(height: AppSpacing.sm),
                  SkeletonBox(height: 52, radius: 12),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeadingShape extends StatelessWidget {
  const _HeadingShape();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        SkeletonBox(width: 40, height: 40, radius: 12),
        SizedBox(width: 10),
        SkeletonBox(width: 150, height: 18),
      ],
    );
  }
}

class _RowShape extends StatelessWidget {
  const _RowShape();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SkeletonBox(width: 100, height: 13),
        SizedBox(height: 8),
        SkeletonBox(width: 200, height: 15),
      ],
    );
  }
}
