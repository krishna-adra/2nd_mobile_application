import 'package:flutter/painting.dart';

import '../../../models/employer/home_job_status.dart';
import '../../../stylesheet/app_colors.dart';

/// Colours of a job status: green Open, amber Paused, grey Closed.
typedef HomeStatusColors = ({Color background, Color foreground});

HomeStatusColors homeStatusColors(HomeJobStatus status) => switch (status) {
  HomeJobStatus.opened => (
    background: AppColors.successTint,
    foreground: AppColors.success,
  ),
  HomeJobStatus.paused => (
    background: AppColors.warningTint,
    foreground: AppColors.warning,
  ),
  HomeJobStatus.closed => (
    background: AppColors.surface,
    foreground: AppColors.subtle,
  ),
};
