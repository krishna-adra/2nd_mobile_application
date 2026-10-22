import 'package:flutter/material.dart';

import '../../../stylesheet/app_spacing.dart';
import '../cards/surface_card.dart';
import 'skeleton.dart';
import 'skeleton_box.dart';

/// Placeholder for the Home event and job strips: a heading bar and a row of
/// image cards, then a row of compact job cards.
class HomeStripsSkeleton extends StatelessWidget {
  const HomeStripsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Skeleton(
      label: 'Loading events and jobs',
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.gutter,
          AppSpacing.section,
          0,
          0,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SkeletonBox(width: 150, height: 20),
            SizedBox(height: 14),
            _EventCard(),
            SizedBox(height: AppSpacing.section),
            SkeletonBox(width: 120, height: 20),
            SizedBox(height: 14),
            _Strip(cardWidth: 220, child: _JobCard()),
          ],
        ),
      ),
    );
  }
}

class _Strip extends StatelessWidget {
  const _Strip({required this.cardWidth, required this.child});

  final double cardWidth;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const NeverScrollableScrollPhysics(),
      child: Row(
        children: [
          SizedBox(width: cardWidth, child: child),
          const SizedBox(width: AppSpacing.sm),
          SizedBox(width: cardWidth, child: child),
        ],
      ),
    );
  }
}

class _EventCard extends StatelessWidget {
  const _EventCard();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(right: AppSpacing.gutter),
      child: SkeletonBox(height: 320, radius: 22),
    );
  }
}

class _JobCard extends StatelessWidget {
  const _JobCard();

  @override
  Widget build(BuildContext context) {
    return const SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SkeletonBox(width: 44, height: 44, radius: 14),
          SizedBox(height: 12),
          SkeletonBox(height: 16),
          SizedBox(height: 8),
          SkeletonBox(width: 90, height: 12),
          SizedBox(height: 12),
          Row(
            children: [
              SkeletonBox(width: 70, height: 26, radius: 13),
              SizedBox(width: 6),
              SkeletonBox(width: 50, height: 26, radius: 13),
            ],
          ),
          SizedBox(height: 12),
          SkeletonBox(height: 40, radius: 12),
        ],
      ),
    );
  }
}
