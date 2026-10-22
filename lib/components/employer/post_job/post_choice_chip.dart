import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_text.dart';

const double _kChipHeight = 44;
const double _kCheckSize = 18;

/// 44px selectable pill of the post-a-job forms: white with a hairline when
/// off, blue tint with a blue border and a check when on.
class PostChoiceChip extends StatelessWidget {
  const PostChoiceChip({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final foreground = isSelected ? AppColors.primaryDark : AppColors.heading;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: isSelected,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: isSelected ? AppColors.primaryTint : AppColors.white,
        shape: StadiumBorder(
          side: BorderSide(
            color: isSelected ? AppColors.primary : AppColors.borderStrong,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Container(
            height: _kChipHeight,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isSelected) ...[
                  const Icon(
                    AppIcons.check,
                    size: _kCheckSize,
                    color: AppColors.primaryDark,
                  ),
                  const SizedBox(width: 6),
                ],
                Text(
                  label,
                  style: AppText.bodyMedium.copyWith(
                    fontWeight: FontWeight.w700,
                    color: foreground,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
