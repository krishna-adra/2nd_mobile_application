import 'package:flutter/material.dart';

import '../../../models/employer/home_job.dart';
import '../../../models/employer/home_job_assignee.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../../utils/toast.dart';
import '../../../validate/common/validators.dart';
import '../../../validate/employer/home_validators.dart';
import '../../common/buttons/accent_button.dart';
import '../../common/fields/field_frame.dart';
import '../common/employer_sheet.dart';
import '../../common/fields/field_label.dart';
import '../../common/fields/field_requirement.dart';
import 'home_assignee_row.dart';
import 'home_check_row.dart';

const String _kConfirmText = 'I agree to assign this job to the selected user';

/// Hands a job to another user (board App-Emp-AssignJob). [onSubmit] does the
/// call and returns an error message, or null when it worked, which closes
/// the sheet.
class HomeAssignSheet extends StatefulWidget {
  const HomeAssignSheet({super.key, required this.job, required this.onSubmit});

  final HomeJob job;
  final Future<String?> Function(HomeJobAssignee assignee, bool isConfirmed)
  onSubmit;

  static Future<bool?> show(
    BuildContext context, {
    required HomeJob job,
    required Future<String?> Function(HomeJobAssignee, bool) onSubmit,
  }) {
    return EmployerSheet.show<bool>(
      context,
      builder: (_) => HomeAssignSheet(job: job, onSubmit: onSubmit),
    );
  }

  @override
  State<HomeAssignSheet> createState() => _HomeAssignSheetState();
}

class _HomeAssignSheetState extends State<HomeAssignSheet> {
  HomeJobAssignee? _selected;
  bool _confirmed = false;
  bool _submitting = false;
  FormErrors _errors = const {};

  Future<void> _handleSubmit() async {
    final assignee = _selected;
    final errors = validateAssignJob(
      jobId: widget.job.id,
      employerId: widget.job.managerId,
      jobStatus: widget.job.status.apiValue,
      userId: assignee?.userId ?? '',
      isConfirmed: _confirmed,
    );
    setState(() => _errors = errors);
    if (errors.isNotEmpty || assignee == null) return;
    setState(() => _submitting = true);
    final error = await widget.onSubmit(assignee, _confirmed);
    if (!mounted) return;
    if (error == null) return Navigator.pop(context, true);
    setState(() => _submitting = false);
    showToast(context, error);
  }

  @override
  Widget build(BuildContext context) {
    final job = widget.job;
    return EmployerSheet(
      title: 'Assign job',
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FieldFrame(
              label: 'Job title',
              child: Text(
                job.title,
                style: AppText.bodyLarge.copyWith(
                  fontWeight: FontWeight.w500,
                  color: AppColors.subtle,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            const FieldLabel(
              label: 'Assign to',
              requirement: FieldRequirement.required,
            ),
            const SizedBox(height: AppSpacing.xs),
            for (final assignee in job.assignees) ...[
              HomeAssigneeRow(
                assignee: assignee,
                isSelected: _selected?.userId == assignee.userId,
                isCurrent: assignee.userId == job.managerId,
                onTap: () => setState(() => _selected = assignee),
              ),
              const SizedBox(height: AppSpacing.xs),
            ],
            if (_errors['assign_to'] != null)
              Text(
                _errors['assign_to']!,
                style: AppText.bodySmall.copyWith(color: AppColors.error),
              ),
            const SizedBox(height: AppSpacing.xs),
            HomeCheckRow(
              label: _kConfirmText,
              isChecked: _confirmed,
              errorText: _errors['assigning_confirmation'],
              onChanged: (value) => setState(() => _confirmed = value),
            ),
            const SizedBox(height: AppSpacing.md),
            AccentButton(
              label: 'Assign job',
              loadingLabel: 'Assigning...',
              isLoading: _submitting,
              onPressed: _handleSubmit,
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
        ),
      ),
    );
  }
}
