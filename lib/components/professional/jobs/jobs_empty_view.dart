import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import 'job_action_button.dart';

const double _kCircle = 128;
const double _kBadgeSize = 36;
const double _kIcon = 56;

/// Centered illustration, title, message and an optional button, for a list
/// with nothing to show (no matches, no saved jobs, nothing applied yet).
class JobsEmptyView extends StatelessWidget {
  const JobsEmptyView({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.actionIcon,
    this.onAction,
    this.actionStyle = JobActionStyle.outline,
    this.tint = AppColors.errorTint,
    this.iconColor = AppColors.error,
    this.badgeIcon,
    this.circleSize = _kCircle,
    this.buttonHeight = kJobButtonHeight,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final IconData? actionIcon;
  final VoidCallback? onAction;

  final JobActionStyle actionStyle;
  final Color tint;
  final Color iconColor;

  /// Small round badge on the illustration's top right (the heart on saved jobs).
  final IconData? badgeIcon;
  final double circleSize;
  final double buttonHeight;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xl + AppSpacing.xs,
          vertical: AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ExcludeSemantics(
              child: SizedBox(
                width: circleSize,
                height: circleSize,
                child: Stack(
                  children: [
                    Container(
                      width: circleSize,
                      height: circleSize,
                      decoration: BoxDecoration(
                        color: tint,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(icon, size: _kIcon, color: iconColor),
                    ),
                    if (badgeIcon != null)
                      Positioned(
                        right: AppSpacing.xxs,
                        top: 10,
                        child: Container(
                          width: _kBadgeSize,
                          height: _kBadgeSize,
                          decoration: const BoxDecoration(
                            color: AppColors.errorTint,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            badgeIcon,
                            size: 18,
                            color: AppColors.error,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Semantics(
              header: true,
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: AppText.titleLarge,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppText.bodyMedium.copyWith(fontSize: 14, height: 1.55),
            ),
            if (actionLabel != null) ...[
              const SizedBox(height: AppSpacing.lg - 2),
              JobActionButton(
                height: buttonHeight,
                label: actionLabel!,
                icon: actionIcon,
                style: actionStyle,
                onPressed: onAction,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
