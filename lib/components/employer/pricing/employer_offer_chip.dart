import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_text.dart';

/// Pink notice inside a plan card for the running year end offer.
class EmployerOfferChip extends StatelessWidget {
  const EmployerOfferChip({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.errorTint,
        borderRadius: AppRadius.controlRadius,
      ),
      child: Row(
        children: [
          const ExcludeSemantics(
            child: Icon(
              AppIcons.celebration,
              size: 18,
              color: AppColors.actionDark,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: AppText.labelLarge.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.actionDark,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
