import 'package:flutter/material.dart';

import '../../../stylesheet/app_spacing.dart';
import '../../professional/jobs/job_action_button.dart';

const double _kFooterButtonHeight = 60;
const double _kDefaultSecondaryWidth = 120;

/// The two 60px buttons that close every employer sheet and form: a white
/// secondary (Cancel, Clear) on the left and the orange primary filling the rest.
class EmployerFooterButtons extends StatelessWidget {
  const EmployerFooterButtons({
    super.key,
    required this.primaryLabel,
    required this.onPrimary,
    this.secondaryLabel = 'Cancel',
    this.onSecondary,
    this.isLoading = false,
    this.secondaryWidth = _kDefaultSecondaryWidth,
  });

  final String primaryLabel;
  final VoidCallback? onPrimary;
  final String secondaryLabel;

  /// Defaults to closing the sheet or page.
  final VoidCallback? onSecondary;
  final bool isLoading;
  final double secondaryWidth;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: secondaryWidth,
          child: JobActionButton(
            label: secondaryLabel,
            style: JobActionStyle.outline,
            height: _kFooterButtonHeight,
            onPressed: isLoading
                ? null
                : (onSecondary ?? () => Navigator.maybePop(context)),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: JobActionButton(
            label: primaryLabel,
            height: _kFooterButtonHeight,
            isLoading: isLoading,
            onPressed: onPrimary,
          ),
        ),
      ],
    );
  }
}
