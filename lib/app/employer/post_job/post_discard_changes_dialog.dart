import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_text.dart';

/// Asks before an edited job is closed without updating. Resolves to true
/// when the employer chooses to discard the changes.
Future<bool> confirmDiscardJobChanges(BuildContext context) async {
  final discard = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Discard your changes?', style: AppText.titleMedium),
      content: const Text(
        'You have unsaved changes to this job. If you leave now they will be lost.',
        style: AppText.bodyMedium,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text('Keep editing', style: AppText.labelLarge),
        ),
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          child: Text(
            'Discard',
            style: AppText.labelLarge.copyWith(color: AppColors.error),
          ),
        ),
      ],
    ),
  );
  return discard ?? false;
}
