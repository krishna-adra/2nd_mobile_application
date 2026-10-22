import 'package:flutter/material.dart';

import '../../../models/employer/employer_currency.dart';
import '../../../models/employer/employer_plan_rules.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/cards/surface_card.dart';
import 'employer_quantity_stepper.dart';

const double _kCardPadding = 18;
const String _kIncludedPlan = 'platinum';

/// "Plan options" of checkout: how many years to buy (subscriptions only) and
/// whether to add assisted search for some jobs.
class CheckoutOptionsCard extends StatelessWidget {
  const CheckoutOptionsCard({
    super.key,
    required this.planTitle,
    required this.rules,
    required this.currency,
    required this.years,
    required this.assistedJobs,
    required this.isAssistedAdded,
    required this.onYearsChanged,
    required this.onAssistedToggled,
    required this.onAssistedJobsChanged,
  });

  final String planTitle;
  final EmployerPlanRules rules;
  final EmployerCurrency currency;
  final int years;
  final int assistedJobs;
  final bool isAssistedAdded;
  final ValueChanged<int> onYearsChanged;
  final ValueChanged<bool> onAssistedToggled;
  final ValueChanged<int> onAssistedJobsChanged;

  @override
  Widget build(BuildContext context) {
    final price = currency.format(rules.assistedPrice);
    return SurfaceCard(
      padding: const EdgeInsets.all(_kCardPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(
              'Plan options',
              style: AppText.titleSmall.copyWith(
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (rules.isDurationEligible) ...[
            _LabelledStepper(
              label: 'Subscription duration (years)',
              stepper: EmployerQuantityStepper(
                value: years,
                min: rules.minYears,
                max: rules.maxYears,
                onChanged: onYearsChanged,
                label: 'subscription years',
              ),
            ),
            const SizedBox(height: 14),
          ],
          Material(
            color: AppColors.surface,
            borderRadius: AppRadius.controlRadius,
            child: CheckboxListTile(
              value: isAssistedAdded,
              onChanged: (value) => onAssistedToggled(value ?? false),
              shape: RoundedRectangleBorder(
                borderRadius: AppRadius.controlRadius,
              ),
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14),
              title: Text(
                'Add assisted search',
                style: AppText.bodyMedium.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
              subtitle: Text(
                '+ $price per job${planTitle.toLowerCase() == _kIncludedPlan ? '\nAnnual access to 2 assisted searches is included' : ''}',
                style: AppText.bodySmall.copyWith(color: AppColors.subtle),
              ),
            ),
          ),
          const SizedBox(height: 14),
          _LabelledStepper(
            label: 'Assisted search jobs',
            stepper: EmployerQuantityStepper(
              value: assistedJobs,
              min: rules.assistedMin,
              max: rules.assistedMax,
              onChanged: onAssistedJobsChanged,
              label: 'assisted search jobs',
            ),
          ),
        ],
      ),
    );
  }
}

class _LabelledStepper extends StatelessWidget {
  const _LabelledStepper({required this.label, required this.stepper});

  final String label;
  final Widget stepper;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: AppText.bodyMedium.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
            ),
          ),
        ),
        const SizedBox(width: 12),
        stepper,
      ],
    );
  }
}
