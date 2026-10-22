import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_text.dart';

/// Asks before a draft is deleted for good. Resolves to true when confirmed.
Future<bool> confirmDeleteDraft(BuildContext context, String title) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Delete this draft?', style: AppText.titleMedium),
      content: Text(
        '"$title" will be removed and cannot be recovered.',
        style: AppText.bodyMedium,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text('Cancel', style: AppText.labelLarge),
        ),
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          child: Text(
            'Delete',
            style: AppText.labelLarge.copyWith(color: AppColors.error),
          ),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}
