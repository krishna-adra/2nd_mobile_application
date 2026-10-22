import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_text.dart';

const double _kRingSize = 96;
const double _kStroke = 9;
const int _kFull = 100;

/// Circular progress with the percentage in the middle.
class ProfileProgressRing extends StatelessWidget {
  const ProfileProgressRing({super.key, required this.percent});

  final int percent;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Profile $percent% complete',
      excludeSemantics: true,
      child: SizedBox(
        width: _kRingSize,
        height: _kRingSize,
        child: Stack(
          fit: StackFit.expand,
          children: [
            CircularProgressIndicator(
              value: percent.clamp(0, _kFull) / _kFull,
              strokeWidth: _kStroke,
              strokeCap: StrokeCap.round,
              color: AppColors.action,
              backgroundColor: AppColors.errorTint,
            ),
            Center(
              child: Text(
                '$percent%',
                style: AppText.titleMedium.copyWith(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
