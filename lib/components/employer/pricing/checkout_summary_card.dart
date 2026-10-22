import 'package:flutter/material.dart';

import '../../../models/employer/employer_checkout_quote.dart';
import '../../../models/employer/employer_currency.dart';
import '../../../models/employer/employer_plan_rules.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/cards/surface_card.dart';

const double _kCardPadding = 18;

/// "Payment summary" of checkout: plan amount, discount, assisted search, GST
/// and the total, computed by [EmployerCheckoutQuote].
class CheckoutSummaryCard extends StatelessWidget {
  const CheckoutSummaryCard({
    super.key,
    required this.planTitle,
    required this.rules,
    required this.quote,
    required this.currency,
  });

  final String planTitle;
  final EmployerPlanRules rules;
  final EmployerCheckoutQuote quote;
  final EmployerCurrency currency;

  String get _planLabel {
    if (!rules.isDurationEligible) return '$planTitle, one time';
    return '$planTitle, ${quote.years} ${quote.years == 1 ? 'year' : 'years'}';
  }

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      padding: const EdgeInsets.all(_kCardPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              'Payment summary',
              style: AppText.titleSmall.copyWith(
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 6),
          _Line(label: _planLabel, amount: currency.format(quote.planAmount)),
          if (quote.discount > 0)
            _Line(
              label: 'Discount (${rules.discountPercent}%)',
              amount: '- ${currency.format(quote.discount)}',
            ),
          if (quote.assistedJobs > 0)
            _Line(
              label:
                  'Assisted search, ${quote.assistedJobs} ${quote.assistedJobs == 1 ? 'job' : 'jobs'}',
              amount: currency.format(quote.assistedAmount),
            ),
          if (quote.gst > 0)
            _Line(
              label: 'GST (${quote.gstPercentage}%)',
              amount: currency.format(quote.gst),
            ),
          const SizedBox(height: 6),
          const Divider(height: 1, color: AppColors.border),
          _Line(
            label: 'Total',
            amount: currency.format(quote.total),
            isTotal: true,
          ),
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({
    required this.label,
    required this.amount,
    this.isTotal = false,
  });

  final String label;
  final String amount;
  final bool isTotal;

  @override
  Widget build(BuildContext context) {
    final size = isTotal ? 16.0 : 14.0;
    final weight = isTotal ? FontWeight.w800 : FontWeight.w600;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: AppText.bodyMedium.copyWith(
                fontSize: size,
                fontWeight: weight,
                color: isTotal ? AppColors.ink : AppColors.subtle,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            amount,
            style: AppText.bodyMedium.copyWith(
              fontSize: size,
              fontWeight: weight,
              color: AppColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}
