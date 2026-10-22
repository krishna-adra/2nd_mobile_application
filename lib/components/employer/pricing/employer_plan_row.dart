import 'package:flutter/material.dart';

import '../../../models/employer/employer_currency.dart';
import '../../../models/employer/employer_pricing_plan.dart';
import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_text.dart';
import '../../../stylesheet/app_radius.dart';
import '../../common/cards/surface_card.dart';
import '../../common/chips/meta_pill.dart';
import 'employer_plan_icon.dart';

const double _kTile = 48;
const double _kTileRadius = 14;

/// Compact card of a plan that is not selected: icon, name, price and a short
/// summary. Tapping it selects the plan; the running plan is outlined in green with a pill.
class EmployerPlanRow extends StatelessWidget {
  const EmployerPlanRow({
    super.key,
    required this.plan,
    required this.currency,
    required this.onTap,
    this.isCurrent = false,
  });

  final EmployerPricingPlan plan;
  final EmployerCurrency currency;
  final VoidCallback onTap;
  final bool isCurrent;

  @override
  Widget build(BuildContext context) {
    final price = '${plan.priceFor(currency)}${plan.unitFor(currency)}';
    return Semantics(
      button: true,
      label: '${plan.title} plan, $price${isCurrent ? ', current plan' : ''}',
      excludeSemantics: true,
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          borderRadius: AppRadius.cardRadius,
          border: isCurrent
              ? Border.all(color: AppColors.success, width: 2)
              : null,
        ),
        child: SurfaceCard(
          onTap: onTap,
          child: Row(
            children: [
              Container(
                width: _kTile,
                height: _kTile,
                decoration: BoxDecoration(
                  color: AppColors.primaryTint,
                  borderRadius: BorderRadius.circular(_kTileRadius),
                ),
                child: Icon(
                  employerPlanIcon(plan.iconKey),
                  size: 26,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      plan.title,
                      style: AppText.titleSmall.copyWith(height: 1.35),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      price,
                      style: AppText.bodyMedium.copyWith(
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      plan.summary,
                      style: AppText.bodySmall.copyWith(height: 1.4),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (isCurrent)
                const MetaPill(
                  label: 'Current plan',
                  background: AppColors.successTint,
                  foreground: AppColors.success,
                )
              else
                const Icon(
                  AppIcons.chevronRight,
                  size: 24,
                  color: AppColors.muted,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
