import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../../validate/professional/job_validators.dart';
import 'job_action_button.dart';
import 'job_choice_row.dart';
import 'job_sheet_header.dart';
import '../../common/fields/field_label.dart';
import '../../common/fields/field_requirement.dart';

const double _kRowHeight = 50;
const int _kNoteLines = 2;
const _kFieldRadius = BorderRadius.all(Radius.circular(8));

/// Reasons ticked in a feedback sheet plus the optional note.
typedef JobFeedback = ({List<String> options, String text});

/// Checkbox reasons with an optional note: used for "Not interested" and for
/// the good-match question asked before saving or applying to a recommendation.
class JobFeedbackSheet extends StatefulWidget {
  const JobFeedbackSheet({
    super.key,
    required this.title,
    required this.subtitle,
    required this.options,
  });

  final String title;
  final String subtitle;
  final List<String> options;

  static Future<JobFeedback?> show(
    BuildContext context, {
    required String title,
    required String subtitle,
    required List<String> options,
  }) {
    return showModalBottomSheet<JobFeedback>(
      context: context,
      isScrollControlled: true,
      builder: (_) =>
          JobFeedbackSheet(title: title, subtitle: subtitle, options: options),
    );
  }

  @override
  State<JobFeedbackSheet> createState() => _JobFeedbackSheetState();
}

class _JobFeedbackSheetState extends State<JobFeedbackSheet> {
  final _note = TextEditingController();
  final List<String> _selected = [];
  String? _error;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _toggle(String option) {
    setState(() {
      _error = null;
      _selected.contains(option)
          ? _selected.remove(option)
          : _selected.add(option);
    });
  }

  void _submit() {
    final error = feedbackOptionsError(_selected);
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    Navigator.pop(context, (
      options: List<String>.of(_selected),
      text: _note.text.trim(),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.md + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              JobSheetHeader(title: widget.title),
              Text(
                widget.subtitle,
                style: AppText.bodyMedium.copyWith(height: 1.55),
              ),
              const SizedBox(height: AppSpacing.xs),
              const FieldLabel(
                label: 'Reasons',
                requirement: FieldRequirement.required,
              ),
              const SizedBox(height: AppSpacing.xxs),
              for (final option in widget.options)
                JobChoiceRow(
                  label: option,
                  height: _kRowHeight,
                  isSelected: _selected.contains(option),
                  onTap: () => _toggle(option),
                ),
              if (_error != null)
                Text(
                  _error!,
                  style: AppText.bodySmall.copyWith(color: AppColors.error),
                ),
              const SizedBox(height: AppSpacing.sm),
              const FieldLabel(
                label: 'Anything else?',
                requirement: FieldRequirement.optional,
              ),
              const SizedBox(height: AppSpacing.xs),
              TextField(
                controller: _note,
                minLines: _kNoteLines,
                maxLines: 5,
                textCapitalization: TextCapitalization.sentences,
                style: AppText.bodyLarge,
                decoration: const InputDecoration(
                  hintText: 'Add a note',
                  filled: true,
                  fillColor: AppColors.white,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: 14,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: _kFieldRadius,
                    borderSide: BorderSide(color: AppColors.borderStrong),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: _kFieldRadius,
                    borderSide: BorderSide(color: AppColors.borderStrong),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              JobActionButton(label: 'Submit', onPressed: _submit),
            ],
          ),
        ),
      ),
    );
  }
}
