import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_text.dart';

const double _kDayRadius = 12;
const double _kPastAlpha = 0.6;

/// One day of the booking calendar: orange when chosen, blue tint when it
/// has sessions, quiet when it is in the past, plain otherwise.
class SessionDayCell extends StatelessWidget {
  const SessionDayCell({
    super.key,
    required this.day,
    required this.isAvailable,
    required this.isSelected,
    required this.isPast,
    required this.onTap,
  });

  final int day;
  final bool isAvailable;
  final bool isSelected;
  final bool isPast;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color fg;
    if (isSelected) {
      fg = AppColors.white;
    } else if (isAvailable) {
      fg = AppColors.primaryDark;
    } else if (isPast) {
      fg = AppColors.faint.withValues(alpha: _kPastAlpha);
    } else {
      fg = AppColors.ink;
    }
    final Color? fill = isSelected
        ? AppColors.action
        : (isAvailable ? AppColors.primaryTint : null);
    final radius = BorderRadius.circular(_kDayRadius);
    return Semantics(
      button: isAvailable,
      enabled: isAvailable,
      selected: isSelected,
      label: 'Day $day',
      excludeSemantics: true,
      child: Material(
        color: fill ?? Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: isAvailable ? onTap : null,
          child: Center(
            child: Text(
              '$day',
              style: AppText.bodyMedium.copyWith(
                fontWeight: isAvailable || isSelected
                    ? FontWeight.w800
                    : FontWeight.w400,
                color: fg,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
