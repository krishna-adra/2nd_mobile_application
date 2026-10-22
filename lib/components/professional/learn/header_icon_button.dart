import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';

const double _kDefaultSize = 44;
const double _kIconSize = 22;
const double _kDisabledOpacity = 0.4;

/// Round icon button for page headers and calendars (search, month arrows).
/// The fill is quiet by default; a null [onPressed] dims it.
class HeaderIconButton extends StatelessWidget {
  const HeaderIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.background = AppColors.bg,
    this.size = _kDefaultSize,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final Color background;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: label,
      excludeSemantics: true,
      child: Opacity(
        opacity: onPressed == null ? _kDisabledOpacity : 1,
        child: Material(
          color: background,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onPressed,
            child: SizedBox(
              width: size,
              height: size,
              child: Icon(icon, size: _kIconSize, color: AppColors.ink),
            ),
          ),
        ),
      ),
    );
  }
}
