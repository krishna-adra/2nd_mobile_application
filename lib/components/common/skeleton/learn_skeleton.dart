import 'package:flutter/material.dart';

import '../../../stylesheet/app_spacing.dart';
import '../cards/surface_card.dart';
import 'skeleton.dart';
import 'skeleton_box.dart';

/// Placeholder for the Learn tab: spotlight card, page dots and a card of
/// listing rows (image, title, blurb, price).
class LearnSkeleton extends StatelessWidget {
  const LearnSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Skeleton(
      label: 'Loading learning',
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpacing.gutter),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SkeletonBox(height: 280, radius: 28),
            const SizedBox(height: AppSpacing.lg),
            const SkeletonBox(width: 190, height: 20),
            const SizedBox(height: AppSpacing.sm),
            SurfaceCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [for (var i = 0; i < 3; i++) const _ListingRow()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ListingRow extends StatelessWidget {
  const _ListingRow();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          SkeletonBox(width: 74, height: 74, radius: 16),
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonBox(height: 16),
                SizedBox(height: 8),
                SkeletonBox(width: 160, height: 12),
                SizedBox(height: 8),
                SkeletonBox(width: 60, height: 14),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
