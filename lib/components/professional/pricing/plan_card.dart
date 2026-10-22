import 'package:flutter/material.dart';

import '../../../models/professional/plan_feature.dart';
import '../../../models/professional/pricing_plan.dart';
import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_text.dart';

const double _kCardRadius = 24;
const double _kBorderWidth = 2;
const double _kGlowAlpha = 0.12;
const double _kBandLetterSpacing = 1;
const double _kChipRadius = 13;

/// A plan's feature list on a white card. The active or most popular plan gets
/// an orange outline and a band on top ("Current plan · 12 days left" or
/// "Most popular").
class PlanCard extends StatelessWidget {
  const PlanCard({
    super.key,
    required this.plan,
    this.isCurrent = false,
    this.remainingDays = 0,
    this.statusLabel = '',
  });

  final PricingPlan plan;
  final bool isCurrent;
  final int remainingDays;

  /// Status chip in the band of the current plan ("Active"); empty hides it.
  final String statusLabel;

  String? get _badge {
    if (isCurrent) {
      return remainingDays > 0
          ? 'Current plan · $remainingDays days left'
          : 'Current plan';
    }
    return plan.isPopular ? 'Most popular' : null;
  }

  @override
  Widget build(BuildContext context) {
    final badge = _badge;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(_kCardRadius),
      side: BorderSide(
        color: badge == null ? AppColors.border : AppColors.action,
        width: _kBorderWidth,
      ),
    );
    return DecoratedBox(
      decoration: ShapeDecoration(
        shape: shape,
        shadows: [
          BoxShadow(
            color: AppColors.action.withValues(
              alpha: badge == null ? 0 : _kGlowAlpha,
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
            if (badge != null)
              _Band(
                label: badge,
                isCurrent: isCurrent,
                statusLabel: isCurrent ? statusLabel : '',
              ),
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
                  const SizedBox(height: 16),
                  const Divider(height: 1, color: AppColors.border),
                  for (final feature in plan.features)
                    _FeatureRow(feature: feature),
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
  const _Band({
    required this.label,
    required this.isCurrent,
    required this.statusLabel,
  });

  final String label;
  final bool isCurrent;
  final String statusLabel;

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
            Expanded(
              child: Text(
                label.toUpperCase(),
                style: AppText.bodySmall.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: _kBandLetterSpacing,
                  color: AppColors.white,
                ),
              ),
            ),
            if (statusLabel.isNotEmpty) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: AppColors.successTint,
                  borderRadius: BorderRadius.circular(_kChipRadius),
                ),
                child: Text(
                  statusLabel,
                  style: AppText.bodySmall.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.success,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  const _FeatureRow({required this.feature});

  final PlanFeature feature;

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
                  feature.name,
                  style: AppText.bodyLarge.copyWith(
                    fontWeight: FontWeight.w700,
                    height: 1.4,
                  ),
                ),
                if (feature.description.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    feature.description,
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
