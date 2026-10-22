import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';

const double _kBoardWidth = 390;
const double _kTopPadding = 90;
const double _kBadgeSize = 104;
const double _kCheckSize = 56;
const double _kBadgeGlowAlpha = 0.3;

typedef _Dot = ({
  double left,
  double top,
  double size,
  double degrees,
  Color color,
  bool isRound,
});

const List<_Dot> _dots = [
  (
    left: 40,
    top: 30,
    size: 10,
    degrees: 20,
    color: AppColors.action,
    isRound: false,
  ),
  (
    left: 300,
    top: 50,
    size: 12,
    degrees: 0,
    color: AppColors.primary,
    isRound: true,
  ),
  (
    left: 80,
    top: 140,
    size: 8,
    degrees: 0,
    color: AppColors.warning,
    isRound: true,
  ),
  (
    left: 320,
    top: 150,
    size: 10,
    degrees: 35,
    color: AppColors.success,
    isRound: false,
  ),
  (
    left: 20,
    top: 90,
    size: 6,
    degrees: 0,
    color: AppColors.primary,
    isRound: true,
  ),
];

/// Celebration top of the employer signup success board: scattered confetti,
/// a green check badge, the title and one supporting line.
class EmployerSuccessHeader extends StatelessWidget {
  const EmployerSuccessHeader({
    super.key,
    required this.title,
    required this.message,
  });

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) => Stack(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.gutter,
              _kTopPadding,
              AppSpacing.gutter,
              0,
            ),
            child: Column(
              children: [
                const _CheckBadge(),
                const SizedBox(height: AppSpacing.md),
                Semantics(
                  header: true,
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    style: AppText.hero.copyWith(
                      fontSize: 26,
                      height: 1.05,
                      letterSpacing: -1.2,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: AppText.bodyMedium.copyWith(
                    fontSize: 14,
                    height: 1.5,
                    color: AppColors.subtle,
                  ),
                ),
              ],
            ),
          ),
          for (final dot in _dots)
            Positioned(
              left: box.maxWidth * dot.left / _kBoardWidth,
              top: dot.top,
              child: ExcludeSemantics(
                child: Transform.rotate(
                  angle: dot.degrees * math.pi / 180,
                  child: Container(
                    width: dot.size,
                    height: dot.size,
                    decoration: BoxDecoration(
                      color: dot.color,
                      shape: dot.isRound ? BoxShape.circle : BoxShape.rectangle,
                      borderRadius: dot.isRound
                          ? null
                          : BorderRadius.circular(2),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _CheckBadge extends StatelessWidget {
  const _CheckBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: _kBadgeSize,
      height: _kBadgeSize,
      decoration: BoxDecoration(
        color: AppColors.success,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: AppColors.success.withValues(alpha: _kBadgeGlowAlpha),
            blurRadius: 40,
            offset: const Offset(0, 20),
          ),
        ],
      ),
      child: const ExcludeSemantics(
        child: Icon(AppIcons.check, size: _kCheckSize, color: AppColors.white),
      ),
    );
  }
}
