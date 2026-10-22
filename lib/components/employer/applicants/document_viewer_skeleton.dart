import 'package:flutter/material.dart';

import '../../../stylesheet/app_spacing.dart';
import '../../common/skeleton/skeleton.dart';
import '../../common/skeleton/skeleton_box.dart';

const double _kPageHeight = 360;

/// Placeholder pages while the document downloads.
class DocumentViewerSkeleton extends StatelessWidget {
  const DocumentViewerSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Skeleton(
      label: 'Loading document',
      child: SingleChildScrollView(
        physics: NeverScrollableScrollPhysics(),
        padding: EdgeInsets.all(AppSpacing.gutter),
        child: Column(
          children: [
            SkeletonBox(height: _kPageHeight, radius: AppSpacing.xs),
            SizedBox(height: AppSpacing.md),
            SkeletonBox(height: _kPageHeight, radius: AppSpacing.xs),
          ],
        ),
      ),
    );
  }
}
