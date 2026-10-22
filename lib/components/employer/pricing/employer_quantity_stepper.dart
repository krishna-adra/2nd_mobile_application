import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_text.dart';

const double _kButtonSize = 44;
const double _kButtonRadius = 12;
const double _kValueWidth = 40;

/// Minus, count, plus: a 44px touch target on each side. A button is disabled
/// at [min] or [max].
class EmployerQuantityStepper extends StatelessWidget {
  const EmployerQuantityStepper({
    super.key,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    required this.label,
  });

  final int value;
  final int min;
  final int max;

  /// Receives the change: -1 or +1.
  final ValueChanged<int> onChanged;

  /// What is counted, spoken by screen readers ("Subscription years").
  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: '$label, $value',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _StepButton(
            icon: AppIcons.remove,
            tooltip: 'Decrease $label',
            onPressed: value > min ? () => onChanged(-1) : null,
          ),
          SizedBox(
            width: _kValueWidth,
            child: Text(
              '$value',
              textAlign: TextAlign.center,
              style: AppText.titleSmall.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
          _StepButton(
            icon: AppIcons.add,
            tooltip: 'Increase $label',
            onPressed: value < max ? () => onChanged(1) : null,
          ),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: _kButtonSize,
      height: _kButtonSize,
      child: Material(
        color: AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_kButtonRadius),
          side: const BorderSide(color: AppColors.borderStrong),
        ),
        child: IconButton(
          tooltip: tooltip,
          onPressed: onPressed,
          icon: Icon(
            icon,
            size: 20,
            color: onPressed == null ? AppColors.faint : AppColors.ink,
          ),
        ),
      ),
    );
  }
}
