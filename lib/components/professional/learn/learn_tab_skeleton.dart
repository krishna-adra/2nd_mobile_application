import 'package:flutter/material.dart';

import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../common/skeleton/skeleton.dart';
import '../../common/skeleton/skeleton_box.dart';

const double _kHeroHeight = 300;
const double _kHeroRadius = 24;
const double _kCardHeight = 156;
const double _kFormatHeight = 76;

/// Placeholder for the Learn tab: spotlight card, a section header with two
/// listing cards, and the format rows, laid out like the loaded screen.
class LearnTabSkeleton extends StatelessWidget {
  const LearnTabSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Skeleton(
      label: 'Loading learning',
      child: SingleChildScrollView(
        physics: NeverScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
          AppSpacing.gutter,
          AppSpacing.gutter,
          AppSpacing.gutter,
          AppSpacing.lg,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SkeletonBox(height: _kHeroHeight, radius: _kHeroRadius),
            SizedBox(height: AppSpacing.section),
            _SectionHeader(),
            SizedBox(height: AppSpacing.sm),
            SkeletonBox(height: _kCardHeight, radius: AppRadius.card),
            SizedBox(height: AppSpacing.cardGap),
            SkeletonBox(height: _kCardHeight, radius: AppRadius.card),
            SizedBox(height: AppSpacing.section),
            SkeletonBox(height: _kFormatHeight, radius: AppRadius.card),
            SizedBox(height: AppSpacing.sm),
            SkeletonBox(height: _kFormatHeight, radius: AppRadius.card),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        SkeletonBox(width: 32, height: 32, radius: 10),
        SizedBox(width: 10),
        SkeletonBox(width: 170, height: 20),
      ],
    );
  }
}
