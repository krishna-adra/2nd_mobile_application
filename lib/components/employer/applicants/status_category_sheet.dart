import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../professional/jobs/job_action_button.dart';
import '../../professional/jobs/job_filter_chip.dart';
import '../../professional/jobs/job_sheet_header.dart';

/// The job status and applicant category chosen in [StatusCategorySheet].
typedef StatusCategoryChoice = ({String jobStatus, String category});

/// Bottom sheet with the job status (Open, Closed, Paused) and the applicant
/// category (All, Applied, Shortlisted and so on) as single-choice chips.
class StatusCategorySheet extends StatefulWidget {
  const StatusCategorySheet({
    super.key,
    required this.statuses,
    required this.categories,
    required this.initial,
    required this.defaults,
  });

  final List<String> statuses;
  final List<String> categories;
  final StatusCategoryChoice initial;

  /// What Reset goes back to.
  final StatusCategoryChoice defaults;

  /// Resolves to the choice to apply, or null when dismissed.
  static Future<StatusCategoryChoice?> show(
    BuildContext context, {
    required List<String> statuses,
    required List<String> categories,
    required StatusCategoryChoice initial,
    required StatusCategoryChoice defaults,
  }) {
    return showModalBottomSheet<StatusCategoryChoice>(
      context: context,
      isScrollControlled: true,
      builder: (_) => StatusCategorySheet(
        statuses: statuses,
        categories: categories,
        initial: initial,
        defaults: defaults,
      ),
    );
  }

  @override
  State<StatusCategorySheet> createState() => _StatusCategorySheetState();
}

class _StatusCategorySheetState extends State<StatusCategorySheet> {
  late String _status = widget.initial.jobStatus;
  late String _category = widget.initial.category;

  void _handleReset() => setState(() {
    _status = widget.defaults.jobStatus;
    _category = widget.defaults.category;
  });

  void _handleApply() => Navigator.pop<StatusCategoryChoice>(context, (
    jobStatus: _status,
    category: _category,
  ));

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.md,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const JobSheetHeader(title: 'Status and category'),
            const SizedBox(height: AppSpacing.xs),
            _ChipGroup(
              label: 'JOB STATUS',
              options: widget.statuses,
              selected: _status,
              onSelected: (value) => setState(() => _status = value),
            ),
            const SizedBox(height: AppSpacing.md),
            _ChipGroup(
              label: 'CATEGORY',
              options: widget.categories,
              selected: _category,
              onSelected: (value) => setState(() => _category = value),
            ),
            const SizedBox(height: AppSpacing.md),
            const Divider(height: 1),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: JobActionButton(
                    label: 'Reset',
                    style: JobActionStyle.outline,
                    onPressed: _handleReset,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  flex: 2,
                  child: JobActionButton(
                    label: 'Apply',
                    onPressed: _handleApply,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ChipGroup extends StatelessWidget {
  const _ChipGroup({
    required this.label,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final List<String> options;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(header: true, child: Text(label, style: AppText.eyebrow)),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.xs,
          children: [
            for (final option in options)
              JobFilterChip(
                label: option,
                isSelected: option == selected,
                leadingIcon: AppIcons.check,
                onTap: () => onSelected(option),
              ),
          ],
        ),
      ],
    );
  }
}
