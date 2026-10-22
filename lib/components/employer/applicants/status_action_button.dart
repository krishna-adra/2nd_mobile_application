import 'package:flutter/material.dart';

import '../../../models/employer/status_action.dart';
import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_text.dart';

const double _kHeight = 44;
const double _kSpinner = 18;
const double _kBorderAlpha = 0.3;

/// The 44px Shortlist or Reject button. Tinted at rest, solid once the
/// decision is made ([isActive]); shows a spinner while [isBusy] and is only
/// dimmed and inert while [isDisabled] (its sibling is busy).
class StatusActionButton extends StatelessWidget {
  const StatusActionButton({
    super.key,
    required this.action,
    required this.isActive,
    required this.onPressed,
    this.semanticName = '',
    this.isBusy = false,
    this.isDisabled = false,
  });

  final StatusAction action;
  final bool isActive;
  final VoidCallback? onPressed;

  /// The applicant's name, for the screen reader ("Shortlist Priya Nair").
  final String semanticName;
  final bool isBusy;
  final bool isDisabled;

  @override
  Widget build(BuildContext context) {
    final isShortlist = action == StatusAction.shortlist;
    final accent = isShortlist ? AppColors.success : AppColors.error;
    final tint = isShortlist ? AppColors.successTint : AppColors.errorTint;
    final label = isShortlist
        ? (isActive ? 'Shortlisted' : 'Shortlist')
        : (isActive ? 'Rejected' : 'Reject');
    final foreground = isActive ? AppColors.white : accent;
    final spoken = isActive
        ? 'Undo $label $semanticName'
        : '$label $semanticName';
    return Semantics(
      button: true,
      enabled: onPressed != null && !isBusy && !isDisabled,
      label: spoken.trim(),
      excludeSemantics: true,
      child: SizedBox(
        height: _kHeight,
        child: Material(
          color: isActive ? accent : tint,
          shape: RoundedRectangleBorder(
            borderRadius: AppRadius.buttonRadius,
            side: isActive
                ? BorderSide.none
                : BorderSide(color: accent.withValues(alpha: _kBorderAlpha)),
          ),
          child: InkWell(
            customBorder: RoundedRectangleBorder(
              borderRadius: AppRadius.buttonRadius,
            ),
            onTap: isBusy || isDisabled ? null : onPressed,
            child: Center(
              child: isBusy
                  ? SizedBox(
                      width: _kSpinner,
                      height: _kSpinner,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: foreground,
                      ),
                    )
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isShortlist ? AppIcons.check : AppIcons.close,
                          size: 20,
                          color: foreground,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            label,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.labelLarge.copyWith(
                              fontSize: 13,
                              color: foreground,
                            ),
                          ),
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
