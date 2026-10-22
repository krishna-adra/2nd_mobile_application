import 'package:flutter/material.dart';

import '../../../stylesheet/app_spacing.dart';
import '../../common/buttons/accent_button.dart';

/// Confirm and Edit Profile buttons pinned under the overlay's scrolling body.
class ProfileOverlayFooter extends StatelessWidget {
  const ProfileOverlayFooter({
    super.key,
    required this.savingConfirm,
    required this.isBusy,
    required this.onConfirm,
    required this.onEdit,
  });

  /// True while Confirm is saving (shows "Submitting...").
  final bool savingConfirm;

  /// True while either button is saving; both ignore taps.
  final bool isBusy;
  final VoidCallback onConfirm;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.gutter),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AccentButton(
              label: 'Confirm',
              loadingLabel: 'Submitting...',
              isLoading: savingConfirm,
              onPressed: isBusy ? null : onConfirm,
            ),
            const SizedBox(height: AppSpacing.xs),
            TextButton(
              onPressed: isBusy ? null : onEdit,
              child: const Text('Edit Profile'),
            ),
          ],
        ),
      ),
    );
  }
}
