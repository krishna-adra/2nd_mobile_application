import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_text.dart';

const int _kTotalSteps = 2;
const double _kBarHeight = 4;
const double _kBarRadius = 2;

/// "Step 1 of 2" with a thin progress bar beside it.
class EmployerStepBar extends StatelessWidget {
  const EmployerStepBar({super.key, required this.step});

  final int step;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Step $step of $_kTotalSteps',
      excludeSemantics: true,
      child: Row(
        children: [
          Text(
            'Step $step of $_kTotalSteps',
            style: AppText.labelLarge.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(_kBarRadius),
              child: LinearProgressIndicator(
                value: step / _kTotalSteps,
                minHeight: _kBarHeight,
                color: AppColors.action,
                backgroundColor: AppColors.border,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
