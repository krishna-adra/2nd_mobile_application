import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_text.dart';

const double _kRingSize = 56;
const double _kStroke = 6;
const double _kPercentMax = 100;

/// Circular match score ("92%") drawn as a green arc on a grey track.
class MatchRing extends StatelessWidget {
  const MatchRing({super.key, required this.percent});

  final int percent;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$percent% match',
      child: ExcludeSemantics(
        child: SizedBox(
          width: _kRingSize,
          height: _kRingSize,
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox.expand(
                child: CircularProgressIndicator(
                  value: percent / _kPercentMax,
                  strokeWidth: _kStroke,
                  color: AppColors.success,
                  backgroundColor: AppColors.border,
                ),
              ),
              Text(
                '$percent%',
                style: AppText.labelLarge.copyWith(fontWeight: FontWeight.w800),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
