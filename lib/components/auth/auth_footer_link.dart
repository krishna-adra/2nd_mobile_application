import 'package:flutter/material.dart';

import '../../stylesheet/app_colors.dart';
import '../../stylesheet/app_spacing.dart';
import '../../stylesheet/app_text.dart';

const double _kLinkHeight = 44;

/// Centered "prompt + link" line under the primary button, for example
/// "Remembered it? Sign in". Keeps a 44px touch target.
class AuthFooterLink extends StatelessWidget {
  const AuthFooterLink({
    super.key,
    required this.prompt,
    required this.action,
    required this.onPressed,
    this.actionColor = AppColors.heading,
  });

  final String prompt;
  final String action;
  final VoidCallback? onPressed;
  final Color actionColor;

  @override
  Widget build(BuildContext context) {
    final base = AppText.bodyMedium.copyWith(color: AppColors.muted);
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xxs),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSpacing.xs),
        onTap: onPressed,
        child: SizedBox(
          height: _kLinkHeight,
          child: Center(
            child: Text.rich(
              TextSpan(
                text: '$prompt ',
                children: [
                  TextSpan(
                    text: action,
                    style: base.copyWith(
                      fontWeight: FontWeight.w800,
                      color: actionColor,
                    ),
                  ),
                ],
              ),
              textAlign: TextAlign.center,
              style: base,
            ),
          ),
        ),
      ),
    );
  }
}
