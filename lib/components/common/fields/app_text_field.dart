import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_text.dart';
import 'field_frame.dart';
import 'field_requirement.dart';
import './bare_input_decoration.dart';

const double _kToggleWidth = 52;

/// Standard text input from the boards: label above, 52px box with an 8px
/// radius, blue 1.5px border while focused. Passwords get a bordered
/// show/hide segment on the right. Shows [errorText] under the box.
class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.hint,
    this.errorText,
    this.isPassword = false,
    this.keyboardType,
    this.textInputAction = TextInputAction.next,
    this.autofillHints,
    this.inputFormatters,
    this.onSubmitted,
    this.onChanged,
    this.helperText,
    this.isReadOnly = false,
    this.requirement = FieldRequirement.none,
  });

  final TextEditingController controller;

  /// Grey hint under the box (password rules).
  final String? helperText;

  /// Shows a value that cannot be edited, on a grey box.
  final bool isReadOnly;
  final String label;

  /// Required `*` / optional marker after the label.
  final FieldRequirement requirement;
  final String hint;
  final String? errorText;
  final bool isPassword;
  final TextInputType? keyboardType;
  final TextInputAction textInputAction;
  final Iterable<String>? autofillHints;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onSubmitted;
  final ValueChanged<String>? onChanged;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  final FocusNode _focus = FocusNode();
  bool _obscured = true;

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

  void _toggleObscured() => setState(() => _obscured = !_obscured);

  @override
  Widget build(BuildContext context) {
    final valueStyle = AppText.bodyLarge.copyWith(
      fontWeight: FontWeight.w500,
      color: widget.isReadOnly ? AppColors.subtle : AppColors.heading,
    );
    return FieldFrame(
      label: widget.label,
      requirement: widget.requirement,
      errorText: widget.errorText,
      helperText: widget.helperText,
      fillColor: widget.isReadOnly ? AppColors.surface : AppColors.white,
      isFocused: _focus.hasFocus,
      onTap: _focus.requestFocus,
      isFocusable: false,
      endPadding: widget.isPassword ? 0 : null,
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: widget.controller,
              focusNode: _focus,
              readOnly: widget.isReadOnly,
              enableInteractiveSelection: true,
              obscureText: widget.isPassword && _obscured,
              keyboardType: widget.keyboardType,
              textInputAction: widget.textInputAction,
              autofillHints: widget.autofillHints,
              inputFormatters: widget.inputFormatters,
              onSubmitted: widget.onSubmitted,
              onChanged: widget.onChanged,
              style: valueStyle,
              decoration: bareInputDecoration(
                hintText: widget.hint,
                hintStyle: valueStyle.copyWith(color: AppColors.faint),
              ),
            ),
          ),
          if (widget.isPassword)
            Container(
              width: _kToggleWidth,
              decoration: const BoxDecoration(
                border: Border(left: BorderSide(color: AppColors.border)),
              ),
              child: IconButton(
                tooltip: _obscured ? 'Show password' : 'Hide password',
                onPressed: _toggleObscured,
                icon: Icon(
                  _obscured ? AppIcons.visibilityOff : AppIcons.visibility,
                  size: 22,
                  color: AppColors.muted,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
