import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_text.dart';

const double kJobButtonHeight = 52;
const double _kSpinnerSize = 20;
const double _kHorizontalPadding = 20;

/// Look of a [JobActionButton].
enum JobActionStyle { primary, brand, outline, tonal, danger }

/// The 52px, 12px-radius action button used on job screens and sheets:
/// orange (primary), solid blue (brand), outlined, or soft blue (tonal).
class JobActionButton extends StatelessWidget {
  const JobActionButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.style = JobActionStyle.primary,
    this.icon,
    this.isLoading = false,
    this.height = kJobButtonHeight,
    this.horizontalPadding = _kHorizontalPadding,
  });

  final String label;
  final VoidCallback? onPressed;
  final JobActionStyle style;
  final IconData? icon;
  final bool isLoading;

  /// Button height; 52 by default, 50 or 48 for in-page empty-state buttons.
  final double height;

  /// Space left and right of the label; narrow buttons side by side use less.
  final double horizontalPadding;

  @override
  Widget build(BuildContext context) {
    final (background, foreground, side) = switch (style) {
      JobActionStyle.primary => (
        AppColors.action,
        AppColors.white,
        BorderSide.none,
      ),
      JobActionStyle.brand => (
        AppColors.primary,
        AppColors.white,
        BorderSide.none,
      ),
      JobActionStyle.outline => (
        AppColors.white,
        AppColors.ink,
        const BorderSide(color: AppColors.borderStrong, width: 1.5),
      ),
      JobActionStyle.tonal => (
        AppColors.primaryTint,
        AppColors.primaryDark,
        BorderSide.none,
      ),
      JobActionStyle.danger => (
        AppColors.white,
        AppColors.error,
        const BorderSide(color: AppColors.error, width: 1.5),
      ),
    };
    final enabled = onPressed != null && !isLoading;
    final isFilled =
        style == JobActionStyle.primary || style == JobActionStyle.brand;
    return SizedBox(
      height: height,
      child: TextButton(
        onPressed: enabled ? onPressed : null,
        style: TextButton.styleFrom(
          backgroundColor: background,
          foregroundColor: foreground,
          disabledBackgroundColor: isFilled
              ? background.withValues(alpha: 0.55)
              : background,
          disabledForegroundColor: isFilled ? AppColors.white : AppColors.muted,
          padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
          side: side,
          shape: RoundedRectangleBorder(borderRadius: AppRadius.buttonRadius),
          textStyle: AppText.bodyLarge.copyWith(fontWeight: FontWeight.w700),
        ),
        child: isLoading
            ? SizedBox(
                width: _kSpinnerSize,
                height: _kSpinnerSize,
                child: CircularProgressIndicator(
                  strokeWidth: 2.4,
                  color: foreground,
                ),
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 20),
                    const SizedBox(width: 8),
                  ],
                  Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
                ],
              ),
      ),
    );
  }
}
