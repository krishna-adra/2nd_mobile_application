import 'package:flutter/material.dart';

import '../../stylesheet/app_colors.dart';
import '../../stylesheet/app_spacing.dart';
import '../../stylesheet/app_text.dart';
import '../common/buttons/accent_button.dart';

const double _kSecondaryHeight = 52;

/// Warns that hiding the email on Apple sign in blocks our emails (web:
/// `AppleEmailWarningCard`). Resolves to true on Proceed, false on close.
/// Not shown yet: social sign-in is not available in the app.
Future<bool> showAppleEmailWarningSheet(BuildContext context) async =>
    await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      builder: (_) => const AppleEmailWarningSheet(),
    ) ??
    false;

class AppleEmailWarningSheet extends StatelessWidget {
  const AppleEmailWarningSheet({super.key});

  static const String title = 'Please Don’t Hide Your Email';
  static const String body =
      'To ensure you receive important communications and updates, please do not hide your email when signing up through Apple.';

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.gutter,
          0,
          AppSpacing.gutter,
          AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: const Text(
                title,
                textAlign: TextAlign.center,
                style: AppText.titleMedium,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            const Text(
              body,
              textAlign: TextAlign.center,
              style: AppText.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.lg),
            AccentButton(
              label: 'Proceed',
              onPressed: () => Navigator.pop(context, true),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              style: TextButton.styleFrom(
                minimumSize: const Size.fromHeight(_kSecondaryHeight),
                foregroundColor: AppColors.primaryDark,
              ),
              child: Text(
                'Close',
                style: AppText.button.copyWith(color: AppColors.primaryDark),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
