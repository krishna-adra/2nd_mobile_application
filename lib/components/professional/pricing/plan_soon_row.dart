import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/cards/surface_card.dart';
import '../../common/chips/meta_pill.dart';

/// Compact card for a plan whose details are not open yet (Platinum).
class PlanSoonRow extends StatelessWidget {
  const PlanSoonRow({super.key, required this.title, required this.onTap});

  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      padding: const EdgeInsets.all(18),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.primaryTint,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const ExcludeSemantics(
              child: Icon(AppIcons.diamond, size: 26, color: AppColors.primary),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppText.titleSmall.copyWith(height: 1.35)),
                const SizedBox(height: 2),
                Text(
                  'Details coming soon',
                  style: AppText.bodySmall.copyWith(height: 1.4),
                ),
              ],
            ),
          ),
          const MetaPill(
            label: 'Soon',
            background: AppColors.warningTint,
            foreground: AppColors.warning,
          ),
        ],
      ),
    );
  }
}
