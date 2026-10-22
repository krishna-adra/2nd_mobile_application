import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_shadows.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../common/skeleton/skeleton.dart';
import '../../common/skeleton/skeleton_box.dart';

const int _kFieldCount = 4;

/// Placeholder for a wizard page while the options, the plan details or a
/// job to edit load: the title block and a white card of label-and-box rows.
class PostFormSkeleton extends StatelessWidget {
  const PostFormSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Skeleton(
      label: 'Loading job form',
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.gutter,
          AppSpacing.lg,
          AppSpacing.gutter,
          0,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SkeletonBox(width: 220, height: 30),
            const SizedBox(height: 12),
            const SkeletonBox(height: 14),
            const SizedBox(height: AppSpacing.lg),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: AppRadius.cardRadius,
                boxShadow: AppShadows.card,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < _kFieldCount; i++) ...[
                    const SkeletonBox(width: 110, height: 14),
                    const SizedBox(height: 8),
                    const SkeletonBox(height: 52, radius: AppRadius.field),
                    const SizedBox(height: 18),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
