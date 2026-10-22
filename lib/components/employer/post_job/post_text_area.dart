import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import 'post_error_text.dart';
import 'post_field_label.dart';
import '../../common/fields/field_requirement.dart';
import '../../common/fields/bare_input_decoration.dart';

/// Multi-line text box with a label, an optional limit note and a live
/// "n / max" counter. Shows [errorText] under the box with a red border.
class PostTextArea extends StatefulWidget {
  const PostTextArea({
    super.key,
    required this.controller,
    required this.label,
    required this.hint,
    required this.onChanged,
    this.maxLength,
    this.requirement = FieldRequirement.none,
    this.limitNote,
    this.errorText,
    this.minLines = 4,
  });

  final TextEditingController controller;
  final String label;
  final String hint;

  /// Character limit with a live counter; null means no limit.
  final int? maxLength;
  final ValueChanged<String> onChanged;
  final FieldRequirement requirement;

  /// Shown on the label row, e.g. "Max 600 characters".
  final String? limitNote;
  final String? errorText;
  final int minLines;

  @override
  State<PostTextArea> createState() => _PostTextAreaState();
}

class _PostTextAreaState extends State<PostTextArea> {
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
        : (_focus.hasFocus ? AppColors.primary : AppColors.border);
    final style = AppText.bodyLarge.copyWith(
      color: AppColors.heading,
      height: 1.5,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PostFieldLabel(
          label: widget.label,
          requirement: widget.requirement,
          hint: widget.limitNote,
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(AppRadius.field),
            border: Border.all(
              color: borderColor,
              width: hasError || _focus.hasFocus ? 1.5 : 1,
            ),
          ),
          child: TextField(
            controller: widget.controller,
            focusNode: _focus,
            minLines: widget.minLines,
            maxLines: null,
            maxLength: widget.maxLength,
            keyboardType: TextInputType.multiline,
            textCapitalization: TextCapitalization.sentences,
            onChanged: widget.onChanged,
            style: style,
            buildCounter: (
              _, {
              required currentLength,
              required isFocused,
              maxLength,
            }) => null,
            decoration: bareInputDecoration(
              hintText: widget.hint,
              hintStyle: style.copyWith(color: AppColors.faint),
            ),
          ),
        ),
        if (widget.maxLength != null) ...[
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerRight,
            child: ValueListenableBuilder<TextEditingValue>(
              valueListenable: widget.controller,
              builder: (_, value, _) => Text(
                '${value.text.length} / ${widget.maxLength}',
                style: AppText.bodySmall.copyWith(
                  fontWeight: FontWeight.w500,
                  color: AppColors.subtle,
                ),
              ),
            ),
          ),
        ],
        if (hasError) PostErrorText(widget.errorText!),
      ],
    );
  }
}
