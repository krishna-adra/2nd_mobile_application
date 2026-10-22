import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/buttons/accent_button.dart';

const double _kSecondaryHeight = 52;

/// Asks before a closed job post is deleted (web: `delete_job_post_modal`).
/// Resolves to true when the employer confirms.
class HomeDeleteDialog extends StatelessWidget {
  const HomeDeleteDialog({super.key});

  static Future<bool?> show(BuildContext context) => showDialog<bool>(
    context: context,
    builder: (_) => const HomeDeleteDialog(),
  );

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.sheet),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.section,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                'Delete this job post?',
                textAlign: TextAlign.center,
                style: AppText.titleLarge.copyWith(
                  fontSize: 18,
                  height: 1.3,
                  letterSpacing: 0,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            const Text(
              'Are you sure you want to delete this job?',
              textAlign: TextAlign.center,
              style: AppText.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.lg),
            AccentButton(
              label: 'Delete job post',
              onPressed: () => Navigator.pop(context, true),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              style: TextButton.styleFrom(
                minimumSize: const Size.fromHeight(_kSecondaryHeight),
                foregroundColor: AppColors.primaryDark,
              ),
              child: Text(
                'Cancel',
                style: AppText.button.copyWith(color: AppColors.primaryDark),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
