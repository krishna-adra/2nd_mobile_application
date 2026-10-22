import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/fields/bare_input_decoration.dart';
import '../../common/fields/field_requirement.dart';
import 'profile_field_shell.dart';

const double _kVerticalPadding = 16;

/// Single- or multi-line text input in the profile edit style.
class ProfileTextField extends StatelessWidget {
  const ProfileTextField({
    super.key,
    required this.controller,
    required this.label,
    this.hint = '',
    this.errorText,
    this.keyboardType,
    this.maxLines = 1,
    this.maxLength,
    this.inputFormatters,
    this.textInputAction = TextInputAction.next,
    this.textCapitalization = TextCapitalization.none,
    this.requirement = FieldRequirement.none,
  });

  final TextEditingController controller;
  final String label;
  /// Required `*` / optional marker after the label.
  final FieldRequirement requirement;
  final String hint;
  final String? errorText;
  final TextInputType? keyboardType;
  final int maxLines;
  final int? maxLength;
  final List<TextInputFormatter>? inputFormatters;
  final TextInputAction textInputAction;
  final TextCapitalization textCapitalization;

  @override
  Widget build(BuildContext context) {
    return ProfileFieldShell(
      label: label,
      requirement: requirement,
      errorText: errorText,
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        minLines: maxLines > 1 ? maxLines : null,
        inputFormatters: [
          if (maxLength != null) LengthLimitingTextInputFormatter(maxLength),
          ...?inputFormatters,
        ],
        textInputAction: textInputAction,
        textCapitalization: textCapitalization,
        style: AppText.bodyLarge,
        enableInteractiveSelection: true,
        decoration:
            bareInputDecoration(
              hintText: hint.isEmpty ? label : hint,
              hintStyle: AppText.bodyLarge.copyWith(color: AppColors.faint),
            ).copyWith(
              contentPadding: const EdgeInsets.symmetric(
                vertical: _kVerticalPadding,
              ),
            ),
      ),
    );
  }
}
