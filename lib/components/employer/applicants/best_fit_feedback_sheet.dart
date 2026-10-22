import 'package:flutter/material.dart';

import '../../../json/employer/applicants_json.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../../validate/employer/applicants_validators.dart';
import '../../professional/jobs/job_choice_row.dart';
import '../../professional/jobs/job_sheet_header.dart';
import 'applicants_text_area.dart';
import 'sheet_footer.dart';
import '../../common/fields/field_label.dart';
import '../../common/fields/field_requirement.dart';

const double _kRowHeight = 50;

/// Sends the reasons and the note; returns an error message, or null.
typedef BestFitFeedbackSubmit = Future<String?> Function(
  List<String> reasons,
  String note,
);

/// Bottom sheet asking why a best-fit candidate is a strong match or not a
/// match: ticked reasons and an optional note. Stays open with the error if
/// the call fails.
class BestFitFeedbackSheet extends StatefulWidget {
  const BestFitFeedbackSheet({
    super.key,
    required this.isStrongMatch,
    required this.professionalId,
    required this.reasons,
    required this.onSubmit,
  });

  final bool isStrongMatch;
  final String professionalId;
  final List<FeedbackReason> reasons;
  final BestFitFeedbackSubmit onSubmit;

  /// Resolves to true once the feedback was sent.
  static Future<bool?> show(
    BuildContext context, {
    required bool isStrongMatch,
    required String professionalId,
    required List<FeedbackReason> reasons,
    required BestFitFeedbackSubmit onSubmit,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => BestFitFeedbackSheet(
        isStrongMatch: isStrongMatch,
        professionalId: professionalId,
        reasons: reasons,
        onSubmit: onSubmit,
      ),
    );
  }

  @override
  State<BestFitFeedbackSheet> createState() => _BestFitFeedbackSheetState();
}

class _BestFitFeedbackSheetState extends State<BestFitFeedbackSheet> {
  final TextEditingController _note = TextEditingController();
  final List<String> _selected = [];
  String? _error;
  bool _isBusy = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _toggle(String label) {
    setState(() {
      _error = null;
      _selected.contains(label)
          ? _selected.remove(label)
          : _selected.add(label);
    });
  }

  Future<void> _handleSubmit() async {
    final problem = firstError(validateBestFitFeedback(_selected));
    if (problem != null) {
      setState(() => _error = problem);
      return;
    }
    setState(() {
      _isBusy = true;
      _error = null;
    });
    final error = await widget.onSubmit(List.of(_selected), _note.text);
    if (!mounted) return;
    if (error == null) {
      Navigator.pop(context, true);
    } else {
      setState(() {
        _isBusy = false;
        _error = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isStrong = widget.isStrongMatch;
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
              JobSheetHeader(
                title: isStrong
                    ? 'Strong match feedback'
                    : 'Not a match feedback',
              ),
              Text(
                widget.professionalId,
                style: AppText.labelLarge.copyWith(fontSize: 13),
              ),
              const SizedBox(height: AppSpacing.xs),
              const FieldLabel(
                label: 'Reasons',
                requirement: FieldRequirement.required,
              ),
              const SizedBox(height: AppSpacing.xxs),
              for (final reason in widget.reasons)
                JobChoiceRow(
                  label: reason.label,
                  height: _kRowHeight,
                  isSelected: _selected.contains(reason.label),
                  onTap: () => _toggle(reason.label),
                ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.xs),
                  child: Text(
                    _error!,
                    style: AppText.bodySmall.copyWith(color: AppColors.error),
                  ),
                ),
              const SizedBox(height: AppSpacing.sm),
              ApplicantsTextArea(
                controller: _note,
                label: isStrong
                    ? 'Your observation'
                    : 'What should we recommend instead?',
                requirement: FieldRequirement.optional,
                hint: isStrong
                    ? 'Add your observation'
                    : 'What should we recommend instead?',
                minLines: 3,
                maxLines: 5,
              ),
              const SizedBox(height: AppSpacing.md),
              SheetFooter(
                secondaryLabel: 'Cancel',
                primaryLabel: 'Submit',
                isBusy: _isBusy,
                onSecondary: () => Navigator.pop(context),
                onPrimary: _handleSubmit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
