import 'package:flutter/material.dart';

import '../../../models/employer/home_job_status.dart';
import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../professional/jobs/job_action_button.dart';

const double _kButtonHeight = 56;

/// Pinned bottom bar of the job details page: View applicants, then Edit and Close job for a live
/// post, Delete job post for a closed one.
class HomeDetailActionBar extends StatelessWidget {
  const HomeDetailActionBar({
    super.key,
    required this.status,
    required this.onViewApplicants,
    required this.onEdit,
    required this.onClose,
    required this.onDelete,
  });

  final HomeJobStatus status;
  final VoidCallback onViewApplicants;
  final VoidCallback onEdit;
  final VoidCallback onClose;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final isClosed = status == HomeJobStatus.closed;
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.gutter,
            AppSpacing.sm,
            AppSpacing.gutter,
            AppSpacing.sm,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              JobActionButton(
                label: 'View applicants',
                height: _kButtonHeight,
                onPressed: onViewApplicants,
              ),
              const SizedBox(height: AppSpacing.xs),
              if (isClosed)
                JobActionButton(
                  label: 'Delete job post',
                  icon: AppIcons.delete,
                  style: JobActionStyle.danger,
                  height: _kButtonHeight,
                  onPressed: onDelete,
                )
              else
                Row(
                  children: [
                    Expanded(
                      child: JobActionButton(
                        label: 'Edit',
                        icon: AppIcons.edit,
                        style: JobActionStyle.outline,
                        height: _kButtonHeight,
                        onPressed: onEdit,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: JobActionButton(
                        label: 'Close job',
                        icon: AppIcons.lock,
                        style: JobActionStyle.danger,
                        height: _kButtonHeight,
                        onPressed: onClose,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
