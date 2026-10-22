import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_text.dart';

/// The web's "New Resume Upload Confirmation" modal: warns that the profile
/// fields are replaced by what is extracted from the resume.
Future<bool> confirmResumeUpload(
  BuildContext context, {
  required bool hasResume,
}) async {
  final body = hasResume
      ? 'Upon uploading the new resume, all fields will be replaced with the content extracted from the new resume.'
      : 'After uploading the resume, the contents of all fields will be replaced with the content from the resume.';
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      backgroundColor: AppColors.white,
      title: const Text('Upload resume', style: AppText.titleMedium),
      content: Text(body, style: AppText.bodyMedium),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: Text(
            'Cancel',
            style: AppText.labelLarge.copyWith(color: AppColors.subtle),
          ),
        ),
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          child: Text(
            'Choose PDF',
            style: AppText.labelLarge.copyWith(color: AppColors.primary),
          ),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}
