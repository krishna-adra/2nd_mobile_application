import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';

/// Removable blue chips for the values chosen in a filter.
class FilterChipWrap extends StatelessWidget {
  const FilterChipWrap({
    super.key,
    required this.values,
    required this.onRemove,
  });

  final List<String> values;
  final ValueChanged<String> onRemove;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: [
        for (final value in values)
          InputChip(
            label: Text(
              value,
              style: AppText.labelLarge.copyWith(color: AppColors.primaryDark),
            ),
            backgroundColor: AppColors.primaryTint,
            side: BorderSide.none,
            deleteIcon: const Icon(
              AppIcons.close,
              size: 16,
              color: AppColors.primaryDark,
            ),
            deleteButtonTooltipMessage: 'Remove $value',
            onDeleted: () => onRemove(value),
          ),
      ],
    );
  }
}
