import 'package:flutter/material.dart';

import '../../../stylesheet/app_spacing.dart';
import '../../common/fields/field_requirement.dart';
import 'post_choice_chip.dart';
import 'post_error_text.dart';
import 'post_field_label.dart';

/// A label over a wrapping row of [PostChoiceChip]s: pick one of [options].
/// Tapping the chosen one again clears it when [isClearable] (optional fields).
class PostChoiceGroup extends StatelessWidget {
  const PostChoiceGroup({
    super.key,
    required this.label,
    required this.options,
    required this.value,
    required this.onChanged,
    this.requirement = FieldRequirement.none,
    this.errorText,
    this.isClearable = false,
  });

  final String label;
  final List<String> options;
  final String value;
  final ValueChanged<String> onChanged;
  final FieldRequirement requirement;
  final String? errorText;
  final bool isClearable;

  void _handleTap(String option) =>
      onChanged(isClearable && option == value ? '' : option);

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PostFieldLabel(label: label, requirement: requirement),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final option in options)
                PostChoiceChip(
                  label: option,
                  isSelected: option == value,
                  onTap: () => _handleTap(option),
                ),
            ],
          ),
          if (errorText != null) PostErrorText(errorText!),
        ],
      ),
    );
  }
}
