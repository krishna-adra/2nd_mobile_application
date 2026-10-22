import 'package:flutter/material.dart';

import '../../../json/common/auth_json.dart';
import '../../../json/employer/post_job_json.dart';
import '../../../models/employer/job_form.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/fields/field_requirement.dart';
import '../../common/fields/app_text_field.dart';
import '../../common/fields/select_field.dart';
import 'post_choice_group.dart';

const double _kCurrencyWidth = 124;

/// Compensation: Paid or Volunteer Role, and for paid roles the currency and
/// a free-text pay range shared with candidates.
class PostPaySection extends StatelessWidget {
  const PostPaySection({
    super.key,
    required this.compensations,
    required this.currencies,
    required this.isPaid,
    required this.currency,
    required this.amountController,
    required this.onPaidChanged,
    required this.onCurrencyChanged,
    required this.onAmountChanged,
    this.paidError,
    this.amountError,
  });

  final List<String> compensations;
  final List<String> currencies;
  final String isPaid;
  final String currency;
  final TextEditingController amountController;
  final ValueChanged<String> onPaidChanged;
  final ValueChanged<String> onCurrencyChanged;
  final ValueChanged<String> onAmountChanged;
  final String? paidError;
  final String? amountError;

  @override
  Widget build(BuildContext context) {
    final options = PostJobJson.asOptions(currencies);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PostChoiceGroup(
          label: 'Compensation',
          requirement: FieldRequirement.required,
          options: compensations,
          value: isPaid,
          errorText: paidError,
          onChanged: onPaidChanged,
        ),
        if (isPaid == kPaidLabel) ...[
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: _kCurrencyWidth,
                child: SelectField(
                  label: 'Currency',
                  requirement: FieldRequirement.required,
                  hint: 'Select',
                  options: options,
                  value: PostJobJson.optionFor(options, currency),
                  errorText: amountError == null ? null : '',
                  onChanged: (Option? o) => onCurrencyChanged(o?.label ?? ''),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: AppTextField(
                  controller: amountController,
                  label: 'Pay details',
                  requirement: FieldRequirement.required,
                  hint: currency == 'INR'
                      ? '₹20 Lakh – ₹30 Lakh'
                      : r'$50 - $100 per hour',
                  errorText: amountError,
                  onChanged: onAmountChanged,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Shared with candidates. Improve matching by entering a pay range and any commission or bonuses.',
            style: AppText.bodySmall.copyWith(
              fontWeight: FontWeight.w500,
              color: AppColors.subtle,
            ),
          ),
        ],
      ],
    );
  }
}
