import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';

const double _kButtonHeight = 48;
const double _kLinkHeight = 44;
const String kPreparingFile = 'Preparing your file...';

/// "Build it with Navi": a brand-coloured text link with a 44px tap area.
class ResumeLink extends StatelessWidget {
  const ResumeLink({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    link: true,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: _kLinkHeight),
        child: Align(
          alignment: Alignment.centerLeft,
          widthFactor: 1,
          child: Text(
            label,
            style: AppText.bodyMedium.copyWith(
              color: AppColors.primaryDark,
              fontWeight: FontWeight.w700,
              decoration: TextDecoration.underline,
            ),
          ),
        ),
      ),
    ),
  );
}

/// The small "i" note under a tab ("Replaced each time you generate a new one").
class ResumeTabNote extends StatelessWidget {
  const ResumeTabNote(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.sm),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const ExcludeSemantics(
          child: Icon(AppIcons.info, size: 16, color: AppColors.subtle),
        ),
        const SizedBox(width: 6),
        Expanded(child: Text(text, style: AppText.bodySmall)),
      ],
    ),
  );
}

/// Full-width or compact download button. While [isBusy] it shows a spinner
/// and "Preparing your file..." (only the clicked button; the others just
/// ignore taps while [onPressed] is null).
class ResumeDownloadButton extends StatelessWidget {
  const ResumeDownloadButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isBusy = false,
    this.isPrimary = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isBusy;
  final bool isPrimary;

  @override
  Widget build(BuildContext context) {
    final fg = isPrimary ? AppColors.white : AppColors.ink;
    return Semantics(
      button: true,
      label: isBusy ? kPreparingFile : label,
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
          onTap: isBusy ? null : onPressed,
          child: Container(
            constraints: const BoxConstraints(minHeight: _kButtonHeight),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.xs,
            ),
            alignment: Alignment.center,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isBusy) ...[
                  SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2, color: fg),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                ],
                Flexible(
                  child: Text(
                    isBusy ? kPreparingFile : label,
                    textAlign: TextAlign.center,
                    style: AppText.bodyMedium.copyWith(
                      fontWeight: FontWeight.w700,
                      color: fg,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A file tile icon in the brand tint (PDF).
class ResumePdfBadge extends StatelessWidget {
  const ResumePdfBadge({super.key});

  @override
  Widget build(BuildContext context) => Container(
    width: 44,
    height: 44,
    decoration: BoxDecoration(
      color: AppColors.primaryTint,
      borderRadius: BorderRadius.circular(14),
    ),
    child: const ExcludeSemantics(
      child: Icon(AppIcons.pdf, size: 24, color: AppColors.primary),
    ),
  );
}
