import 'package:flutter/material.dart';

import '../../../models/employer/applicant_status.dart';
import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../common/chips/meta_pill.dart';

/// The pill showing where an applicant stands: Not reviewed, Shortlisted,
/// Rejected and so on, tinted by meaning.
class ApplicantStatusChip extends StatelessWidget {
  const ApplicantStatusChip({super.key, required this.status});

  final ApplicantStatus status;

  @override
  Widget build(BuildContext context) {
    final (icon, background, foreground) = switch (status) {
      ApplicantStatus.notReviewed => (
        AppIcons.schedule,
        AppColors.surface,
        AppColors.subtle,
      ),
      ApplicantStatus.shortlisted => (
        AppIcons.checkCircle,
        AppColors.successTint,
        AppColors.success,
      ),
      ApplicantStatus.rejected => (
        AppIcons.cancelCircle,
        AppColors.errorTint,
        AppColors.error,
      ),
      ApplicantStatus.applied => (
        AppIcons.check,
        AppColors.primaryTint,
        AppColors.primaryDark,
      ),
      ApplicantStatus.contacted => (
        AppIcons.mail,
        AppColors.primaryTint,
        AppColors.primaryDark,
      ),
      ApplicantStatus.hired => (
        AppIcons.verified,
        AppColors.successTint,
        AppColors.success,
      ),
    };
    return MetaPill(
      label: status.label,
      icon: icon,
      background: background,
      foreground: foreground,
    );
  }
}
