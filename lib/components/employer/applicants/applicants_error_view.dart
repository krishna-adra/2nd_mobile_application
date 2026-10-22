import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../professional/jobs/job_action_button.dart';
import '../../professional/jobs/jobs_empty_view.dart';

/// A list that could not load, with a retry button. [title] names what failed.
class ApplicantsErrorView extends StatelessWidget {
  const ApplicantsErrorView({
    super.key,
    required this.title,
    required this.message,
    required this.onRetry,
  });

  final String title;
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return JobsEmptyView(
      icon: AppIcons.wifiOff,
      title: title,
      message: message,
      actionLabel: 'Try again',
      actionIcon: AppIcons.refresh,
      actionStyle: JobActionStyle.outline,
      onAction: onRetry,
      tint: AppColors.primaryTint,
      iconColor: AppColors.primary,
    );
  }
}
