import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../professional/jobs/job_action_button.dart';
import '../../professional/jobs/jobs_empty_view.dart';

/// Load failure of the pool or a profile, with a retry button.
class PoolErrorView extends StatelessWidget {
  const PoolErrorView({
    super.key,
    required this.message,
    required this.onRetry,
    this.title = 'Could not load profiles',
  });

  final String message;
  final VoidCallback onRetry;
  final String title;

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
