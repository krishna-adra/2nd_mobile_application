import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import 'jobs_empty_view.dart';
import 'job_action_button.dart';

/// Load failure with a retry button.
class JobsErrorView extends StatelessWidget {
  const JobsErrorView({
    super.key,
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return JobsEmptyView(
      icon: AppIcons.wifiOff,
      title: 'Could not load jobs',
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
