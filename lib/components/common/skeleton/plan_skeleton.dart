import 'package:flutter/material.dart';

import '../../../stylesheet/app_spacing.dart';
import 'skeleton.dart';
import 'skeleton_box.dart';

/// Placeholder for the pricing page: segmented plan switch and a tall plan
/// card with feature lines.
class PlanSkeleton extends StatelessWidget {
  const PlanSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Skeleton(
      label: 'Loading plans',
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpacing.gutter),
        child: Column(
          children: [
            const SkeletonBox(height: 48, radius: 16),
            const SizedBox(height: AppSpacing.md),
            const SkeletonBox(height: 360, radius: 28),
            const SizedBox(height: AppSpacing.md),
            for (var i = 0; i < 3; i++) ...[
              const SkeletonBox(height: 14),
              const SizedBox(height: AppSpacing.xs),
            ],
          ],
        ),
      ),
    );
  }
}
