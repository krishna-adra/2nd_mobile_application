import 'package:flutter/material.dart';

import '../../../models/professional/job.dart';
import '../../../models/professional/job_formatting.dart';
import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/chips/meta_pill.dart';
import 'job_status_chip.dart';

/// Bottom row of a job card: where the job came from, and when it was posted.
class JobCardFooter extends StatelessWidget {
  const JobCardFooter({super.key, required this.job});

  final Job job;

  Widget _badge() {
    if (job.isRecommended) {
      return JobStatusChip(
        label: job.isAiRecommended ? 'AI recommendation' : '2nd Careers pick',
      );
    }
    if (job.isInvited) return const JobStatusChip(label: 'Invited to apply');
    if (job.isSponsored) {
      return const MetaPill(
        label: 'Sponsored',
        icon: AppIcons.verified,
        background: AppColors.successTint,
        foreground: AppColors.success,
      );
    }
    return const MetaPill(
      label: 'Non-sponsored',
      background: AppColors.warningTint,
      foreground: AppColors.warning,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(child: _badge()),
        const SizedBox(width: 8),
        Text(job.postedAgo(), style: AppText.bodySmall),
      ],
    );
  }
}
