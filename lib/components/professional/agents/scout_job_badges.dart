import 'package:flutter/material.dart';

import '../../../models/professional/scout_job.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../common/chips/meta_pill.dart';

/// Badge row of a Job Scout card (web: `career_copilots_jobs`): the job source,
/// then "Best match" or the similar-reason text, and "Saved" for saved jobs.
/// Renders nothing when the job has none of them.
class ScoutJobBadges extends StatelessWidget {
  const ScoutJobBadges({super.key, required this.job});

  final ScoutJob job;

  @override
  Widget build(BuildContext context) {
    final badges = <Widget>[
      if (job.isSecondCareers)
        MetaPill(
          label: job.source,
          background: AppColors.primaryTint,
          foreground: AppColors.primaryDark,
        ),
      if (job.isViaRecruiter) MetaPill(label: job.source),
      if (job.matchBadge.isNotEmpty)
        MetaPill(
          label: job.matchBadge,
          background: AppColors.successTint,
          foreground: AppColors.success,
        ),
      if (job.reasonBadge.isNotEmpty)
        MetaPill(
          label: job.reasonBadge,
          background: job.isCloseMatch
              ? AppColors.warningTint
              : AppColors.surface,
          foreground: job.isCloseMatch ? AppColors.warning : AppColors.subtle,
        ),
      if (job.isSaved)
        const MetaPill(
          label: 'Saved',
          background: AppColors.primaryTint,
          foreground: AppColors.primaryDark,
        ),
    ];
    if (badges.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Wrap(
        spacing: AppSpacing.xs,
        runSpacing: AppSpacing.xs,
        children: badges,
      ),
    );
  }
}
