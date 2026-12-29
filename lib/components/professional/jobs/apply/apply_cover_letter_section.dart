import 'package:flutter/material.dart';

import '../../../../models/common/picked_document.dart';
import '../../../../stylesheet/app_colors.dart';
import '../../../../stylesheet/app_radius.dart';
import '../../../../stylesheet/app_spacing.dart';
import '../../../../stylesheet/app_text.dart';
import '../../../../validate/common/file_rules.dart';
import '../../../common/buttons/file_pick_button.dart';
import '../job_action_button.dart';

const String kCoverLetterHeading = 'Please upload a cover letter';
const String kCoverLetterGenerating = 'Generating Cover Letter';
const String kCoverLetterNoteHint =
    'This note is for you. It is not sent with your application.';

/// Cover-letter area of the apply sheet (web: `ApplyCoverLetterSection`):
/// upload a file, or draft one with AI and edit it before it is sent as a PDF.
class ApplyCoverLetterSection extends StatelessWidget {
  const ApplyCoverLetterSection({
    super.key,
    required this.file,
    required this.onFile,
    required this.draftController,
    required this.isDrafting,
    required this.hasDraft,
    required this.note,
    required this.onDraft,
    this.errorText,
  });

  final PickedDocument? file;
  final ValueChanged<PickedDocument?> onFile;

  /// Text of the AI draft the user can edit.
  final TextEditingController draftController;
  final bool isDrafting;

  /// True once an AI draft replaced the upload field.
  final bool hasDraft;
  final String note;
  final VoidCallback onDraft;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(kCoverLetterHeading, style: AppText.titleSmall),
            ),
            SizedBox(
              width: 150,
              child: JobActionButton(
                label: isDrafting ? 'Generating...' : 'Draft with AI',
                style: JobActionStyle.brand,
                height: 44,
                horizontalPadding: 8,
                isLoading: isDrafting,
                onPressed: hasDraft ? null : onDraft,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        if (!hasDraft)
          FilePickButton(
            label: 'Upload your cover letter',
            hint: 'PDF, max ${kDocumentMaxMegabytes}MB',
            rule: FileRules.applyDocument,
            file: file,
            onChanged: onFile,
            errorText: errorText,
          )
        else if (isDrafting)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
            child: Center(
              child: Column(
                children: [
                  CircularProgressIndicator(strokeWidth: 3),
                  SizedBox(height: AppSpacing.xs),
                  Text(kCoverLetterGenerating, style: AppText.bodyMedium),
                ],
              ),
            ),
          )
        else ...[
          if (note.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              margin: const EdgeInsets.only(bottom: AppSpacing.xs),
              decoration: BoxDecoration(
                color: AppColors.warningTint,
                borderRadius: AppRadius.controlRadius,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(note, style: AppText.bodyMedium),
                  const SizedBox(height: AppSpacing.xxs),
                  const Text(kCoverLetterNoteHint, style: AppText.bodySmall),
                ],
              ),
            ),
          TextField(
            controller: draftController,
            minLines: 8,
            maxLines: 16,
            textCapitalization: TextCapitalization.sentences,
            style: AppText.bodyMedium,
            decoration: InputDecoration(
              errorText: errorText,
              filled: true,
              fillColor: AppColors.surface,
              border: OutlineInputBorder(
                borderRadius: AppRadius.controlRadius,
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
