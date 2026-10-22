import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_text.dart';

/// Blue notice at the top of Upgrade ("You’re on the Basic plan") with an
/// optional status [chip] on the right (green "Active").
class PlanInfoBanner extends StatelessWidget {
  const PlanInfoBanner({super.key, required this.message, this.chip});

  final String message;
  final Widget? chip;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.primaryTint,
        borderRadius: AppRadius.controlRadius,
      ),
      child: Row(
        children: [
          const ExcludeSemantics(
            child: Icon(
              AppIcons.infoFilled,
              size: 20,
              color: AppColors.primaryDark,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: AppText.labelLarge.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.primaryDark,
              ),
            ),
          ),
          if (chip != null) ...[const SizedBox(width: 10), chip!],
        ],
      ),
    );
  }
}
