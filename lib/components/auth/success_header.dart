import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../public/app_icons.dart';
import '../../stylesheet/app_colors.dart';
import '../../stylesheet/app_spacing.dart';
import '../../stylesheet/app_text.dart';

const double _kHeaderRadius = 32;
const double _kHeaderPadding = 72;
const double _kBadgeSize = 112;
const double _kCheckSize = 84;
const double _kCheckIcon = 52;
const double _kRingWidth = 10;
const double _kConfettiRadius = 2;

typedef _Piece = ({
  double left,
  double top,
  double width,
  double height,
  double degrees,
  Color color,
});

const List<_Piece> _confetti = [
  (
    left: 36,
    top: 70,
    width: 10,
    height: 16,
    degrees: 20,
    color: AppColors.warning,
  ),
  (
    left: 320,
    top: 90,
    width: 8,
    height: 14,
    degrees: -30,
    color: AppColors.white,
  ),
  (
    left: 70,
    top: 220,
    width: 12,
    height: 6,
    degrees: 10,
    color: AppColors.white,
  ),
  (
    left: 300,
    top: 230,
    width: 10,
    height: 16,
    degrees: 40,
    color: AppColors.action,
  ),
  (
    left: 160,
    top: 60,
    width: 6,
    height: 12,
    degrees: -15,
    color: AppColors.white,
  ),
  (
    left: 250,
    top: 40,
    width: 12,
    height: 6,
    degrees: 0,
    color: AppColors.warning,
  ),
  (
    left: 30,
    top: 160,
    width: 8,
    height: 8,
    degrees: 45,
    color: AppColors.action,
  ),
  (
    left: 350,
    top: 170,
    width: 6,
    height: 10,
    degrees: 25,
    color: AppColors.white,
  ),
];

/// Blue celebration header of the signup success board: confetti, a check
/// badge, a welcome title and one supporting line.
class SuccessHeader extends StatelessWidget {
  const SuccessHeader({super.key, required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        _kHeaderPadding,
        AppSpacing.lg,
        _kHeaderPadding,
      ),
      decoration: const BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(_kHeaderRadius),
        ),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Column(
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
                    letterSpacing: -0.8,
                    color: AppColors.white,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: AppText.bodyLarge.copyWith(
                  fontWeight: FontWeight.w400,
                  height: 1.5,
                  color: AppColors.white,
                ),
              ),
            ],
          ),
          for (final piece in _confetti)
            Positioned(
              left: piece.left - AppSpacing.lg,
              top: piece.top - _kHeaderPadding,
              child: ExcludeSemantics(
                child: Transform.rotate(
                  angle: piece.degrees * math.pi / 180,
                  child: Container(
                    width: piece.width,
                    height: piece.height,
                    decoration: BoxDecoration(
                      color: piece.color,
                      borderRadius: BorderRadius.circular(_kConfettiRadius),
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
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: AppColors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(color: AppColors.onActionSoft, spreadRadius: _kRingWidth),
        ],
      ),
      child: Container(
        width: _kCheckSize,
        height: _kCheckSize,
        decoration: const BoxDecoration(
          color: AppColors.success,
          shape: BoxShape.circle,
        ),
        child: const Icon(
          AppIcons.check,
          size: _kCheckIcon,
          color: AppColors.white,
        ),
      ),
    );
  }
}
