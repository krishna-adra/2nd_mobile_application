import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';

const double _kMarkSize = 22;
const double _kBorderWidth = 2;
const double _kDotSize = 10;
const double _kCheckSize = 18;
const double _kBoxRadius = 5;

/// The 22px radio or checkbox drawn in the brand blue.
class JobChoiceMark extends StatelessWidget {
  const JobChoiceMark({
    super.key,
    required this.isRadio,
    required this.isSelected,
  });

  final bool isRadio;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final color = isSelected ? AppColors.primary : AppColors.muted;
    final Widget inner;
    if (isRadio) {
      inner = isSelected
          ? Center(
              child: Container(
                width: _kDotSize,
                height: _kDotSize,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
              ),
            )
          : const SizedBox.shrink();
    } else {
      inner = isSelected
          ? const Icon(
              AppIcons.check,
              size: _kCheckSize,
              color: AppColors.white,
            )
          : const SizedBox.shrink();
    }
    return ExcludeSemantics(
      child: Container(
        width: _kMarkSize,
        height: _kMarkSize,
        decoration: BoxDecoration(
          color: !isRadio && isSelected ? AppColors.primary : AppColors.white,
          shape: isRadio ? BoxShape.circle : BoxShape.rectangle,
          borderRadius: isRadio ? null : BorderRadius.circular(_kBoxRadius),
          border: Border.all(color: color, width: _kBorderWidth),
        ),
        child: inner,
      ),
    );
  }
}
