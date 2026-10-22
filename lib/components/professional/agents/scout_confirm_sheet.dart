import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';

const double _kIconCircle = 80;
const double _kIconSize = 40;
const double _kButtonHeight = 52;
const double _kGrabberWidth = 40;
const double _kGrabberHeight = 5;
const double _kGrabberGap = 18;
const double _kIconGap = 18;
const double _kMinBottom = 16;

/// Bottom-sheet confirmation used by "last run today" and "clear this search".
/// Resolves to true when the user confirms, false when they cancel or dismiss.
class ScoutConfirmSheet extends StatelessWidget {
  const ScoutConfirmSheet({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
    required this.title,
    required this.message,
    required this.confirmLabel,
    required this.confirmColor,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBackground;
  final String title;
  final String message;
  final String confirmLabel;
  final Color confirmColor;

  static Future<bool> show(
    BuildContext context, {
    required ScoutConfirmSheet sheet,
  }) async {
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      barrierColor: AppColors.scrim,
      showDragHandle: false,
      shape: RoundedRectangleBorder(borderRadius: AppRadius.sheetRadius),
      builder: (_) => sheet,
    );
    return confirmed ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      minimum: const EdgeInsets.only(bottom: _kMinBottom),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          AppSpacing.md,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: _kGrabberWidth,
                height: _kGrabberHeight,
                decoration: BoxDecoration(
                  color: AppColors.borderStrong,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
            const SizedBox(height: _kGrabberGap),
            Center(
              child: Container(
                width: _kIconCircle,
                height: _kIconCircle,
                decoration: BoxDecoration(
                  color: iconBackground,
                  shape: BoxShape.circle,
                ),
                child: ExcludeSemantics(
                  child: Icon(icon, size: _kIconSize, color: iconColor),
                ),
              ),
            ),
            const SizedBox(height: _kIconGap),
            Semantics(
              header: true,
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: AppText.titleLarge.copyWith(letterSpacing: -0.3),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppText.bodyLarge.copyWith(
                color: AppColors.subtle,
                height: 1.55,
                fontWeight: FontWeight.w400,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            _SheetButton(
              label: confirmLabel,
              background: confirmColor,
              foreground: AppColors.white,
              onTap: () => Navigator.pop(context, true),
            ),
            const SizedBox(height: AppSpacing.sm),
            _SheetButton(
              label: 'Cancel',
              background: AppColors.white,
              foreground: AppColors.ink,
              outlined: true,
              onTap: () => Navigator.pop(context, false),
            ),
          ],
        ),
      ),
    );
  }
}

class _SheetButton extends StatelessWidget {
  const _SheetButton({
    required this.label,
    required this.background,
    required this.foreground,
    required this.onTap,
    this.outlined = false,
  });

  final String label;
  final Color background;
  final Color foreground;
  final VoidCallback onTap;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: background,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.buttonRadius,
        side: outlined
            ? const BorderSide(color: AppColors.borderStrong, width: 1.5)
            : BorderSide.none,
      ),
      child: InkWell(
        borderRadius: AppRadius.buttonRadius,
        onTap: onTap,
        child: SizedBox(
          height: _kButtonHeight,
          child: Center(
            child: Text(
              label,
              style: AppText.bodyLarge.copyWith(
                fontWeight: FontWeight.w700,
                color: foreground,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
