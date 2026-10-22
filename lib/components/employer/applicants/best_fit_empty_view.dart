import 'package:flutter/material.dart';

import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/buttons/accent_button.dart';
import '../../common/layout/no_data_view.dart';
import '../../professional/jobs/job_action_button.dart';

const double _kButtonHeight = 60;

/// Shown when the AI has no best-fit candidates for the job yet: why, a tip,
/// and shortcuts to the Pool and to editing the job post.
class BestFitEmptyView extends StatelessWidget {
  const BestFitEmptyView({
    super.key,
    required this.onBrowsePool,
    required this.onEditJob,
  });

  final VoidCallback onBrowsePool;
  final VoidCallback onEditJob;

  @override
  Widget build(BuildContext context) {
    return NoDataView(
      isScrollable: true,
      title: 'No best-fit candidates yet',
      message: 'AI recommends the 10 best-fit candidates for this job from the pool page (professionals who have not yet applied to this job). None are available right now.',
      children: [
        const SizedBox(height: AppSpacing.sm),
        Text(
          'Add skills and a specialisation to your job post, or browse the Pool yourself.',
          textAlign: TextAlign.center,
          style: AppText.bodySmall.copyWith(fontSize: 12, height: 1.5),
        ),
        const SizedBox(height: AppSpacing.lg - 2),
        AccentButton(label: 'Browse the Pool', onPressed: onBrowsePool),
        const SizedBox(height: AppSpacing.sm - 2),
        JobActionButton(
          label: 'Edit job post',
          style: JobActionStyle.outline,
          height: _kButtonHeight,
          onPressed: onEditJob,
        ),
      ],
    );
  }
}
