import 'package:flutter/material.dart';

import '../../stylesheet/app_colors.dart';
import '../../stylesheet/app_text.dart';

/// Checkbox with a text label and optional error line (terms, age, consent).
class LabeledCheckbox extends StatelessWidget {
  const LabeledCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    required this.label,
    this.errorText,
    this.labelSpan,
    this.labelColor,
    this.labelStyle,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final String label;
  final String? errorText;

  /// Rich label (for inline links); replaces [label] visually when set.
  final InlineSpan? labelSpan;

  /// Text colour of the label; defaults to the body colour.
  final Color? labelColor;

  /// Replaces the default 13px body style of the label when set.
  final TextStyle? labelStyle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => onChanged(!value),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 24,
                  height: 24,
                  child: Checkbox(
                    value: value,
                    onChanged: (v) => onChanged(v ?? false),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text.rich(
                    labelSpan ?? TextSpan(text: label),
                    style:
                        labelStyle ??
                        AppText.bodyMedium.copyWith(
                          fontSize: 12,
                          height: 1.5,
                          color: labelColor,
                        ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (errorText != null)
          Padding(
            padding: const EdgeInsets.only(left: 40),
            child: Text(
              errorText!,
              style: AppText.bodySmall.copyWith(color: AppColors.error),
            ),
          ),
      ],
    );
  }
}
