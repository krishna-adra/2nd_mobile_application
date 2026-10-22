import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_text.dart';

const double _kIconSize = 20;
const double _kGap = 10;

/// A short note in a tinted box with a leading icon: amber for a warning,
/// blue for a hint.
class HomeNoticeBanner extends StatelessWidget {
  const HomeNoticeBanner({
    super.key,
    required this.text,
    this.icon = AppIcons.info,
    this.isWarning = true,
  });

  final String text;
  final IconData icon;

  /// Amber (a consequence the user should know) rather than blue (a tip).
  final bool isWarning;

  @override
  Widget build(BuildContext context) {
    final background = isWarning
        ? AppColors.warningTint
        : AppColors.primaryTint;
    final iconColor = isWarning ? AppColors.warning : AppColors.navy;
    final textColor = isWarning ? AppColors.ink : AppColors.navy;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: background,
        borderRadius: AppRadius.controlRadius,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(
            child: Icon(icon, size: _kIconSize, color: iconColor),
          ),
          const SizedBox(width: _kGap),
          Expanded(
            child: Text(
              text,
              style: AppText.labelLarge.copyWith(
                fontWeight: FontWeight.w600,
                height: 1.45,
                color: textColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
