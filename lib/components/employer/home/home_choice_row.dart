import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_text.dart';
import '../../professional/jobs/job_choice_mark.dart';

const double _kRowMinHeight = 60;
const double _kMarkGap = 14;

/// One radio option of an employer sheet (sort, status): a 22px radio, the
/// label (bold while chosen) and an optional line of description.
class HomeChoiceRow extends StatelessWidget {
  const HomeChoiceRow({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.description = '',
    this.hasDivider = true,
  });

  final String label;
  final String description;
  final bool isSelected;
  final VoidCallback onTap;

  /// Hairline under the row; the last row of a list has none.
  final bool hasDivider;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      checked: isSelected,
      inMutuallyExclusiveGroup: true,
      label: description.isEmpty ? label : '$label, $description',
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: _kRowMinHeight),
          decoration: hasDivider
              ? const BoxDecoration(
                  border: Border(bottom: BorderSide(color: AppColors.border)),
                )
              : null,
          child: Row(
            children: [
              JobChoiceMark(isRadio: true, isSelected: isSelected),
              const SizedBox(width: _kMarkGap),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      label,
                      style: AppText.bodyLarge.copyWith(
                        fontWeight: isSelected
                            ? FontWeight.w800
                            : FontWeight.w600,
                      ),
                    ),
                    if (description.isNotEmpty)
                      Text(
                        description,
                        style: AppText.labelLarge.copyWith(
                          fontWeight: FontWeight.w500,
                          color: AppColors.muted,
                          height: 1.4,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
