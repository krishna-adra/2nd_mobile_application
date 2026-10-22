import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../learn/remote_image.dart' show kImageDecodeWidth;

const double _kShapeAlpha = 0.5;
const double _kShapeTopRatio = 0.55;
const double _kShapeBottomRatio = 0.25;

/// Dark poster of a help video: the YouTube thumbnail when there is one,
/// a blue diagonal accent behind it and a white play badge in the middle.
class HelpVideoPoster extends StatelessWidget {
  const HelpVideoPoster({
    super.key,
    required this.thumbnailUrl,
    required this.height,
    required this.playSize,
    this.width,
    this.radius = 0,
  });

  final String thumbnailUrl;
  final double height;
  final double playSize;
  final double? width;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final shownWidth = width;
    final decodeWidth = shownWidth == null || !shownWidth.isFinite
        ? kImageDecodeWidth
        : (shownWidth * MediaQuery.devicePixelRatioOf(context))
              .round()
              .clamp(1, kImageDecodeWidth);
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: SizedBox(
          width: width,
          height: height,
          child: Stack(
            fit: StackFit.expand,
            alignment: Alignment.center,
            children: [
              const ColoredBox(color: AppColors.ink),
              ClipPath(
                clipper: const _DiagonalClipper(),
                child: ColoredBox(
                  color: AppColors.primary.withValues(alpha: _kShapeAlpha),
                ),
              ),
              if (thumbnailUrl.isNotEmpty)
                Image.network(
                  thumbnailUrl,
                  fit: BoxFit.cover,
                  cacheWidth: decodeWidth,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
              Center(
                child: Container(
                  width: playSize,
                  height: playSize,
                  decoration: const BoxDecoration(
                    color: AppColors.white,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    AppIcons.playArrow,
                    size: playSize * 0.57,
                    color: AppColors.ink,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DiagonalClipper extends CustomClipper<Path> {
  const _DiagonalClipper();

  @override
  Path getClip(Size size) => Path()
    ..lineTo(size.width * _kShapeTopRatio, 0)
    ..lineTo(size.width * _kShapeBottomRatio, size.height)
    ..lineTo(0, size.height)
    ..close();

  @override
  bool shouldReclip(_DiagonalClipper oldClipper) => false;
}
