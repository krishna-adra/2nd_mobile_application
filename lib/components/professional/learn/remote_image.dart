import 'package:flutter/material.dart';

import '../../../config/app_config.dart';
import '../../../config/cdn_url.dart';
import '../../../stylesheet/app_colors.dart';

/// Base address of the media CDN (web: `NEXT_PUBLIC_URL_SECOND_CAREERS_CDN`),
/// supplied at build time with `--dart-define=CDN_BASE_URL=...`.
String get kCdnBaseUrl => AppConfig.cdnBaseUrl;

/// Decode width in pixels: large enough for any card, small enough to keep
/// big source photos from stalling scrolling.
const int kImageDecodeWidth = 720;
const Duration _kFadeDuration = Duration(milliseconds: 180);

/// An image from the CDN with a bundled fallback for missing paths, mock
/// mode and load failures. Decorative: hidden from screen readers.
///
/// The box is always sized by [width]/[height] (or [aspectRatio] when only a
/// width is known) and the picture is cropped with [fit], so any source
/// ratio fills it without stretching. While loading it shows a flat surface.
class RemoteImage extends StatelessWidget {
  const RemoteImage({
    super.key,
    required this.path,
    required this.fallback,
    this.width,
    this.height,
    this.aspectRatio,
    this.fit = BoxFit.cover,
    this.borderRadius = BorderRadius.zero,
  });

  /// CDN-relative path or absolute address from the API; may be empty.
  final String path;

  /// Asset path from `AppImages`.
  final String fallback;
  final double? width;
  final double? height;

  /// Width / height of the box when [height] is not fixed (e.g. 16 / 9).
  final double? aspectRatio;
  final BoxFit fit;
  final BorderRadius borderRadius;

  String? get _address => resolveCdnUrl(path);

  /// Decode width: the box width in device pixels when known, else the cap.
  int _decodeWidth(BuildContext context) {
    final w = width;
    if (w == null || !w.isFinite) return kImageDecodeWidth;
    return (w * MediaQuery.devicePixelRatioOf(context)).round().clamp(
      1,
      kImageDecodeWidth,
    );
  }

  Widget _asset(int decodeWidth) => Image.asset(
    fallback,
    width: double.infinity,
    height: double.infinity,
    fit: fit,
    cacheWidth: decodeWidth,
    excludeFromSemantics: true,
  );

  @override
  Widget build(BuildContext context) {
    final address = _address;
    final decodeWidth = _decodeWidth(context);
    Widget box = ClipRRect(
      borderRadius: borderRadius,
      child: ColoredBox(
        color: AppColors.surface,
        child: address == null
            ? _asset(decodeWidth)
            : Image.network(
                address,
                width: double.infinity,
                height: double.infinity,
                fit: fit,
                cacheWidth: decodeWidth,
                excludeFromSemantics: true,
                frameBuilder: (_, child, frame, wasSync) => wasSync
                    ? child
                    : AnimatedOpacity(
                        opacity: frame == null ? 0 : 1,
                        duration: _kFadeDuration,
                        child: child,
                      ),
                errorBuilder: (_, _, _) => _asset(decodeWidth),
              ),
      ),
    );
    if (aspectRatio != null && height == null) {
      box = AspectRatio(aspectRatio: aspectRatio!, child: box);
    }
    if (width != null || height != null) {
      box = SizedBox(width: width, height: height, child: box);
    }
    return box;
  }
}
