import 'dart:ui' show PathMetric;

import 'package:flutter/widgets.dart';

const double _kDashLength = 6;
const double _kGapLength = 4;

/// Paints a dashed outline around a rounded rectangle or a circle.
class DashedBorderPainter extends CustomPainter {
  const DashedBorderPainter({
    required this.color,
    this.radius = 0,
    this.strokeWidth = 1,
    this.isCircle = false,
  });

  final Color color;
  final double radius;
  final double strokeWidth;
  final bool isCircle;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final path = Path();
    if (isCircle) {
      path.addOval(rect);
    } else {
      path.addRRect(RRect.fromRectAndRadius(rect, Radius.circular(radius)));
    }
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    for (final PathMetric metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        canvas.drawPath(
          metric.extractPath(distance, distance + _kDashLength),
          paint,
        );
        distance += _kDashLength + _kGapLength;
      }
    }
  }

  @override
  bool shouldRepaint(DashedBorderPainter old) =>
      old.color != color ||
      old.radius != radius ||
      old.strokeWidth != strokeWidth ||
      old.isCircle != isCircle;
}
