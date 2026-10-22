import 'package:flutter/material.dart';

import '../../../stylesheet/app_spacing.dart';
import '../cards/surface_card.dart';
import 'skeleton.dart';
import 'skeleton_box.dart';

const double _kCardPadding = 18;
const double _kRingSize = 64;
const double _kButtonHeight = 46;

/// Placeholder for the Home profile-completion card while the profile
/// percentage is still loading, so "Finish your profile" never flashes.
class ProfileCardSkeleton extends StatelessWidget {
  const ProfileCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Skeleton(
      label: 'Loading your profile',
      child: SurfaceCard(
        padding: EdgeInsets.all(_kCardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                SkeletonBox(
                  width: _kRingSize,
                  height: _kRingSize,
                  radius: _kRingSize / 2,
                ),
                SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SkeletonBox(width: 160, height: 16),
                      SizedBox(height: AppSpacing.xs),
                      SkeletonBox(height: 12),
                      SizedBox(height: 6),
                      SkeletonBox(width: 120, height: 12),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: AppSpacing.md),
            SkeletonBox(height: _kButtonHeight, radius: 12),
          ],
        ),
      ),
    );
  }
}
