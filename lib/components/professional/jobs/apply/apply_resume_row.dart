import 'package:flutter/material.dart';

import '../../../../public/app_icons.dart';
import '../../../../stylesheet/app_colors.dart';
import '../../../../stylesheet/app_radius.dart';
import '../../../../stylesheet/app_spacing.dart';
import '../../../../stylesheet/app_text.dart';

/// One selectable resume in the apply sheet (web: `ResumeChoiceRow`): a radio,
/// the details and optional View / Download actions. A disabled row is greyed
/// out and ignores taps.
class ApplyResumeRow extends StatelessWidget {
  const ApplyResumeRow({
    super.key,
    required this.title,
    required this.checked,
    required this.onSelect,
    this.subtitle = '',
    this.warning = '',
    this.disabled = false,
    this.onView,
    this.onDownload,
  });

  final String title;
  final String subtitle;

  /// Red line under the details, e.g. why the resume cannot be used.
  final String warning;
  final bool checked;
  final bool disabled;
  final VoidCallback onSelect;
  final VoidCallback? onView;
  final VoidCallback? onDownload;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: disabled ? 0.55 : 1,
      child: Semantics(
        button: true,
        enabled: !disabled,
        selected: checked,
        child: Material(
          color: checked ? AppColors.primaryTint : AppColors.white,
          shape: RoundedRectangleBorder(
            borderRadius: AppRadius.controlRadius,
            side: BorderSide(
              color: checked ? AppColors.primary : AppColors.borderStrong,
            ),
          ),
          child: InkWell(
            borderRadius: AppRadius.controlRadius,
            onTap: disabled ? null : onSelect,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ExcludeSemantics(
                    child: Icon(
                      checked ? AppIcons.radioOn : AppIcons.radioOff,
                      color: checked ? AppColors.primary : AppColors.muted,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: AppText.bodyMedium.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (subtitle.isNotEmpty)
                          Text(
                            subtitle,
                            style: AppText.bodySmall.copyWith(
                              color: AppColors.muted,
                            ),
                          ),
                        if (warning.isNotEmpty)
                          Text(
                            warning,
                            style: AppText.bodySmall.copyWith(
                              color: AppColors.error,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (onView != null)
                    IconButton(
                      tooltip: 'View',
                      onPressed: onView,
                      icon: const Icon(AppIcons.visibility, size: 22),
                    ),
                  if (onDownload != null)
                    IconButton(
                      tooltip: 'Download',
                      onPressed: onDownload,
                      icon: const Icon(AppIcons.download, size: 22),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
