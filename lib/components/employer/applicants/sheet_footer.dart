import 'package:flutter/material.dart';

import '../../../stylesheet/app_spacing.dart';
import '../../professional/jobs/job_action_button.dart';

const int _kPrimaryFlex = 2;

/// Footer of a bottom sheet: an outlined button on the left and the orange
/// primary action (about twice as wide) on the right, after a hairline.
class SheetFooter extends StatelessWidget {
  const SheetFooter({
    super.key,
    required this.secondaryLabel,
    required this.primaryLabel,
    required this.onSecondary,
    required this.onPrimary,
    this.isBusy = false,
  });

  final String secondaryLabel;
  final String primaryLabel;
  final VoidCallback onSecondary;
  final VoidCallback onPrimary;

  /// Shows a spinner on the primary button and blocks both buttons.
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Divider(height: 1),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: JobActionButton(
                label: secondaryLabel,
                style: JobActionStyle.outline,
                onPressed: isBusy ? null : onSecondary,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              flex: _kPrimaryFlex,
              child: JobActionButton(
                label: primaryLabel,
                isLoading: isBusy,
                onPressed: onPrimary,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
