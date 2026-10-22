import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';

const double _kTarget = 44;
const double _kSpinnerSize = 20;
const double _kSpinnerStroke = 2.4;
const String _kBusyLabel = 'Deleting';

/// 44px icon button that swaps its icon for a small spinner while [isBusy].
/// The button is disabled while busy so a second tap cannot start another
/// request; siblings in the same row stay interactive.
class BusyIconButton extends StatelessWidget {
  const BusyIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.isBusy = false,
    this.busyLabel = _kBusyLabel,
    this.color = AppColors.error,
    this.background = AppColors.bg,
    this.iconSize = 20,
    this.borderColor,
  });

  final IconData icon;

  /// Accessible name and tooltip while idle.
  final String label;
  final VoidCallback? onPressed;
  final bool isBusy;
  final String busyLabel;
  final Color color;
  final Color background;
  final double iconSize;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: isBusy ? busyLabel : label,
      onPressed: isBusy ? null : onPressed,
      style: IconButton.styleFrom(
        backgroundColor: background,
        disabledBackgroundColor: background,
        fixedSize: const Size(_kTarget, _kTarget),
        side: borderColor == null ? null : BorderSide(color: borderColor!),
      ),
      icon: isBusy
          ? SizedBox(
              width: _kSpinnerSize,
              height: _kSpinnerSize,
              child: CircularProgressIndicator(
                strokeWidth: _kSpinnerStroke,
                color: color,
              ),
            )
          : Icon(icon, size: iconSize, color: color),
    );
  }
}
