import 'package:flutter/material.dart';

import '../../../config/cdn_url.dart';
import '../../../stylesheet/app_colors.dart';

const double _kLoadingRatio = 16 / 9;
const double _kMaxHeightFactor = 1.3;
const int _kDecodeWidth = 720;
const Duration _kFadeDuration = Duration(milliseconds: 180);

/// A picture shown in full at its own aspect ratio: it fills the available
/// width and the height follows the image, so nothing is cropped. Very tall
/// images are capped at 1.3x the width and letterboxed on a neutral surface.
///
/// While loading it holds a 16:9 box. Missing paths and load failures show the
/// bundled [fallback]. Decorative: hidden from screen readers. [provider]
/// replaces the network image (used by tests).
class FullWidthImage extends StatelessWidget {
  const FullWidthImage({
    super.key,
    required this.path,
    required this.fallback,
    this.borderRadius = BorderRadius.zero,
    this.provider,
  });

  /// CDN-relative path or absolute address from the API; may be empty.
  final String path;

  /// Asset path from `AppImages`.
  final String fallback;
  final BorderRadius borderRadius;
  final ImageProvider? provider;

  Widget _loading() =>
      const AspectRatio(aspectRatio: _kLoadingRatio, child: SizedBox.expand());

  Widget _picture(ImageProvider image, {required bool isFallback}) {
    return Image(
      image: image,
      width: double.infinity,
      fit: BoxFit.contain,
      excludeFromSemantics: true,
      frameBuilder: (_, child, frame, wasSync) {
        if (wasSync) return child;
        if (frame == null) return _loading();
        return TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: _kFadeDuration,
          builder: (_, value, _) => Opacity(opacity: value, child: child),
        );
      },
      errorBuilder: isFallback
          ? null
          : (_, _, _) => _picture(AssetImage(fallback), isFallback: true),
    );
  }

  @override
  Widget build(BuildContext context) {
    final address = resolveCdnUrl(path);
    final ImageProvider image =
        provider ??
        (address == null
            ? AssetImage(fallback)
            : ResizeImage.resizeIfNeeded(
                _kDecodeWidth,
                null,
                NetworkImage(address),
              ));
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxHeight = constraints.maxWidth.isFinite
            ? constraints.maxWidth * _kMaxHeightFactor
            : double.infinity;
        return ClipRRect(
          borderRadius: borderRadius,
          child: ColoredBox(
            color: AppColors.surface,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: maxHeight),
              child: _picture(
                image,
                isFallback: address == null && provider == null,
              ),
            ),
          ),
        );
      },
    );
  }
}
