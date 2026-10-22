import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/fields/field_requirement.dart';
import 'profile_field_shell.dart';

/// Single-choice dropdown of plain strings, in the profile edit style.
class ProfileSelectField extends StatelessWidget {
  const ProfileSelectField({
    super.key,
    required this.label,
    required this.options,
    required this.value,
    required this.onChanged,
    this.errorText,
    this.isEnabled = true,
    this.requirement = FieldRequirement.none,
  });

  final String label;
  /// Required `*` / optional marker after the label.
  final FieldRequirement requirement;
  final List<String> options;
  final String? value;
  final ValueChanged<String?> onChanged;
  final String? errorText;
  final bool isEnabled;

  @override
  Widget build(BuildContext context) {
    final selected = options.contains(value) ? value : null;
    return ProfileFieldShell(
      label: label,
      requirement: requirement,
      errorText: errorText,
      child: DropdownButton<String>(
        value: selected,
        isExpanded: true,
        underline: const SizedBox.shrink(),
        borderRadius: BorderRadius.circular(16),
        dropdownColor: AppColors.white,
        hint: Text(
          'Select ${label.toLowerCase()}',
          style: AppText.bodyLarge.copyWith(color: AppColors.faint),
        ),
        style: AppText.bodyLarge,
        items: [
          for (final o in options)
            DropdownMenuItem(
              value: o,
              child: Text(o, overflow: TextOverflow.ellipsis),
            ),
        ],
        onChanged: isEnabled ? onChanged : null,
      ),
    );
  }
}
