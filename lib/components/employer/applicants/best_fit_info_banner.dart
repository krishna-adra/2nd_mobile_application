import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';

const int _kPicks = 10;

/// The blue note at the top of Best fit explaining how candidates are chosen.
/// The close button hides it for this visit.
class BestFitInfoBanner extends StatelessWidget {
  const BestFitInfoBanner({super.key, required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 6, 14),
      decoration: BoxDecoration(
        color: AppColors.primaryTint,
        borderRadius: AppRadius.controlRadius,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ExcludeSemantics(
            child: Icon(
              AppIcons.autoAwesome,
              size: 22,
              color: AppColors.primaryDark,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'How are these chosen?',
                  style: AppText.labelLarge.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primaryDark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'AI recommends the $_kPicks best-fit candidates for this job from the pool page (professionals who have not yet applied to this job)',
                  style: AppText.bodySmall.copyWith(
                    fontSize: 12,
                    height: 1.5,
                    color: AppColors.ink,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Dismiss',
            onPressed: onClose,
            constraints: const BoxConstraints.tightFor(width: 44, height: 44),
            icon: const Icon(
              AppIcons.close,
              size: 20,
              color: AppColors.primaryDark,
            ),
          ),
        ],
      ),
    );
  }
}
