import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_text.dart';

const double _kChipHeight = 26;
const double _kDotSize = 7;

typedef JobTone = ({Color background, Color foreground});

/// Colour pair for a tone name from `jobs.json` (primary, success, warning, error).
JobTone jobToneColors(String tone) => switch (tone) {
  'success' => (
    background: AppColors.successTint,
    foreground: AppColors.success,
  ),
  'warning' => (
    background: AppColors.warningTint,
    foreground: AppColors.warning,
  ),
  'error' => (background: AppColors.errorTint, foreground: AppColors.error),
  _ => (background: AppColors.primaryTint, foreground: AppColors.primaryDark),
};

/// Pill with a leading dot: application status, recommendation source.
class JobStatusChip extends StatelessWidget {
  const JobStatusChip({super.key, required this.label, this.tone = 'primary'});

  final String label;
  final String tone;

  @override
  Widget build(BuildContext context) {
    final colors = jobToneColors(tone);
    return Container(
      height: _kChipHeight,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(_kChipHeight / 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: _kDotSize,
            height: _kDotSize,
            decoration: BoxDecoration(
              color: colors.foreground,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: AppText.bodySmall.copyWith(
              fontWeight: FontWeight.w700,
              color: colors.foreground,
            ),
          ),
        ],
      ),
    );
  }
}
