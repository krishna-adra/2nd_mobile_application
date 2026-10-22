import 'package:flutter/material.dart';

import '../../../stylesheet/app_spacing.dart';
import 'skeleton.dart';
import 'skeleton_box.dart';

const int _kDefaultFields = 7;

/// Placeholder for form pages: stacked 64px field blocks.
class FormSkeleton extends StatelessWidget {
  const FormSkeleton({super.key, this.fields = _kDefaultFields});

  final int fields;

  @override
  Widget build(BuildContext context) {
    return Skeleton(
      label: 'Loading form',
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpacing.gutter),
        child: Column(
          children: [
            for (var i = 0; i < fields; i++) ...[
              const SkeletonBox(height: 64, radius: 14),
              const SizedBox(height: 10),
            ],
          ],
        ),
      ),
    );
  }
}
