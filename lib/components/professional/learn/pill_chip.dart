import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_text.dart';

const double _kChipHeight = 36;
const double _kChipTouchHeight = 44;
const double _kSelectedBorder = 1.5;

/// Compact 36px filter chip: blue tint when selected, white otherwise. The
/// touch area is padded to 44px.
class PillChip extends StatelessWidget {
  const PillChip({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.isEnabled = true,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final bool isEnabled;

  @override
  Widget build(BuildContext context) {
    final fg = !isEnabled
        ? AppColors.faint
        : isSelected
        ? AppColors.primaryDark
        : AppColors.ink;
    return Semantics(
      button: true,
      selected: isSelected,
      enabled: isEnabled,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(_kChipTouchHeight / 2),
        onTap: isEnabled ? onTap : null,
        child: SizedBox(
          height: _kChipTouchHeight,
          child: Center(
            child: Container(
              height: _kChipHeight,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primaryTint : AppColors.white,
                borderRadius: BorderRadius.circular(_kChipHeight / 2),
                border: Border.all(
                  color: isSelected
                      ? AppColors.primary
                      : AppColors.borderStrong,
                  width: isSelected ? _kSelectedBorder : 1,
                ),
              ),
              child: Text(label, style: AppText.labelLarge.copyWith(color: fg)),
            ),
          ),
        ),
      ),
    );
  }
}
