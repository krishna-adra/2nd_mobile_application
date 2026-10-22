import 'package:flutter/material.dart';

import '../../../models/employer/employer_subscription.dart';
import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/chips/meta_pill.dart';

const double _kIconTile = 40;
const double _kBorderWidth = 1;

/// Notice at the top of the pricing page (board App-Emp-Pricing): the plan the
/// employer is on, a status chip (Active, Trial, Cancelled, Expired), the end
/// date and what is left of posts and assisted searches.
class EmployerPlanStatusBanner extends StatelessWidget {
  const EmployerPlanStatusBanner({
    super.key,
    required this.subscription,
    this.now,
  });

  final EmployerSubscription subscription;

  /// Clock for the end date; tests pass a fixed one.
  final DateTime? now;

  ({Color tint, Color tone}) get _colors => switch (subscription.state) {
    EmployerPlanState.active => (
      tint: AppColors.successTint,
      tone: AppColors.success,
    ),
    EmployerPlanState.trial => (
      tint: AppColors.primaryTint,
      tone: AppColors.primaryDark,
    ),
    EmployerPlanState.cancelled => (
      tint: AppColors.warningTint,
      tone: AppColors.warning,
    ),
    _ => (tint: AppColors.errorTint, tone: AppColors.error),
  };

  String get _daysLine {
    final days = subscription.remainingDays;
    if (!subscription.isRunning || days <= 0) return '';
    return ' · $days ${days == 1 ? 'day' : 'days'} left';
  }

  @override
  Widget build(BuildContext context) {
    final colors = _colors;
    final jobs = subscription.jobsLeft;
    final assisted = subscription.assistedLeft;
    final status = subscription.statusLine(now: now);
    return Semantics(
      container: true,
      label: '${subscription.plan} plan, ${subscription.state.label}. $status',
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: colors.tint,
          borderRadius: AppRadius.cardRadius,
          border: Border.all(color: colors.tone, width: _kBorderWidth),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: _kIconTile,
                  height: _kIconTile,
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: AppRadius.controlRadius,
                  ),
                  child: ExcludeSemantics(
                    child: Icon(
                      AppIcons.workspace,
                      size: 22,
                      color: colors.tone,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Your plan',
                        style: AppText.bodySmall.copyWith(color: colors.tone),
                      ),
                      Text(subscription.plan, style: AppText.titleMedium),
                    ],
                  ),
                ),
                MetaPill(
                  label: subscription.state.label,
                  background: AppColors.white,
                  foreground: colors.tone,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              '$status$_daysLine',
              style: AppText.labelLarge.copyWith(
                fontWeight: FontWeight.w700,
                color: colors.tone,
              ),
            ),
            if (jobs != null && assisted != null && subscription.isRunning) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Job posts left: $jobs · Assisted searches left: $assisted',
                style: AppText.bodySmall.copyWith(color: AppColors.subtle),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
