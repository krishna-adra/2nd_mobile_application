import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_text.dart';

const double _kChipHeight = 30;
const double _kChipRadius = 8;

/// Look of a [PoolSkillChip].
enum PoolSkillTone { skill, more }

/// A rounded-rectangle skill label on the pool card: blue for a skill, grey
/// for the "+N" overflow chip.
class PoolSkillChip extends StatelessWidget {
  const PoolSkillChip({
    super.key,
    required this.label,
    this.tone = PoolSkillTone.skill,
  });

  final String label;
  final PoolSkillTone tone;

  @override
  Widget build(BuildContext context) {
    final isMore = tone == PoolSkillTone.more;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: isMore ? AppColors.surface : AppColors.primaryTint,
        borderRadius: BorderRadius.circular(_kChipRadius),
      ),
      child: SizedBox(
        height: _kChipHeight,
        child: Center(
          widthFactor: 1,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: isMore ? 10 : 12),
            child: Text(
              label,
              style: AppText.bodySmall.copyWith(
                fontWeight: FontWeight.w700,
                color: isMore ? AppColors.subtle : AppColors.primaryDark,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
