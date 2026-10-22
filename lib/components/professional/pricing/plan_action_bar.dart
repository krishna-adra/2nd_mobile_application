import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_text.dart';

const double _kButtonHeight = 52;
const double _kSpinnerSize = 22;

/// Pinned call to action of Upgrade: a 52px button on the page background
/// (grey when [onPressed] is null) with a small footnote below.
class PlanActionBar extends StatelessWidget {
  const PlanActionBar({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.footnote,
    this.secondary,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final String? footnote;

  /// Optional widget under the button and footnote (e.g. a secondary action).
  final Widget? secondary;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !isLoading;
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 30),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              button: true,
              enabled: enabled,
              label: label,
              excludeSemantics: true,
              child: Material(
                color: onPressed == null ? AppColors.border : AppColors.action,
                borderRadius: AppRadius.buttonRadius,
                child: InkWell(
                  borderRadius: AppRadius.buttonRadius,
                  onTap: enabled ? onPressed : null,
                  child: SizedBox(
                    height: _kButtonHeight,
                    width: double.infinity,
                    child: Center(
                      child: isLoading
                          ? const SizedBox(
                              width: _kSpinnerSize,
                              height: _kSpinnerSize,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.4,
                                color: AppColors.white,
                              ),
                            )
                          : Text(
                              label,
                              style: AppText.bodyLarge.copyWith(
                                fontWeight: FontWeight.w700,
                                color: onPressed == null
                                    ? AppColors.muted
                                    : AppColors.white,
                              ),
                            ),
                    ),
                  ),
                ),
              ),
            ),
            if (footnote != null) ...[
              const SizedBox(height: 10),
              Text(
                footnote!,
                textAlign: TextAlign.center,
                style: AppText.bodySmall,
              ),
            ],
            if (secondary != null) ...[
              const SizedBox(height: 12),
              secondary!,
            ],
          ],
        ),
      ),
    );
  }
}
