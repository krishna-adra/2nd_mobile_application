import 'package:flutter/material.dart';

import '../../../models/employer/employer_pricing_plan.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/cards/surface_card.dart';
import 'employer_plan_icon.dart';

const double _kTile = 44;
const double _kTileRadius = 12;
const double _kCardPadding = 18;
const double _kLinkHeight = 44;

/// The plan being bought, at the top of checkout, with a link back to the
/// plan list.
class CheckoutPlanCard extends StatelessWidget {
  const CheckoutPlanCard({
    super.key,
    required this.plan,
    required this.onChange,
  });

  final EmployerPricingPlan plan;
  final VoidCallback onChange;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      padding: const EdgeInsets.all(_kCardPadding),
      child: Row(
        children: [
          Container(
            width: _kTile,
            height: _kTile,
            decoration: BoxDecoration(
              color: AppColors.errorTint,
              borderRadius: BorderRadius.circular(_kTileRadius),
            ),
            child: ExcludeSemantics(
              child: Icon(
                employerPlanIcon(plan.iconKey),
                size: 24,
                color: AppColors.actionDark,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${plan.title} plan',
                  style: AppText.titleSmall.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  plan.billing,
                  style: AppText.bodyMedium.copyWith(
                    fontSize: 12,
                    color: AppColors.muted,
                  ),
                ),
              ],
            ),
          ),
          InkWell(
            onTap: onChange,
            child: SizedBox(
              height: _kLinkHeight,
              child: Center(
                child: Text(
                  'Change',
                  style: AppText.labelLarge.copyWith(
                    fontWeight: FontWeight.w800,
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
