import 'package:flutter/material.dart';

import '../../../../models/common/picked_document.dart';
import '../../../../models/professional/apply_check.dart';
import '../../../../stylesheet/app_spacing.dart';
import '../../../../stylesheet/app_text.dart';
import '../../../../validate/common/file_rules.dart';
import '../../../common/buttons/file_pick_button.dart';
import 'apply_resume_row.dart';

const String kResumeHeadingSaved =
    'Choose a customised resume to submit your application, or use your original resume to apply for this job';
const String kResumeHeadingGenerated =
    'Choose a resume to submit your application';
const String kResumeHeadingUpload = 'Please upload a resume';

/// Heading of the resume area (web: `ApplyResumeSection`).
String applyResumeHeading({
  required bool hasCustomised,
  required bool hasGenerated,
}) {
  if (hasCustomised) return kResumeHeadingSaved;
  return hasGenerated ? kResumeHeadingGenerated : kResumeHeadingUpload;
}

/// "Choose a resume" area of the apply sheet: customised resumes, the 2C
/// Resume made with Navi, the user's own resume and an upload fallback.
class ApplyResumeSection extends StatelessWidget {
  const ApplyResumeSection({
    super.key,
    required this.check,
    required this.userResume,
    required this.choice,
    required this.file,
    required this.showUpload,
    required this.onChoose,
    required this.onUploadMode,
    required this.onFile,
    required this.onViewTailored,
    required this.onDownloadTailored,
    this.errorText,
  });

  final ApplyCheck check;

  /// The user's own saved resume file name; empty when none.
  final String userResume;
  final ApplyResumeChoice choice;
  final PickedDocument? file;
  final bool showUpload;
  final ValueChanged<ApplyResumeChoice> onChoose;
  final VoidCallback onUploadMode;
  final ValueChanged<PickedDocument?> onFile;

  /// View / download a customised resume ([versionId]) or the 2C resume (null).
  final void Function(String? versionId) onViewTailored;
  final void Function(String? versionId) onDownloadTailored;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final generated = check.generated;
    final hasCustomised = check.tailored.isNotEmpty;
    final hasChoices = hasCustomised || generated != null;
    final originalOk = check.originalReady;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          applyResumeHeading(
            hasCustomised: hasCustomised,
            hasGenerated: generated != null,
          ),
          style: AppText.titleSmall,
        ),
        const SizedBox(height: AppSpacing.sm),
        for (final v in check.tailored) ...[
          ApplyResumeRow(
            title: v.label,
            subtitle: v.created.isEmpty
                ? ''
                : 'Customised for ${v.title} · created on ${v.created}',
            warning: v.ready
                ? ''
                : '${v.notReadyReason} Complete it with Navi to use it.',
            disabled: !v.ready,
            checked: choice.useExisting && choice.tailoredId == v.id,
            onSelect: () => onChoose(
              ApplyResumeChoice(useExisting: true, tailoredId: v.id),
            ),
            onView: () => onViewTailored(v.id),
            onDownload: () => onDownloadTailored(v.id),
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
        if (generated != null) ...[
          const _Group('2C Resume'),
          ApplyResumeRow(
            title: generated.name,
            subtitle:
                'Made with Navi${generated.created.isEmpty ? '' : ' · created on ${generated.created}'}',
            checked: choice.useExisting && choice.useGenerated,
            onSelect: () => onChoose(
              const ApplyResumeChoice(useExisting: true, useGenerated: true),
            ),
            onView: () => onViewTailored(null),
            onDownload: () => onDownloadTailored(null),
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
        if (userResume.isNotEmpty) ...[
          if (hasChoices) const _Group('Your Resume'),
          ApplyResumeRow(
            title: userResume,
            warning: originalOk ? '' : check.originalNotReadyReason,
            disabled: !originalOk,
            checked:
                originalOk &&
                choice.useExisting &&
                choice.tailoredId == null &&
                !choice.useGenerated,
            onSelect: () =>
                onChoose(const ApplyResumeChoice(useExisting: true)),
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
        if (hasChoices && !showUpload)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: onUploadMode,
              child: const Text('Upload a different resume'),
            ),
          )
        else ...[
          if (hasChoices)
            const Padding(
              padding: EdgeInsets.all(AppSpacing.xs),
              child: Center(child: Text('Or')),
            ),
          FilePickButton(
            label: 'Upload your resume',
            hint: 'PDF, max ${kDocumentMaxMegabytes}MB',
            rule: FileRules.applyDocument,
            file: file,
            onChanged: onFile,
            errorText: errorText,
          ),
        ],
      ],
    );
  }
}

class _Group extends StatelessWidget {
  const _Group(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.xs, bottom: AppSpacing.xs),
    child: Text(text, style: AppText.labelLarge),
  );
}
