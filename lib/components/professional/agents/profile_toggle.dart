import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_text.dart';

const double _kTrackWidth = 40;
const double _kTrackHeight = 24;
const double _kKnobSize = 18;
const double _kKnobInset = 3;
const double _kTouchHeight = 44;
const Duration _kSlide = Duration(milliseconds: 150);

/// Compact 40x24 switch with its label ("Use my profile"). The whole row is
/// the 44px touch target.
class ProfileToggle extends StatelessWidget {
  const ProfileToggle({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  void _handleTap() => onChanged(!value);

  @override
  Widget build(BuildContext context) {
    return Semantics(
      toggled: value,
      label: label,
      excludeSemantics: true,
      onTap: _handleTap,
      child: InkWell(
        borderRadius: BorderRadius.circular(_kTouchHeight / 2),
        onTap: _handleTap,
        child: SizedBox(
          height: _kTouchHeight,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: _kSlide,
                width: _kTrackWidth,
                height: _kTrackHeight,
                padding: const EdgeInsets.all(_kKnobInset),
                alignment: value ? Alignment.centerRight : Alignment.centerLeft,
                decoration: BoxDecoration(
                  color: value ? AppColors.primary : AppColors.borderStrong,
                  borderRadius: BorderRadius.circular(_kTrackHeight / 2),
                ),
                child: Container(
                  width: _kKnobSize,
                  height: _kKnobSize,
                  decoration: const BoxDecoration(
                    color: AppColors.white,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(label, style: AppText.labelLarge),
            ],
          ),
        ),
      ),
    );
  }
}
