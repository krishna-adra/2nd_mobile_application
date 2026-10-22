import 'package:flutter/material.dart';

import '../../../models/employer/reject_feedback.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../professional/jobs/job_choice_row.dart';
import '../../professional/jobs/job_sheet_header.dart';
import 'applicants_text_area.dart';
import 'sheet_footer.dart';
import '../../common/fields/field_label.dart';
import '../../common/fields/field_requirement.dart';

const double _kRowHeight = 56;
const String _kFeedbackRequired = 'Feedback required';

/// Sends the rejection feedback; returns an error message, or null on success.
typedef RejectSubmit = Future<String?> Function(String feedback);

/// Bottom sheet that asks why an applicant is rejected: one reason and an
/// optional message. Stays open with the error if the call fails.
class RejectSheet extends StatefulWidget {
  const RejectSheet({
    super.key,
    required this.applicantName,
    required this.reasons,
    required this.onSubmit,
  });

  final String applicantName;
  final List<String> reasons;
  final RejectSubmit onSubmit;

  /// Resolves to true once the rejection went through.
  static Future<bool?> show(
    BuildContext context, {
    required String applicantName,
    required List<String> reasons,
    required RejectSubmit onSubmit,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => RejectSheet(
        applicantName: applicantName,
        reasons: reasons,
        onSubmit: onSubmit,
      ),
    );
  }

  @override
  State<RejectSheet> createState() => _RejectSheetState();
}

class _RejectSheetState extends State<RejectSheet> {
  final TextEditingController _message = TextEditingController();
  String _reason = '';
  String? _error;
  bool _isBusy = false;

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (_reason.isEmpty) {
      setState(() => _error = _kFeedbackRequired);
      return;
    }
    setState(() {
      _isBusy = true;
      _error = null;
    });
    final error = await widget.onSubmit(
      composeRejectFeedback(reason: _reason, message: _message.text),
    );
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
              const JobSheetHeader(title: 'Reject applicant'),
              Text(
                'Could you please share why you have decided not to move forward with ${widget.applicantName}\'s profile. We will share this message with the professional for their understanding.',
                style: AppText.bodyMedium.copyWith(height: 1.55),
              ),
              const SizedBox(height: AppSpacing.xs),
              const FieldLabel(
                label: 'Reason',
                requirement: FieldRequirement.required,
              ),
              const SizedBox(height: AppSpacing.xxs),
              for (final reason in widget.reasons)
                JobChoiceRow(
                  label: reason,
                  isRadio: true,
                  hasDivider: true,
                  height: _kRowHeight,
                  isSelected: reason == _reason,
                  onTap: () => setState(() {
                    _reason = reason;
                    _error = null;
                  }),
                ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.xs),
                  child: Text(
                    _error!,
                    style: AppText.bodySmall.copyWith(color: AppColors.error),
                  ),
                ),
              const SizedBox(height: AppSpacing.md),
              ApplicantsTextArea(
                controller: _message,
                label: 'Add a message',
                requirement: FieldRequirement.optional,
                hint: 'Enter your feedback here...',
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
