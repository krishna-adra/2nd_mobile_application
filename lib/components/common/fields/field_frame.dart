import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_text.dart';
import 'field_label.dart';
import 'field_requirement.dart';

const double _kFieldMinHeight = 52;
const double _kFieldRadius = 8;

/// The input frame from the boards: a label above, a 52px white box with an
/// 8px radius, and an error line below. Text inputs and select boxes share it
/// so every field looks alike.
class FieldFrame extends StatefulWidget {
  const FieldFrame({
    super.key,
    required this.label,
    required this.child,
    this.errorText,
    this.isFocused = false,
    this.onTap,
    this.endPadding,
    this.semanticsLabel,
    this.helperText,
    this.fillColor = AppColors.white,
    this.isFocusable = true,
    this.requirement = FieldRequirement.none,
  });

  final String label;
  final Widget child;

  /// Marker after the label: red `*`, muted "(optional)" or none.
  final FieldRequirement requirement;

  /// Grey hint under the box; replaced by [errorText] while there is an error.
  final String? helperText;

  /// Box colour; read-only fields use a quiet grey.
  final Color fillColor;
  final String? errorText;
  final bool isFocused;
  final VoidCallback? onTap;

  /// False for text inputs: the inner field owns focus and selection, so the
  /// frame only forwards taps on its padding (no ink, no focus highlight) and
  /// never draws a second outline inside the box.
  final bool isFocusable;

  /// Right padding inside the box; defaults to 14. Zero lets a trailing
  /// segment (password toggle) reach the edge.
  final double? endPadding;
  final String? semanticsLabel;

  @override
  State<FieldFrame> createState() => _FieldFrameState();
}

class _FieldFrameState extends State<FieldFrame> {
  bool _hasFocusWithin = false;

  void _handleFocusChange(bool hasFocus) =>
      setState(() => _hasFocusWithin = hasFocus);

  @override
  Widget build(BuildContext context) {
    final label = widget.label;
    final errorText = widget.errorText;
    final helperText = widget.helperText;
    final onTap = widget.onTap;
    final isFocused = widget.isFocused || _hasFocusWithin;
    final hasError = errorText != null;
    final borderColor = hasError
        ? AppColors.error
        : (isFocused ? AppColors.primary : AppColors.border);
    final box = Container(
      constraints: const BoxConstraints(minHeight: _kFieldMinHeight),
      alignment: Alignment.centerLeft,
      padding: EdgeInsets.only(left: 14, right: widget.endPadding ?? 14),
      decoration: BoxDecoration(
        color: widget.fillColor,
        borderRadius: BorderRadius.circular(_kFieldRadius),
        border: Border.all(
          color: borderColor,
          width: isFocused || hasError ? 1.5 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onFocusChange: _handleFocusChange,
        child: widget.child,
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabel(label: label, requirement: widget.requirement),
        const SizedBox(height: 6),
        if (onTap == null)
          box
        else if (!widget.isFocusable)
          GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: onTap,
            child: box,
          )
        else
          Semantics(
            label:
                widget.semanticsLabel ??
                FieldLabel.semanticsFor(label, widget.requirement),
            child: InkWell(
              borderRadius: BorderRadius.circular(_kFieldRadius),
              focusColor: Colors.transparent,
              onTap: onTap,
              child: box,
            ),
          ),
        if (hasError)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              errorText,
              style: AppText.bodySmall.copyWith(color: AppColors.error),
            ),
          )
        else if (helperText != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              helperText,
              style: AppText.bodySmall.copyWith(
                fontWeight: FontWeight.w400,
                height: 1.4,
              ),
            ),
          ),
      ],
    );
  }
}
