import 'package:flutter/material.dart';

import '../../stylesheet/app_colors.dart';

const double _kInactiveAlpha = 0.3;

/// Three-segment signup progress ("Step 2 of 3").
class StepProgressBar extends StatelessWidget {
  const StepProgressBar({super.key, required this.step, this.total = 3});

  final int step;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Step $step of $total',
      child: SizedBox(
        width: 120,
        child: Row(
          children: [
            for (var i = 1; i <= total; i++)
              Expanded(
                child: Container(
                  height: 6,
                  margin: EdgeInsets.only(right: i == total ? 0 : 6),
                  decoration: BoxDecoration(
                    color: i <= step
                        ? AppColors.primary
                        : AppColors.warning.withValues(alpha: _kInactiveAlpha),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
