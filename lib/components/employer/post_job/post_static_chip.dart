import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_text.dart';

const double _kChipHeight = 34;

/// A read-only blue pill (a skill on the review page).
class PostStaticChip extends StatelessWidget {
  const PostStaticChip({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.primaryTint,
        borderRadius: BorderRadius.circular(_kChipHeight / 2),
      ),
      child: SizedBox(
        height: _kChipHeight,
        child: Center(
          widthFactor: 1,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Text(
              label,
              style: AppText.labelLarge.copyWith(color: AppColors.primaryDark),
            ),
          ),
        ),
      ),
    );
  }
}
