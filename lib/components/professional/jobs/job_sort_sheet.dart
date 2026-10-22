import 'package:flutter/material.dart';

import '../../../json/professional/jobs_json.dart';
import '../../../stylesheet/app_spacing.dart';
import 'job_action_button.dart';
import 'job_choice_row.dart';
import 'job_sheet_header.dart';

const double _kRowHeight = 56;

/// Bottom sheet of radio options for ordering a job list.
class JobSortSheet extends StatefulWidget {
  const JobSortSheet({
    super.key,
    required this.options,
    required this.selected,
  });

  final List<JobSortOption> options;
  final String selected;

  /// Resolves to the chosen sort value (empty = default), or null if dismissed.
  static Future<String?> show(
    BuildContext context, {
    required List<JobSortOption> options,
    required String selected,
  }) {
    return showModalBottomSheet<String>(
      context: context,
      builder: (_) => JobSortSheet(options: options, selected: selected),
    );
  }

  @override
  State<JobSortSheet> createState() => _JobSortSheetState();
}

class _JobSortSheetState extends State<JobSortSheet> {
  late String _value = widget.selected;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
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
            const JobSheetHeader(title: 'Sort by'),
            for (final option in widget.options)
              JobChoiceRow(
                label: option.label,
                isRadio: true,
                height: _kRowHeight,
                hasDivider: true,
                isSelected: option.value == _value,
                onTap: () => setState(() => _value = option.value),
              ),
            const SizedBox(height: AppSpacing.md),
            JobActionButton(
              label: 'Apply',
              onPressed: () => Navigator.pop(context, _value),
            ),
          ],
        ),
      ),
    );
  }
}
