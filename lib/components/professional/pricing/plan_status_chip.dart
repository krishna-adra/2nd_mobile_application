import 'package:flutter/material.dart';

import '../../../models/professional/professional_plan.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_text.dart';

const double _kChipHeight = 26;
const double _kDotSize = 8;

/// Tone (tint and ink) of a plan state: green active, amber cancelled, red expired.
({Color tint, Color tone}) planStateColors(ProfessionalPlanState state) =>
    switch (state) {
      ProfessionalPlanState.active => (
        tint: AppColors.successTint,
        tone: AppColors.success,
      ),
      ProfessionalPlanState.cancelled => (
        tint: AppColors.warningTint,
        tone: AppColors.warning,
      ),
      _ => (tint: AppColors.errorTint, tone: AppColors.error),
    };

/// Pill with a status dot: "Basic plan · Active" in the drawer and on the
/// profile header. Set [label] to show other text (the pricing tab uses "Active").
class PlanStatusChip extends StatelessWidget {
  const PlanStatusChip({super.key, required this.plan, this.label});

  final ProfessionalPlan plan;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final colors = planStateColors(plan.state);
    final text = label ?? plan.badgeLabel;
    return Semantics(
      container: true,
      label: text,
      excludeSemantics: true,
      child: Container(
        height: _kChipHeight,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: colors.tint,
          borderRadius: BorderRadius.circular(_kChipHeight / 2),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: _kDotSize,
              height: _kDotSize,
              decoration: BoxDecoration(
                color: colors.tone,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              text,
              style: AppText.bodySmall.copyWith(
                fontWeight: FontWeight.w700,
                color: colors.tone,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
