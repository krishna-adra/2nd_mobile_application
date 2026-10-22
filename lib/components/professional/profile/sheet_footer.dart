import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';

const double _kButtonHeight = 52;

/// Two buttons at the foot of a [ProfileSheet]: an optional outlined secondary
/// action and the orange primary one. Both lock while [isBusy].
class SheetFooter extends StatelessWidget {
  const SheetFooter({
    super.key,
    required this.primaryLabel,
    required this.onPrimary,
    this.secondaryLabel,
    this.onSecondary,
    this.secondaryColor = AppColors.ink,
    this.isBusy = false,
    this.isSecondaryBusy = false,
  });

  final String primaryLabel;
  final VoidCallback onPrimary;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;
  final Color secondaryColor;
  final bool isBusy;

  /// Shows a spinner in the secondary button (a delete running); the primary
  /// button keeps its label but stays locked through [isBusy].
  final bool isSecondaryBusy;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(borderRadius: AppRadius.buttonRadius);
    return Row(
      children: [
        if (secondaryLabel != null) ...[
          Expanded(
            child: OutlinedButton(
              onPressed: isBusy ? null : onSecondary,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(_kButtonHeight),
                foregroundColor: secondaryColor,
                side: const BorderSide(
                  color: AppColors.borderStrong,
                  width: 1.5,
                ),
                shape: shape,
              ),
              child: isSecondaryBusy
                  ? Semantics(
                      label: 'Deleting',
                      child: SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.4,
                          color: secondaryColor,
                        ),
                      ),
                    )
                  : Text(
                      secondaryLabel!,
                      textAlign: TextAlign.center,
                      style: AppText.button.copyWith(
                        fontWeight: FontWeight.w700,
                        color: secondaryColor,
                      ),
                    ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm - 2),
        ],
        Expanded(
          child: FilledButton(
            onPressed: isBusy ? null : onPrimary,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(_kButtonHeight),
              backgroundColor: AppColors.action,
              shape: shape,
            ),
            child: isBusy && !isSecondaryBusy
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.4,
                      color: AppColors.white,
                    ),
                  )
                : Text(
                    primaryLabel,
                    style: AppText.button.copyWith(fontWeight: FontWeight.w700),
                  ),
          ),
        ),
      ],
    );
  }
}
