import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/fields/field_frame.dart';
import '../../common/fields/field_requirement.dart';
import '../../common/fields/bare_input_decoration.dart';

const int _kMinLines = 4;
const int _kMaxLines = 6;

/// A multi-line text box in the standard field frame (label above, 8px
/// radius, blue border while focused), for the feedback on closing a job.
class HomeFeedbackField extends StatefulWidget {
  const HomeFeedbackField({
    super.key,
    required this.controller,
    required this.label,
    required this.hint,
    this.errorText,
    this.requirement = FieldRequirement.none,
  });

  final TextEditingController controller;
  final String label;

  /// Required `*` / optional marker after the label.
  final FieldRequirement requirement;
  final String hint;
  final String? errorText;

  @override
  State<HomeFeedbackField> createState() => _HomeFeedbackFieldState();
}

class _HomeFeedbackFieldState extends State<HomeFeedbackField> {
  final FocusNode _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(_handleFocusChange);
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  void _handleFocusChange() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final style = AppText.bodyLarge.copyWith(
      fontWeight: FontWeight.w500,
      color: AppColors.heading,
    );
    return FieldFrame(
      label: widget.label,
      requirement: widget.requirement,
      errorText: widget.errorText,
      isFocused: _focus.hasFocus,
      onTap: _focus.requestFocus,
      isFocusable: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: TextField(
          controller: widget.controller,
          focusNode: _focus,
          minLines: _kMinLines,
          maxLines: _kMaxLines,
          keyboardType: TextInputType.multiline,
          textInputAction: TextInputAction.newline,
          style: style,
          decoration: bareInputDecoration(
            hintText: widget.hint,
            hintStyle: style.copyWith(color: AppColors.faint),
          ),
        ),
      ),
    );
  }
}
