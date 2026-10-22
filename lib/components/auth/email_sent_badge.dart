import 'package:flutter/material.dart';

import '../../public/app_icons.dart';
import '../../stylesheet/app_colors.dart';
import 'dashed_border_painter.dart';

const double _kBadgeSize = 150;
const double _kRingInset = 16;
const double _kIconSize = 64;
const double _kRingAlpha = 0.4;

/// Check-email hero: a tinted circle with a mail icon and a dashed outer ring.
class EmailSentBadge extends StatelessWidget {
  const EmailSentBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: _kBadgeSize + _kRingInset * 2,
      height: _kBadgeSize + _kRingInset * 2,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: ExcludeSemantics(
              child: CustomPaint(
                painter: DashedBorderPainter(
                  color: AppColors.primary.withValues(alpha: _kRingAlpha),
                  isCircle: true,
                ),
              ),
            ),
          ),
          Container(
            width: _kBadgeSize,
            height: _kBadgeSize,
            decoration: const BoxDecoration(
              color: AppColors.primaryTint,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              AppIcons.mailSent,
              size: _kIconSize,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}
