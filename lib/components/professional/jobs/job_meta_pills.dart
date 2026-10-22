import 'package:flutter/material.dart';

import '../../../models/professional/job.dart';
import '../../../public/app_icons.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../common/chips/meta_pill.dart';

const double _kPillGap = 6;

/// Workplace, schedule or job type, and pay as small grey pills.
class JobMetaPills extends StatelessWidget {
  const JobMetaPills({super.key, required this.job});

  final Job job;

  @override
  Widget build(BuildContext context) {
    final schedule = job.workSchedule.isNotEmpty
        ? job.workSchedule
        : job.jobType;
    return Wrap(
      spacing: _kPillGap,
      runSpacing: AppSpacing.xs - AppSpacing.xxs,
      children: [
        if (job.workplaceType.isNotEmpty)
          MetaPill(label: job.workplaceType, icon: AppIcons.location),
        if (schedule.isNotEmpty)
          MetaPill(label: schedule, icon: AppIcons.schedule),
        MetaPill(
          label: job.isPaid ? 'Paid' : 'Volunteer',
          icon: AppIcons.payments,
        ),
      ],
    );
  }
}
