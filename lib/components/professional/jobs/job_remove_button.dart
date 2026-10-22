import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_text.dart';

const double _kTapSize = 44;
const double _kSpinnerSize = 16;
const double _kIconSize = 18;

/// "Remove" on a Saved-tab card (web: the outlined Remove button; the only
/// place a saved job can be un-saved).
class JobRemoveButton extends StatelessWidget {
  const JobRemoveButton({
    super.key,
    required this.onPressed,
    this.isBusy = false,
  });

  final VoidCallback onPressed;
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: isBusy ? null : onPressed,
      style: TextButton.styleFrom(
        minimumSize: const Size(_kTapSize, _kTapSize),
        foregroundColor: AppColors.muted,
      ),
      icon: isBusy
          ? const SizedBox(
              width: _kSpinnerSize,
              height: _kSpinnerSize,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(AppIcons.delete, size: _kIconSize),
      label: Text(
        'Remove',
        style: AppText.bodySmall.copyWith(fontWeight: FontWeight.w600),
      ),
    );
  }
}
