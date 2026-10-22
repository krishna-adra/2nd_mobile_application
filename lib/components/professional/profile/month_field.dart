import 'package:flutter/material.dart';

import '../../../models/common/json_read.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/fields/field_label.dart';
import '../../common/fields/field_requirement.dart';
import 'month_picker_sheet.dart';
import 'profile_field_shell.dart';

/// Month-and-year picker field. [value] and the callback use `YYYY-MM`.
class MonthField extends StatelessWidget {
  const MonthField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.errorText,
    this.placeholder = 'Month, year',
    this.isEnabled = true,
    this.requirement = FieldRequirement.none,
  });

  final String label;
  /// Required `*` / optional marker after the label.
  final FieldRequirement requirement;
  final String value;
  final ValueChanged<String> onChanged;
  final String? errorText;
  final String placeholder;
  final bool isEnabled;

  Future<void> _pick(BuildContext context) async {
    final picked = await MonthPickerSheet.show(context, initial: value);
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final hasValue = value.isNotEmpty;
    return Semantics(
      button: true,
      enabled: isEnabled,
      label:
          '${FieldLabel.semanticsFor(label, requirement)}, ${hasValue ? monthYear(value) : placeholder}',
      child: ExcludeSemantics(
        child: ProfileFieldShell(
          label: label,
          requirement: requirement,
          errorText: errorText,
          onTap: isEnabled ? () => _pick(context) : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text(
              hasValue ? monthYear(value) : placeholder,
              style: AppText.bodyLarge.copyWith(
                color: hasValue && isEnabled ? AppColors.ink : AppColors.faint,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
