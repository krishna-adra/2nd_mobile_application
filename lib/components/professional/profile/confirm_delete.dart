import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_text.dart';

/// Asks "Are you sure you want to delete your [what]?" (web delete warning
/// modals). Resolves to true only when the user confirms.
Future<bool> confirmDelete(BuildContext context, {required String what}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      backgroundColor: AppColors.white,
      title: Text('Delete $what?', style: AppText.titleMedium),
      content: Text(
        'Are you sure you want to delete your $what?',
        style: AppText.bodyMedium,
      ),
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
            'Delete',
            style: AppText.labelLarge.copyWith(color: AppColors.error),
          ),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}
