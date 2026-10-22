import 'package:flutter/material.dart';

import '../../../models/employer/pool_invite_job.dart';
import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/fields/field_frame.dart';
import '../common/employer_sheet.dart';
import '../../common/fields/field_requirement.dart';

/// The "Please select the job" box of the invite sheet. Tapping opens a list
/// of the employer's job posts; jobs the professional already applied to are
/// shown but cannot be chosen (web `disabled`).
class PoolInviteJobField extends StatelessWidget {
  const PoolInviteJobField({
    super.key,
    required this.jobs,
    required this.selected,
    required this.onChanged,
    this.errorText,
  });

  final List<PoolInviteJob> jobs;
  final PoolInviteJob? selected;
  final ValueChanged<PoolInviteJob> onChanged;
  final String? errorText;

  Future<void> _open(BuildContext context) async {
    final picked = await EmployerSheet.show<PoolInviteJob>(
      context,
      builder: (_) => _JobList(jobs: jobs, selected: selected),
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final valueStyle = AppText.bodyLarge.copyWith(
      fontWeight: FontWeight.w500,
      color: AppColors.heading,
    );
    return FieldFrame(
      label: 'Please select the job',
      requirement: FieldRequirement.required,
      errorText: errorText,
      onTap: () => _open(context),
      child: Row(
        children: [
          Expanded(
            child: Text(
              selected?.title ?? 'Select',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: selected == null
                  ? valueStyle.copyWith(color: AppColors.faint)
                  : valueStyle,
            ),
          ),
          const Icon(AppIcons.chevronDown, color: AppColors.muted),
        ],
      ),
    );
  }
}

class _JobList extends StatelessWidget {
  const _JobList({required this.jobs, required this.selected});

  final List<PoolInviteJob> jobs;
  final PoolInviteJob? selected;

  @override
  Widget build(BuildContext context) {
    return EmployerSheet(
      title: 'Select the job',
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.only(bottom: AppSpacing.md),
        children: [
          for (final job in jobs)
            ListTile(
              contentPadding: EdgeInsets.zero,
              enabled: !job.isApplied,
              title: Text(
                job.label,
                style: AppText.bodyLarge.copyWith(
                  color: job.isApplied ? AppColors.faint : AppColors.ink,
                ),
              ),
              trailing: job.id == selected?.id
                  ? const Icon(AppIcons.check, color: AppColors.action)
                  : null,
              onTap: job.isApplied ? null : () => Navigator.pop(context, job),
            ),
        ],
      ),
    );
  }
}
