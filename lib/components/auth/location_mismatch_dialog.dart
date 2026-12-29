import 'package:flutter/material.dart';

import '../../stylesheet/app_colors.dart';
import '../../stylesheet/app_radius.dart';
import '../../stylesheet/app_spacing.dart';
import '../../stylesheet/app_text.dart';
import '../common/buttons/accent_button.dart';

const double _kSecondaryHeight = 52;

/// Asks to continue signup although the location and the phone country code
/// differ (web: `LocationConfirmCard`). Resolves to true on Yes.
class LocationMismatchDialog extends StatelessWidget {
  const LocationMismatchDialog({super.key});

  static const String message =
      'There seems to be a mismatch between your location and phone country code. Do you wish to continue?';

  static Future<bool> show(BuildContext context) async =>
      await showDialog<bool>(
        context: context,
        builder: (_) => const LocationMismatchDialog(),
      ) ??
      false;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.sheet),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              message,
              textAlign: TextAlign.center,
              style: AppText.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.lg),
            AccentButton(
              label: 'Yes',
              onPressed: () => Navigator.pop(context, true),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              style: TextButton.styleFrom(
                minimumSize: const Size.fromHeight(_kSecondaryHeight),
                foregroundColor: AppColors.primaryDark,
              ),
              child: Text(
                'No',
                style: AppText.button.copyWith(color: AppColors.primaryDark),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
