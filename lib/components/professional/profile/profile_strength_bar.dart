import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_text.dart';

const double _kBarHeight = 8;
const double _kPercentMax = 100;

/// "Profile strength  53%" with a progress bar and a hint on what to add next.
class ProfileStrengthBar extends StatelessWidget {
  const ProfileStrengthBar({
    super.key,
    required this.percent,
    required this.hint,
  });

  final int percent;
  final String hint;

  @override
  Widget build(BuildContext context) {
    final complete = percent >= _kPercentMax;
    final color = complete ? AppColors.success : AppColors.action;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Profile strength',
              style: AppText.titleSmall.copyWith(height: 1.35),
            ),
            Text(
              '$percent%',
              style: AppText.bodyMedium.copyWith(
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(_kBarHeight / 2),
          child: LinearProgressIndicator(
            value: percent.clamp(0, _kPercentMax) / _kPercentMax,
            minHeight: _kBarHeight,
            color: color,
            backgroundColor: complete
                ? AppColors.successTint
                : AppColors.errorTint,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          hint,
          style: AppText.bodyMedium.copyWith(fontSize: 12, height: 1.55),
        ),
      ],
    );
  }
}
