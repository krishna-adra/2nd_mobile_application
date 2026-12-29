import 'package:flutter/material.dart';

import '../../../../stylesheet/app_colors.dart';
import '../../../../stylesheet/app_radius.dart';
import '../../../../stylesheet/app_text.dart';

const double _kHeight = 44;

/// Compact button for the Resume Builder: orange when [isPrimary], outlined
/// otherwise. Disabled while [onPressed] is null.
class ResumeButton extends StatelessWidget {
  const ResumeButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isPrimary = false,
    this.isBusy = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isPrimary;
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !isBusy;
    final fg = isPrimary ? AppColors.white : AppColors.ink;
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      child: Opacity(
        opacity: onPressed == null ? 0.5 : 1,
        child: Material(
          color: isPrimary ? AppColors.action : AppColors.white,
          shape: RoundedRectangleBorder(
            borderRadius: AppRadius.buttonRadius,
            side: isPrimary
                ? BorderSide.none
                : const BorderSide(color: AppColors.borderStrong),
          ),
          child: InkWell(
            borderRadius: AppRadius.buttonRadius,
            onTap: enabled ? onPressed : null,
            child: Container(
              height: _kHeight,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              alignment: Alignment.center,
              child: isBusy
                  ? SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: fg,
                      ),
                    )
                  : Text(
                      label,
                      textAlign: TextAlign.center,
                      style: AppText.bodyLarge.copyWith(
                        fontWeight: FontWeight.w700,
                        color: fg,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
