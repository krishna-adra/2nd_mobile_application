import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_text.dart';

const double _kChipHeight = 36;
const double _kCloseSize = 36;

/// A chosen value (a city, a skill) as a blue pill with a close button.
class PostRemovableChip extends StatelessWidget {
  const PostRemovableChip({
    super.key,
    required this.label,
    required this.onRemove,
  });

  final String label;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: _kChipHeight),
      padding: const EdgeInsets.only(left: 14),
      decoration: const ShapeDecoration(
        color: AppColors.primaryTint,
        shape: StadiumBorder(
          side: BorderSide(color: AppColors.primary, width: 1.5),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              label,
              style: AppText.labelLarge.copyWith(color: AppColors.primaryDark),
            ),
          ),
          IconButton(
            tooltip: 'Remove $label',
            onPressed: onRemove,
            constraints: const BoxConstraints.tightFor(
              width: _kCloseSize,
              height: _kCloseSize,
            ),
            padding: EdgeInsets.zero,
            icon: const Icon(
              AppIcons.close,
              size: 18,
              color: AppColors.primaryDark,
            ),
          ),
        ],
      ),
    );
  }
}
