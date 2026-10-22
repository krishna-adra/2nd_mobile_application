import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_text.dart';

const double _kHeight = 44;
const double _kBorderAlpha = 0.3;

/// The "Strong match" (thumb up, green) or "Not a match" (thumb down, red)
/// button on a best-fit card. Tinted at rest, solid once chosen ([isActive]).
class BestFitVoteButton extends StatelessWidget {
  const BestFitVoteButton({
    super.key,
    required this.isStrongMatch,
    required this.isActive,
    required this.onPressed,
  });

  final bool isStrongMatch;
  final bool isActive;

  /// Null disables the button (a candidate already marked "not a match").
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final accent = isStrongMatch ? AppColors.success : AppColors.error;
    final tint = isStrongMatch ? AppColors.successTint : AppColors.errorTint;
    final label = isStrongMatch ? 'Strong match' : 'Not a match';
    final foreground = isActive ? AppColors.white : accent;
    return Semantics(
      button: true,
      selected: isActive,
      enabled: onPressed != null,
      label: label,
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
            onTap: onPressed,
            child: Opacity(
              opacity: onPressed == null && !isActive ? 0.5 : 1,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    isStrongMatch ? AppIcons.thumbUp : AppIcons.thumbDown,
                    size: 18,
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
