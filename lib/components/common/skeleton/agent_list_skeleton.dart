import 'package:flutter/material.dart';

import '../../../stylesheet/app_spacing.dart';
import '../cards/surface_card.dart';
import 'skeleton.dart';
import 'skeleton_box.dart';

const int _kCards = 2;

/// Placeholder for the Agents list: illustration, status chip, title, blurb
/// and action button per card.
class AgentListSkeleton extends StatelessWidget {
  const AgentListSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Skeleton(
      label: 'Loading agents',
      child: ListView.separated(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.gutter,
          AppSpacing.xs,
          AppSpacing.gutter,
          0,
        ),
        itemCount: _kCards,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
        itemBuilder: (_, _) => const SurfaceCard(
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SkeletonBox(height: 170, radius: 0),
              Padding(
                padding: EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SkeletonBox(width: 60, height: 26, radius: 13),
                    SizedBox(height: AppSpacing.sm),
                    SkeletonBox(width: 150, height: 20),
                    SizedBox(height: AppSpacing.xs),
                    SkeletonBox(height: 12),
                    SizedBox(height: 6),
                    SkeletonBox(width: 230, height: 12),
                    SizedBox(height: AppSpacing.md),
                    SkeletonBox(width: 170, height: 48, radius: 24),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
