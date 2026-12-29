import 'package:flutter/material.dart';

import '../../../models/employer/applicant_media.dart';
import '../../../services/common/download_service.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../../utils/download_feedback.dart';
import '../../../utils/toast.dart';
import 'job_action_button.dart';

const String _kResumeFolder = 'professional/resume/';
const String _kFailed = 'Could not download the resume. Please try again.';

/// Applied tab: the resume used for the application, with a download button
/// (web: `JobAppliedResume`).
class JobAppliedResume extends StatelessWidget {
  const JobAppliedResume({super.key, required this.resumeName});

  final String resumeName;

  Future<void> _download(BuildContext context) async {
    final url = applicantDocumentUrl(
      '$_kResumeFolder${Uri.encodeComponent(resumeName)}',
    );
    if (url == null) return showToast(context, _kFailed);
    try {
      final result = await DownloadService.instance.downloadUrl(
        context,
        Uri.parse(url),
        fileName: resumeName,
      );
      if (result != null && context.mounted) {
        showDownloadSnackbar(context, result: result);
      }
    } on Object {
      if (context.mounted) showToast(context, _kFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Resume used for this application',
            style: AppText.titleSmall,
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(resumeName, style: AppText.bodyMedium),
          const SizedBox(height: AppSpacing.sm),
          JobActionButton(
            label: 'Download',
            style: JobActionStyle.outline,
            height: 44,
            onPressed: () => _download(context),
          ),
        ],
      ),
    );
  }
}
