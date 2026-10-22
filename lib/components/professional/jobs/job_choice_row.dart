import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_text.dart';
import 'job_choice_mark.dart';

const double kJobChoiceRowHeight = 52;

/// A full-width tappable option with a leading check or radio mark, used in
/// the sort, feedback and filter pickers.
class JobChoiceRow extends StatelessWidget {
  const JobChoiceRow({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.isRadio = false,
    this.height = kJobChoiceRowHeight,
    this.hasDivider = false,
  });

  final String label;
  final bool isSelected;
  final VoidCallback? onTap;

  /// Single choice (round mark) rather than a checkbox.
  final bool isRadio;
  final double height;

  /// Hairline under the row, as in the sort list.
  final bool hasDivider;

  @override
  Widget build(BuildContext context) {
    final isBold = isRadio && isSelected;
    return Semantics(
      button: true,
      checked: isSelected,
      inMutuallyExclusiveGroup: isRadio,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: height,
          decoration: hasDivider
              ? const BoxDecoration(
                  border: Border(bottom: BorderSide(color: AppColors.border)),
                )
              : null,
          child: Row(
            children: [
              JobChoiceMark(isRadio: isRadio, isSelected: isSelected),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  label,
                  style: AppText.bodyLarge.copyWith(
                    fontWeight: isBold ? FontWeight.w800 : FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
