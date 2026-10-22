import 'dart:io' show File;

import 'package:flutter/material.dart';

import '../../../models/common/picked_document.dart';
import '../../../models/professional/profile_data.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_text.dart';
import '../home/cdn_image.dart';

const double _kBoxSize = 220;
const double _kBoxRadius = 28;
const double _kCircleSize = 200;
const double _kRingWidth = 3;
const double _kChecker = 20;
const double _kDashLength = 6;
const double _kDashGap = 5;
const double _kDashWidth = 2;
const double _kDashAlpha = 0.85;

/// Round photo preview on a checkerboard: the newly chosen picture, else the
/// current photo, else the user's initials. A dashed ring marks the crop.
class PhotoPreview extends StatelessWidget {
  const PhotoPreview({super.key, required this.profile, this.picked});

  final ProfileData profile;
  final PickedDocument? picked;

  Widget _photo() {
    final file = picked;
    if (file?.bytes != null) {
      return Image.memory(
        file!.bytes!,
        fit: BoxFit.cover,
        excludeFromSemantics: true,
      );
    }
    if (file?.path != null) {
      return Image.file(
        File(file!.path!),
        fit: BoxFit.cover,
        excludeFromSemantics: true,
      );
    }
    final initials = Center(
      child: Text(
        profile.initials,
        style: AppText.hero.copyWith(
          fontSize: 61,
          letterSpacing: 0,
          color: AppColors.white,
        ),
      ),
    );
    return CdnImage(
      path: profile.profileImage,
      width: _kCircleSize,
      height: _kCircleSize,
      fallback: initials,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: 'Photo preview',
      child: ExcludeSemantics(
        child: SizedBox(
          width: _kBoxSize,
          height: _kBoxSize,
          child: Stack(
            alignment: Alignment.center,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(_kBoxRadius),
                child: const CustomPaint(
                  size: Size.square(_kBoxSize),
                  painter: _CheckerPainter(),
                ),
              ),
              Container(
                width: _kCircleSize,
                height: _kCircleSize,
                clipBehavior: Clip.antiAlias,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.action,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary,
                      spreadRadius: _kRingWidth,
                    ),
                  ],
                ),
                child: _photo(),
              ),
              const CustomPaint(
                size: Size.square(_kCircleSize),
                painter: _DashedRingPainter(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CheckerPainter extends CustomPainter {
  const _CheckerPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = AppColors.white);
    final dark = Paint()..color = AppColors.surface;
    final cells = (size.width / _kChecker).ceil();
    for (var row = 0; row < cells; row++) {
      for (var col = 0; col < cells; col++) {
        if ((row + col).isEven) {
          canvas.drawRect(
            Rect.fromLTWH(
              col * _kChecker,
              row * _kChecker,
              _kChecker,
              _kChecker,
            ),
            dark,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(_CheckerPainter oldDelegate) => false;
}

class _DashedRingPainter extends CustomPainter {
  const _DashedRingPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _kDashWidth
      ..color = AppColors.white.withValues(alpha: _kDashAlpha);
    final ring = Path()..addOval(Offset.zero & size);
    for (final metric in ring.computeMetrics()) {
      for (var at = 0.0; at < metric.length; at += _kDashLength + _kDashGap) {
        canvas.drawPath(metric.extractPath(at, at + _kDashLength), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedRingPainter oldDelegate) => false;
}
