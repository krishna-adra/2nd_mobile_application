import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../common/cards/surface_card.dart';
import '../../common/skeleton/skeleton.dart';
import '../../common/skeleton/skeleton_box.dart';

const int _kCardCount = 2;
const double _kPostButtonHeight = 60;
const double _kStatHeight = 74;
const double _kActionHeight = 48;
const double _kGap = 14;

/// Placeholder for the "Post a job" button and the job cards (board
/// App-Emp-HomeLoading).
class HomeCardsSkeleton extends StatelessWidget {
  const HomeCardsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Skeleton(
      label: 'Loading job posts',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SkeletonBox(
            height: _kPostButtonHeight,
            radius: AppRadius.button,
          ),
          const SizedBox(height: _kGap),
          for (var i = 0; i < _kCardCount; i++) ...[
            if (i > 0) const SizedBox(height: _kGap),
            const _CardPlaceholder(),
          ],
        ],
      ),
    );
  }
}

class _CardPlaceholder extends StatelessWidget {
  const _CardPlaceholder();

  @override
  Widget build(BuildContext context) {
    return const SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SkeletonBox(width: 150, height: 26, radius: 13),
              SkeletonBox(width: 64, height: 26, radius: 13),
            ],
          ),
          SizedBox(height: _kGap),
          FractionallySizedBox(
            widthFactor: 0.75,
            child: SkeletonBox(height: 20),
          ),
          SizedBox(height: AppSpacing.xs),
          FractionallySizedBox(widthFactor: 0.5, child: SkeletonBox()),
          SizedBox(height: _kGap),
          Row(
            children: [
              Expanded(
                child: SkeletonBox(
                  height: _kStatHeight,
                  radius: AppRadius.control,
                ),
              ),
              SizedBox(width: AppSpacing.xs),
              Expanded(
                child: SkeletonBox(
                  height: _kStatHeight,
                  radius: AppRadius.control,
                ),
              ),
              SizedBox(width: AppSpacing.xs),
              Expanded(
                child: SkeletonBox(
                  height: _kStatHeight,
                  radius: AppRadius.control,
                ),
              ),
              SizedBox(width: AppSpacing.xs),
              Expanded(
                child: SkeletonBox(
                  height: _kStatHeight,
                  radius: AppRadius.control,
                ),
              ),
            ],
          ),
          SizedBox(height: _kGap),
          DecoratedBox(
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: Padding(
              padding: EdgeInsets.only(top: _kGap),
              child: Row(
                children: [
                  Expanded(
                    flex: 5,
                    child: SkeletonBox(
                      height: _kActionHeight,
                      radius: AppRadius.button,
                    ),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    flex: 6,
                    child: SkeletonBox(
                      height: _kActionHeight,
                      radius: AppRadius.button,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
