import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_text.dart';

const double _kChipHeight = 36;
const double _kMinTap = 44;

/// 36px filter pill. Selected = blue tint, unselected = white. [leadingIcon]
/// (a check) shows only when selected; [trailingIcon] (a close or dropdown
/// arrow) always trails the label.
class JobFilterChip extends StatelessWidget {
  const JobFilterChip({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.leadingIcon,
    this.trailingIcon,
    this.semanticHint,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final IconData? leadingIcon;
  final IconData? trailingIcon;
  final String? semanticHint;

  @override
  Widget build(BuildContext context) {
    final foreground = isSelected ? AppColors.primaryDark : AppColors.ink;
    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      hint: semanticHint,
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(_kChipHeight / 2),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: _kMinTap),
          child: Center(
            widthFactor: 1,
            child: Container(
              height: _kChipHeight,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primaryTint : AppColors.white,
                borderRadius: BorderRadius.circular(_kChipHeight / 2),
                border: Border.all(
                  color: isSelected
                      ? AppColors.primary
                      : AppColors.borderStrong,
                  width: isSelected ? 1.5 : 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isSelected && leadingIcon != null) ...[
                    Icon(leadingIcon, size: 18, color: foreground),
                    const SizedBox(width: 6),
                  ],
                  Text(
                    label,
                    style: AppText.labelLarge.copyWith(
                      fontWeight: FontWeight.w700,
                      color: foreground,
                    ),
                  ),
                  if (trailingIcon != null) ...[
                    const SizedBox(width: 6),
                    Icon(trailingIcon, size: 18, color: foreground),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
