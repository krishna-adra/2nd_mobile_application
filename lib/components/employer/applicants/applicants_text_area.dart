import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/fields/bare_input_decoration.dart';
import '../../common/fields/field_label.dart';
import '../../common/fields/field_requirement.dart';

const double _kRadius = 8;
const double _kLabelGap = 6;

/// A multi-line input drawn like the other fields: blue label above, white
/// box with an 8px radius that turns blue when focused and red on [errorText].
class ApplicantsTextArea extends StatefulWidget {
  const ApplicantsTextArea({
    super.key,
    required this.controller,
    required this.label,
    this.hint = '',
    this.minLines = 4,
    this.maxLines = 8,
    this.errorText,
    this.onChanged,
    this.requirement = FieldRequirement.none,
  });

  final TextEditingController controller;
  final String label;

  /// Required `*` / optional marker after the label.
  final FieldRequirement requirement;
  final String hint;
  final int minLines;
  final int maxLines;
  final String? errorText;
  final ValueChanged<String>? onChanged;

  @override
  State<ApplicantsTextArea> createState() => _ApplicantsTextAreaState();
}

class _ApplicantsTextAreaState extends State<ApplicantsTextArea> {
  final FocusNode _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasError = widget.errorText != null;
    final borderColor = hasError
        ? AppColors.error
        : (_focus.hasFocus ? AppColors.primary : AppColors.borderStrong);
    final style = AppText.bodyLarge.copyWith(
      fontSize: 13,
      height: 1.55,
      fontWeight: FontWeight.w500,
      color: AppColors.heading,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabel(label: widget.label, requirement: widget.requirement),
        const SizedBox(height: _kLabelGap),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(_kRadius),
            border: Border.all(
              color: borderColor,
              width: _focus.hasFocus || hasError ? 1.5 : 1,
            ),
          ),
          child: TextField(
            controller: widget.controller,
            focusNode: _focus,
            minLines: widget.minLines,
            maxLines: widget.maxLines,
            keyboardType: TextInputType.multiline,
            textCapitalization: TextCapitalization.sentences,
            onChanged: widget.onChanged,
            style: style,
            decoration: bareInputDecoration(
              hintText: widget.hint,
              hintStyle: style.copyWith(color: AppColors.faint),
            ),
          ),
        ),
        if (hasError)
          Padding(
            padding: const EdgeInsets.only(top: _kLabelGap),
            child: Text(
              widget.errorText!,
              style: AppText.bodySmall.copyWith(color: AppColors.error),
            ),
          ),
      ],
    );
  }
}
