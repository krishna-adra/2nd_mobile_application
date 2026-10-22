import 'package:flutter/material.dart';

import '../../../stylesheet/app_spacing.dart';
import '../../common/cards/surface_card.dart';
import '../../common/skeleton/skeleton.dart';
import '../../common/skeleton/skeleton_box.dart';

const int _kCards = 2;
const double _kHeroHeight = 160;
const double _kCardPadding = 18;
const double _kButtonHeight = 52;
const double _kButtonWidth = 150;
const double _kButtonRadius = 12;

/// Placeholder for the Agents tab: illustration band, status pill, title,
/// two lines of copy and the action button, like [AgentCard].
class AgentsTabSkeleton extends StatelessWidget {
  const AgentsTabSkeleton({super.key});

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
              SkeletonBox(height: _kHeroHeight, radius: 0),
              Padding(
                padding: EdgeInsets.all(_kCardPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SkeletonBox(width: 60, height: 26, radius: 13),
                    SizedBox(height: AppSpacing.sm),
                    SkeletonBox(width: 150, height: 20),
                    SizedBox(height: 10),
                    SkeletonBox(height: 12),
                    SizedBox(height: 6),
                    SkeletonBox(width: 230, height: 12),
                    SizedBox(height: AppSpacing.sm),
                    SkeletonBox(
                      width: _kButtonWidth,
                      height: _kButtonHeight,
                      radius: _kButtonRadius,
                    ),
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
