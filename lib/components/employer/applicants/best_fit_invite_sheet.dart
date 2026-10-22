import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/fields/field_frame.dart';
import '../../professional/jobs/job_sheet_header.dart';
import 'applicants_text_area.dart';
import 'sheet_footer.dart';
import '../../common/fields/field_requirement.dart';

/// Sends the invitation with its optional message; returns an error message, or null.
typedef InviteToApplySubmit = Future<String?> Function(String message);

/// Bottom sheet to invite a best-fit professional to apply for the job: the
/// job (fixed) and an optional message that gives the professional context.
class BestFitInviteSheet extends StatefulWidget {
  const BestFitInviteSheet({
    super.key,
    required this.jobTitle,
    required this.onSubmit,
  });

  final String jobTitle;
  final InviteToApplySubmit onSubmit;

  /// Resolves to true once the invitation was sent.
  static Future<bool?> show(
    BuildContext context, {
    required String jobTitle,
    required InviteToApplySubmit onSubmit,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) =>
          BestFitInviteSheet(jobTitle: jobTitle, onSubmit: onSubmit),
    );
  }

  @override
  State<BestFitInviteSheet> createState() => _BestFitInviteSheetState();
}

class _BestFitInviteSheetState extends State<BestFitInviteSheet> {
  final TextEditingController _message = TextEditingController();
  String? _error;
  bool _isBusy = false;

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  Future<void> _handleInvite() async {
    setState(() {
      _isBusy = true;
      _error = null;
    });
    final error = await widget.onSubmit(_message.text);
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
              const JobSheetHeader(title: 'Invite to apply'),
              FieldFrame(
                label: 'Job',
                semanticsLabel: 'Job, ${widget.jobTitle}',
                child: Text(
                  widget.jobTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.bodyLarge.copyWith(
                    fontWeight: FontWeight.w500,
                    color: AppColors.heading,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Why would you like this professional to apply for this job?',
                style: AppText.labelLarge.copyWith(fontSize: 13),
              ),
              const SizedBox(height: 2),
              const Text(
                'This message will be shared with the professional to provide context for the invitation.',
                style: AppText.bodySmall,
              ),
              const SizedBox(height: AppSpacing.xs),
              ApplicantsTextArea(
                controller: _message,
                label: 'Message',
                requirement: FieldRequirement.optional,
                hint: 'Enter your text here...',
                minLines: 5,
                maxLines: 8,
                errorText: _error,
              ),
              const SizedBox(height: AppSpacing.md),
              SheetFooter(
                secondaryLabel: 'Cancel',
                primaryLabel: 'Invite',
                isBusy: _isBusy,
                onSecondary: () => Navigator.pop(context),
                onPrimary: _handleInvite,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
