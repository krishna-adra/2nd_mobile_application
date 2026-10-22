import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import 'job_action_button.dart';
import 'job_choice_row.dart';
import 'job_sheet_header.dart';

/// Most values the web lets you pick in one multi-select filter.
const int kMaxFilterSelections = 5;
const double _kSheetHeightFactor = 0.8;

/// Pick one ([isMulti] false) or several string options for a filter.
class JobOptionPickerSheet extends StatefulWidget {
  const JobOptionPickerSheet({
    super.key,
    required this.title,
    required this.options,
    required this.selected,
    required this.isMulti,
  });

  final String title;
  final List<String> options;
  final List<String> selected;
  final bool isMulti;

  /// Resolves to the chosen values (empty = none), or null if dismissed.
  static Future<List<String>?> show(
    BuildContext context, {
    required String title,
    required List<String> options,
    required List<String> selected,
    required bool isMulti,
  }) {
    return showModalBottomSheet<List<String>>(
      context: context,
      isScrollControlled: true,
      builder: (_) => JobOptionPickerSheet(
        title: title,
        options: options,
        selected: selected,
        isMulti: isMulti,
      ),
    );
  }

  @override
  State<JobOptionPickerSheet> createState() => _JobOptionPickerSheetState();
}

class _JobOptionPickerSheetState extends State<JobOptionPickerSheet> {
  late final List<String> _selected = List.of(widget.selected);

  void _toggle(String option) {
    setState(() {
      if (!widget.isMulti) {
        _selected
          ..clear()
          ..add(option);
      } else if (_selected.contains(option)) {
        _selected.remove(option);
      } else if (_selected.length < kMaxFilterSelections) {
        _selected.add(option);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final atLimit = widget.isMulti && _selected.length >= kMaxFilterSelections;
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * _kSheetHeightFactor,
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            0,
            AppSpacing.lg,
            AppSpacing.md,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              JobSheetHeader(title: widget.title),
              if (widget.options.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
                  child: Text(
                    'No options available yet.',
                    style: AppText.bodyMedium,
                  ),
                )
              else
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    children: [
                      for (final option in widget.options)
                        JobChoiceRow(
                          label: option,
                          isRadio: !widget.isMulti,
                          isSelected: _selected.contains(option),
                          onTap: atLimit && !_selected.contains(option)
                              ? null
                              : () => _toggle(option),
                        ),
                    ],
                  ),
                ),
              if (atLimit)
                Text(
                  'You can pick up to $kMaxFilterSelections.',
                  style: AppText.bodySmall.copyWith(color: AppColors.muted),
                ),
              const SizedBox(height: AppSpacing.sm),
              JobActionButton(
                label: 'Done',
                onPressed: () => Navigator.pop(context, _selected),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
