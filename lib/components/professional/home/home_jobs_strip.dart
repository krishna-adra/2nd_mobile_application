import 'package:flutter/material.dart';

import '../../../models/professional/job.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../common/layout/section_header.dart';
import 'home_job_card.dart';
import 'horizontal_strip.dart';

const int _kMaxJobs = 8;

/// "Featured jobs" / "Latest jobs" section. Renders nothing when empty.
class HomeJobsStrip extends StatelessWidget {
  const HomeJobsStrip({
    super.key,
    required this.title,
    required this.jobs,
    required this.onExplore,
    required this.onOpen,
  });

  final String title;
  final List<Job> jobs;
  final VoidCallback onExplore;
  final ValueChanged<Job> onOpen;

  @override
  Widget build(BuildContext context) {
    if (jobs.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.section),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: AppSpacing.screenPadding,
            child: SectionHeader(
              title: title,
              actionLabel: 'Explore jobs',
              onAction: onExplore,
            ),
          ),
          HorizontalStrip(
            children: [
              for (final job in jobs.take(_kMaxJobs))
                HomeJobCard(
                  job: job,
                  onTap: () => onOpen(job),
                  onApply: () => onOpen(job),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
