import 'package:flutter/material.dart';

import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../common/skeleton/skeleton.dart';
import '../../common/skeleton/skeleton_box.dart';

const double _kPlanHeight = 82;
const double _kOptionsHeight = 190;
const double _kSummaryHeight = 190;
const double _kBillingHeight = 420;

/// Placeholder for checkout: the plan card and the three sections.
class CheckoutSkeleton extends StatelessWidget {
  const CheckoutSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Skeleton(
      label: 'Loading checkout',
      child: SingleChildScrollView(
        physics: NeverScrollableScrollPhysics(),
        padding: EdgeInsets.all(AppSpacing.gutter),
        child: Column(
          children: [
            SkeletonBox(height: _kPlanHeight, radius: AppRadius.card),
            SizedBox(height: AppSpacing.md),
            SkeletonBox(height: _kOptionsHeight, radius: AppRadius.card),
            SizedBox(height: AppSpacing.md),
            SkeletonBox(height: _kSummaryHeight, radius: AppRadius.card),
            SizedBox(height: AppSpacing.md),
            SkeletonBox(height: _kBillingHeight, radius: AppRadius.card),
          ],
        ),
      ),
    );
  }
}
