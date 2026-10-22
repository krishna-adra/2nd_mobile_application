import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../stylesheet/app_text.dart';

const double _kRingSize = 64;
const double _kRingThickness = 7;
const double _kFullTurn = 2 * math.pi;
const double _kPercentMax = 100;

/// Circular progress ring with the percentage in the middle (profile completion).
class CompletionRing extends StatelessWidget {
  const CompletionRing({
    super.key,
    required this.percent,
    required this.color,
    required this.trackColor,
  });

  final int percent;
  final Color color;
  final Color trackColor;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Profile $percent% complete',
      child: ExcludeSemantics(
        child: SizedBox(
          width: _kRingSize,
          height: _kRingSize,
          child: CustomPaint(
            painter: _RingPainter(
              fraction: percent.clamp(0, _kPercentMax) / _kPercentMax,
              color: color,
              trackColor: trackColor,
            ),
            child: Center(
              child: Text(
                '$percent%',
                style: AppText.bodyLarge.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.fraction,
    required this.color,
    required this.trackColor,
  });

  final double fraction;
  final Color color;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final arcRect = rect.deflate(_kRingThickness / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _kRingThickness
      ..strokeCap = StrokeCap.butt;
    canvas.drawArc(arcRect, 0, _kFullTurn, false, paint..color = trackColor);
    if (fraction > 0) {
      canvas.drawArc(
        arcRect,
        -math.pi / 2,
        _kFullTurn * fraction,
        false,
        paint..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.fraction != fraction ||
      old.color != color ||
      old.trackColor != trackColor;
}
