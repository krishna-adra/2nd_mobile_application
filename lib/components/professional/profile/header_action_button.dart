import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';

const double _kTapTarget = 44;

/// Round icon button in a [PageHeader] (edit, add). [filled] uses the brand
/// blue as on the Experience board; otherwise a quiet grey.
class HeaderActionButton extends StatelessWidget {
  const HeaderActionButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.filled = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: label,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        backgroundColor: filled ? AppColors.primary : AppColors.bg,
        fixedSize: const Size(_kTapTarget, _kTapTarget),
      ),
      icon: Icon(
        icon,
        size: 22,
        color: filled ? AppColors.white : AppColors.ink,
      ),
    );
  }
}
