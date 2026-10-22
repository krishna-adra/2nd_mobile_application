import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_shadows.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../common/skeleton/skeleton.dart';
import '../../common/skeleton/skeleton_box.dart';

const int _kPlaceholderCount = 3;

/// Placeholder cards that match [PostListingCard] while a list loads.
class PostListingSkeleton extends StatelessWidget {
  const PostListingSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Skeleton(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
        child: Column(
          children: [
            for (var i = 0; i < _kPlaceholderCount; i++) ...[
              if (i > 0) const SizedBox(height: AppSpacing.sm),
              const _Card(),
            ],
          ],
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: AppRadius.cardRadius,
        boxShadow: AppShadows.card,
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SkeletonBox(width: 44, height: 44, radius: 14),
              SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SkeletonBox(width: 170, height: 16),
                    SizedBox(height: 8),
                    SkeletonBox(width: 120, height: 12),
                  ],
                ),
              ),
              SkeletonBox.circle(size: 24),
            ],
          ),
          SizedBox(height: AppSpacing.sm),
          SkeletonBox(height: 6, radius: 3),
        ],
      ),
    );
  }
}
