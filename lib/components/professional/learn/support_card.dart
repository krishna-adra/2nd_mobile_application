import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/cards/surface_card.dart';

const double _kIconBox = 44;
const double _kButtonHeight = 44;

/// "Still stuck?" card with a Contact action.
class SupportCard extends StatelessWidget {
  const SupportCard({super.key, required this.onContact});

  final VoidCallback onContact;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      child: Row(
        children: [
          Container(
            width: _kIconBox,
            height: _kIconBox,
            decoration: BoxDecoration(
              color: AppColors.primaryTint,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              AppIcons.support,
              size: 22,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Still stuck?', style: AppText.titleSmall),
                Text(
                  'Reach the 2nd Careers support team.',
                  style: AppText.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Material(
            color: AppColors.primaryTint,
            borderRadius: AppRadius.controlRadius,
            child: InkWell(
              borderRadius: AppRadius.controlRadius,
              onTap: onContact,
              child: Container(
                height: _kButtonHeight,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                alignment: Alignment.center,
                child: Text(
                  'Contact',
                  style: AppText.labelLarge.copyWith(
                    fontSize: 13,
                    color: AppColors.primaryDark,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
