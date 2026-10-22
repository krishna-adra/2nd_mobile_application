import 'package:flutter/material.dart';

import '../../../stylesheet/app_spacing.dart';
import '../../common/cards/surface_card.dart';
import '../../common/skeleton/skeleton.dart';
import '../../common/skeleton/skeleton_box.dart';

/// Placeholder for the sections of the full profile while they load: an
/// About-style text card and an entries card.
class PoolProfileSkeleton extends StatelessWidget {
  const PoolProfileSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Skeleton(
      label: 'Loading profile',
      child: Column(
        children: [
          _TextCard(lines: 4),
          SizedBox(height: AppSpacing.sm),
          _TextCard(lines: 6),
        ],
      ),
    );
  }
}

class _TextCard extends StatelessWidget {
  const _TextCard({required this.lines});

  final int lines;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              SkeletonBox(width: 40, height: 40, radius: 12),
              SizedBox(width: 10),
              SkeletonBox(width: 110, height: 16),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          for (var i = 0; i < lines; i++) ...[
            SkeletonBox(width: i == lines - 1 ? 180 : null, height: 12),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}
