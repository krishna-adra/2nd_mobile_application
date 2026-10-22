import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_spacing.dart';
import '../cards/surface_card.dart';
import 'skeleton.dart';
import 'skeleton_box.dart';

const double _kHeaderButton = 44;
const double _kLogo = 60;
const double _kActionHeight = 52;

/// Placeholder for the professional job detail (board App-JobDetail): orange
/// header block, description card, info grid, facts card, company card and the
/// bottom action bar. Same footprint as the loaded page so the swap does not jump.
class JobDetailSkeleton extends StatelessWidget {
  const JobDetailSkeleton({super.key, this.onBack});

  /// Back stays usable while loading.
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return Skeleton(
      label: 'Loading job details',
      child: Column(
        children: [
          _Header(onBack: onBack),
          const Expanded(
            child: SingleChildScrollView(
              physics: NeverScrollableScrollPhysics(),
              padding: EdgeInsets.all(AppSpacing.gutter),
              child: _Body(),
            ),
          ),
          const _ActionBar(),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({this.onBack});

  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.action,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.sm,
            AppSpacing.xs,
            AppSpacing.sm,
            AppSpacing.section,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: _kHeaderButton,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    tooltip: 'Back',
                    onPressed: onBack ?? () => Navigator.maybePop(context),
                    icon: const Icon(Icons.arrow_back, color: AppColors.white),
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.sm,
                  AppSpacing.xs,
                  AppSpacing.sm,
                  0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _OnAction(width: _kLogo, height: _kLogo, radius: 16),
                    SizedBox(height: 14),
                    _OnAction(width: 240, height: 24),
                    SizedBox(height: 10),
                    _OnAction(width: 180, height: 14),
                    SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        _OnAction(width: 96, height: 26, radius: 13),
                        SizedBox(width: AppSpacing.xs),
                        _OnAction(width: 110, height: 26, radius: 13),
                      ],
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

/// A translucent white shape for the orange header (the pulse colours are grey).
class _OnAction extends StatelessWidget {
  const _OnAction({required this.width, required this.height, this.radius = 8});

  final double width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.onActionSoft,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body();

  static const _gap = SizedBox(height: AppSpacing.sm);

  Widget _tile() => const SurfaceCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SkeletonBox(width: 36, height: 36, radius: 10),
        SizedBox(height: AppSpacing.sm),
        SkeletonBox(width: 70, height: 10),
        SizedBox(height: 6),
        SkeletonBox(width: 90, height: 14),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SkeletonBox(width: 140, height: 18),
              const SizedBox(height: AppSpacing.sm),
              for (var i = 0; i < 4; i++) ...[
                SkeletonBox(width: i == 3 ? 160 : null, height: 12),
                const SizedBox(height: AppSpacing.xs),
              ],
              const SkeletonBox(width: 80, height: 12),
            ],
          ),
        ),
        _gap,
        Row(
          children: [
            Expanded(child: _tile()),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: _tile()),
          ],
        ),
        _gap,
        Row(
          children: [
            Expanded(child: _tile()),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: _tile()),
          ],
        ),
        _gap,
        SurfaceCard(
          child: Column(
            children: [
              for (var i = 0; i < 3; i++)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: AppSpacing.xs),
                  child: Row(
                    children: [
                      SkeletonBox(width: 24, height: 24, radius: 12),
                      SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SkeletonBox(width: 90, height: 10),
                            SizedBox(height: 6),
                            SkeletonBox(width: 150, height: 14),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        _gap,
        const SurfaceCard(
          child: Row(
            children: [
              SkeletonBox(width: 44, height: 44, radius: 12),
              SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SkeletonBox(width: 130, height: 16),
                    SizedBox(height: 8),
                    SkeletonBox(height: 12),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ActionBar extends StatelessWidget {
  const _ActionBar();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.gutter,
            14,
            AppSpacing.gutter,
            AppSpacing.md,
          ),
          child: Row(
            children: [
              Flexible(
                child: SkeletonBox(
                  height: _kActionHeight,
                  radius: AppRadius.control,
                ),
              ),
              SizedBox(width: AppSpacing.sm),
              Expanded(
                flex: 2,
                child: SkeletonBox(
                  height: _kActionHeight,
                  radius: AppRadius.control,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
