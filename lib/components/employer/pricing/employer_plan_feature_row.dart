import 'package:flutter/material.dart';

import '../../../models/employer/employer_pricing_plan.dart';
import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_text.dart';

/// One tick-marked line of a plan card with an optional grey note.
class EmployerPlanFeatureRow extends StatelessWidget {
  const EmployerPlanFeatureRow({super.key, required this.feature});

  final EmployerPlanFeature feature;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ExcludeSemantics(
            child: Icon(
              AppIcons.checkCircle,
              size: 22,
              color: AppColors.action,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  feature.title,
                  style: AppText.bodyLarge.copyWith(
                    fontWeight: FontWeight.w700,
                    height: 1.4,
                  ),
                ),
                if (feature.note.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    feature.note,
                    style: AppText.bodyMedium.copyWith(
                      fontSize: 12,
                      height: 1.55,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
