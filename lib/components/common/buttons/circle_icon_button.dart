import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';

/// 48px round white icon button (back, menu, bell). Meets the 44px touch target.
class CircleIconButton extends StatelessWidget {
  const CircleIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.background = AppColors.white,
  });

  /// Back arrow that pops the current route.
  CircleIconButton.back(BuildContext context, {super.key})
    : icon = AppIcons.back,
      label = 'Back',
      background = AppColors.white,
      onPressed = (() => Navigator.maybePop(context));

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: background,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: SizedBox(
            width: 48,
            height: 48,
            child: Icon(icon, size: 22, color: AppColors.heading),
          ),
        ),
      ),
    );
  }
}
