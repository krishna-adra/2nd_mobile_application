import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_text.dart';

const double _kHeight = 26;
const double _kDotSize = 7;

/// Status pill with a leading dot ("Live", "Live event"). Defaults to the
/// green success look.
class DotPill extends StatelessWidget {
  const DotPill({
    super.key,
    required this.label,
    this.background = AppColors.successTint,
    this.foreground = AppColors.success,
  });

  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: _kHeight,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(_kHeight / 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: _kDotSize,
            height: _kDotSize,
            decoration: BoxDecoration(
              color: foreground,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: AppText.bodySmall.copyWith(
              fontWeight: FontWeight.w700,
              color: foreground,
            ),
          ),
        ],
      ),
    );
  }
}
