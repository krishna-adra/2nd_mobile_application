import 'package:flutter/material.dart';

import '../../../models/employer/employer_currency.dart';
import '../../../models/employer/employer_pricing_plan.dart';
import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_text.dart';
import 'employer_offer_chip.dart';
import 'employer_plan_feature_row.dart';

const double _kCardRadius = 24;
const double _kBorderWidth = 2;
const double _kGlowAlpha = 0.12;
const double _kBandLetterSpacing = 1;

/// The selected plan in full: optional orange band, name, price, the year end
/// offer and the feature list. Outlined in orange while it carries a band.
class EmployerPlanCard extends StatelessWidget {
  const EmployerPlanCard({
    super.key,
    required this.plan,
    required this.currency,
    this.band = '',
    this.offerLabel = '',
    this.isCurrent = false,
  });

  final EmployerPricingPlan plan;
  final EmployerCurrency currency;

  /// Text of the orange band; empty for no band.
  final String band;

  /// Text of the year end offer chip; empty for none.
  final String offerLabel;

  /// Whether the band reports the running plan (shows a tick instead of a star).
  final bool isCurrent;

  @override
  Widget build(BuildContext context) {
    final hasBand = band.isNotEmpty;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(_kCardRadius),
      side: BorderSide(
        color: hasBand ? AppColors.action : AppColors.border,
        width: _kBorderWidth,
      ),
    );
    return DecoratedBox(
      decoration: ShapeDecoration(
        shape: shape,
        shadows: [
          BoxShadow(
            color: AppColors.action.withValues(
              alpha: hasBand ? _kGlowAlpha : 0,
            ),
            blurRadius: 32,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Material(
        color: AppColors.white,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (hasBand) _Band(label: band, isCurrent: isCurrent),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      plan.title,
                      style: AppText.titleLarge.copyWith(letterSpacing: -0.3),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text.rich(
                    TextSpan(
                      text: plan.priceFor(currency),
                      children: [
                        TextSpan(
                          text: plan.unitFor(currency),
                          style: AppText.bodyMedium.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                    style: AppText.displaySmall.copyWith(letterSpacing: -0.6),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    plan.billing,
                    style: AppText.bodySmall.copyWith(height: 1.4),
                  ),
                  if (plan.tagline.isNotEmpty)
                    Text(
                      plan.tagline,
                      style: AppText.bodySmall.copyWith(height: 1.4),
                    ),
                  if (offerLabel.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    EmployerOfferChip(label: offerLabel),
                  ],
                  const SizedBox(height: 16),
                  const Divider(height: 1, color: AppColors.border),
                  for (final feature in plan.features)
                    EmployerPlanFeatureRow(feature: feature),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Band extends StatelessWidget {
  const _Band({required this.label, required this.isCurrent});

  final String label;
  final bool isCurrent;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.action,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Row(
          children: [
            ExcludeSemantics(
              child: Icon(
                isCurrent ? AppIcons.checkCircle : AppIcons.star,
                size: 18,
                color: AppColors.white,
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label.toUpperCase(),
                style: AppText.bodySmall.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: _kBandLetterSpacing,
                  color: AppColors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
