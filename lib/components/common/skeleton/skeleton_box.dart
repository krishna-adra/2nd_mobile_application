import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import 'skeleton.dart';

/// A grey placeholder shape that pulses inside a [Skeleton]. Use
/// `SkeletonBox.circle` for avatars.
class SkeletonBox extends StatelessWidget {
  const SkeletonBox({
    super.key,
    this.width,
    this.height = 14,
    this.radius = AppRadius.control / 2,
  });

  const SkeletonBox.circle({super.key, required double size})
    : width = size,
      height = size,
      radius = size / 2;

  final double? width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final color = Skeleton.of(context);
    final decoration = BorderRadius.circular(radius);
    if (color == null) {
      return Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: AppColors.border,
          borderRadius: decoration,
        ),
      );
    }
    return AnimatedBuilder(
      animation: color,
      builder: (_, _) => Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: color.value ?? AppColors.border,
          borderRadius: decoration,
        ),
      ),
    );
  }
}
