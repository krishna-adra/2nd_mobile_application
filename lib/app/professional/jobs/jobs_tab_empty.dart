import 'package:flutter/material.dart';

import '../../../components/professional/jobs/job_action_button.dart';
import '../../../components/professional/jobs/jobs_empty_view.dart';
import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../store/professional/jobs_store.dart';

const double _kClearButtonHeight = 48;
const double _kBrowseButtonHeight = 50;
const double _kSavedCircle = 132;

/// The empty state for [tab]: no matches, no recommendations, nothing applied,
/// nothing saved.
class JobsTabEmpty extends StatelessWidget {
  const JobsTabEmpty({
    super.key,
    required this.tab,
    required this.hasQuery,
    required this.needsProfile,
    required this.onClearAll,
    required this.onBrowse,
    required this.onCompleteProfile,
  });

  final JobsTab tab;

  /// A search or filter is active, so "nothing" means "no matches".
  final bool hasQuery;

  /// Recommended only: the profile is too incomplete to get recommendations.
  final bool needsProfile;
  final VoidCallback onClearAll;
  final VoidCallback onBrowse;
  final VoidCallback onCompleteProfile;

  @override
  Widget build(BuildContext context) {
    if (hasQuery) {
      return JobsEmptyView(
        icon: AppIcons.searchOff,
        title: 'No jobs match',
        message: 'Try removing a filter or searching a broader title.',
        actionLabel: 'Clear all filters',
        buttonHeight: _kClearButtonHeight,
        onAction: onClearAll,
      );
    }
    return switch (tab) {
      JobsTab.all => const JobsEmptyView(
        icon: AppIcons.searchOff,
        title: 'No jobs yet',
        message: 'New jobs will show up here. Pull down to refresh.',
      ),
      JobsTab.recommended when needsProfile => JobsEmptyView(
        icon: AppIcons.autoAwesome,
        title: 'Complete your profile',
        message: 'Finish your profile and we will recommend jobs that fit your experience.',
        actionLabel: 'Complete profile',
        actionIcon: AppIcons.forward,
        actionStyle: JobActionStyle.primary,
        onAction: onCompleteProfile,
        tint: AppColors.primaryTint,
        iconColor: AppColors.primary,
      ),
      JobsTab.recommended => const JobsEmptyView(
        icon: AppIcons.autoAwesome,
        title: 'No recommendations yet',
        message:
            'We will show jobs picked for you as soon as they are available.',
        tint: AppColors.primaryTint,
        iconColor: AppColors.primary,
      ),
      JobsTab.applied => JobsEmptyView(
        icon: AppIcons.send,
        title: 'No applications yet',
        message: 'Jobs you apply for will be tracked here.',
        actionLabel: 'Browse jobs',
        actionIcon: AppIcons.forward,
        actionStyle: JobActionStyle.brand,
        onAction: onBrowse,
        tint: AppColors.primaryTint,
        iconColor: AppColors.primary,
      ),
      JobsTab.saved => JobsEmptyView(
        icon: AppIcons.bookmarkAdd,
        title: 'No saved jobs yet',
        message: 'Tap the bookmark on any job to keep it here for later.',
        actionLabel: 'Browse jobs',
        actionStyle: JobActionStyle.brand,
        buttonHeight: _kBrowseButtonHeight,
        onAction: onBrowse,
        tint: AppColors.primaryTint,
        iconColor: AppColors.primary,
        badgeIcon: AppIcons.favorite,
        circleSize: _kSavedCircle,
      ),
    };
  }
}
