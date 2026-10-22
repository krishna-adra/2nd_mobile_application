import 'package:flutter/material.dart';

import '../../../json/common/auth_json.dart';
import '../../../json/employer/post_job_json.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../common/fields/app_text_field.dart';
import '../../common/fields/field_requirement.dart';
import '../../common/fields/select_field.dart';
import '../../../utils/input_formatters.dart';

const double _kNumberWidth = 110;

/// Duration of a fixed-term job: a whole number and a unit (weeks, months,
/// years). Hidden for permanent jobs, which have no duration.
class PostDurationRow extends StatelessWidget {
  const PostDurationRow({
    super.key,
    required this.controller,
    required this.unitOptions,
    required this.unit,
    required this.onValueChanged,
    required this.onUnitChanged,
    this.errorText,
  });

  final TextEditingController controller;
  final List<String> unitOptions;
  final String unit;
  final ValueChanged<String> onValueChanged;
  final ValueChanged<String> onUnitChanged;

  /// One message for both halves; shown under the unit, with the number
  /// boxed red too (its own message line stays empty so the boxes align).
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final options = PostJobJson.asOptions(unitOptions);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: _kNumberWidth,
          child: AppTextField(
            controller: controller,
            label: 'Duration',
            requirement: FieldRequirement.required,
            hint: '0',
            errorText: errorText == null ? null : '',
            keyboardType: TextInputType.number,
            inputFormatters: const [DigitsOnlyFormatter()],
            onChanged: onValueChanged,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: SelectField(
            label: 'Unit',
            options: options,
            value: PostJobJson.optionFor(options, unit),
            errorText: errorText,
            onChanged: (Option? o) => onUnitChanged(o?.label ?? ''),
          ),
        ),
      ],
    );
  }
}
