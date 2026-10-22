import 'package:flutter/material.dart';

import '../../../config/app_config.dart';
import '../../../config/cdn_url.dart';
import '../../../stylesheet/app_colors.dart';
import '../learn/remote_image.dart' show kImageDecodeWidth;

/// Base URL of the media CDN, supplied at build time:
/// `--dart-define=CDN_BASE_URL=...` (web: `NEXT_PUBLIC_URL_SECOND_CAREERS_CDN`).
/// Empty in mock mode, where every image falls back to [CdnImage.fallback].
String get kCdnBaseUrl => AppConfig.cdnBaseUrl;

/// The full address of a CDN [path] under [base], or '' when there is none.
/// See [resolveCdnUrl] for the accepted forms.
String buildCdnUrl(String base, String path) =>
    resolveCdnUrl(path, base: base) ?? '';

/// A picture served from the CDN (`kCdnBaseUrl + path`). Shows [fallback]
/// when there is no path, no CDN configured, or the download fails.
class CdnImage extends StatelessWidget {
  const CdnImage({
    super.key,
    required this.path,
    required this.fallback,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.decodeWidth = kImageDecodeWidth,
    this.base,
  });

  final String path;
  final Widget fallback;
  final double? width;
  final double? height;
  final BoxFit fit;

  /// Pixel width the picture is decoded at; pass a small value for avatars and logos.
  final int decodeWidth;

  /// CDN base the [path] is joined to (the build-time CDN by default).
  final String? base;

  @override
  Widget build(BuildContext context) {
    final url = buildCdnUrl(base ?? kCdnBaseUrl, path);
    if (url.isEmpty) return fallback;
    final w = width;
    final decoded = w != null && w.isFinite && decodeWidth == kImageDecodeWidth
        ? (w * MediaQuery.devicePixelRatioOf(context)).round().clamp(
            1,
            kImageDecodeWidth,
          )
        : decodeWidth;
    return ColoredBox(
      color: AppColors.surface,
      child: Image.network(
        url,
        width: width,
        height: height,
        fit: fit,
        cacheWidth: decoded,
        excludeFromSemantics: true,
        gaplessPlayback: true,
        frameBuilder: (_, child, frame, wasSync) => wasSync
            ? child
            : AnimatedOpacity(
                opacity: frame == null ? 0 : 1,
                duration: const Duration(milliseconds: 180),
                child: child,
              ),
        errorBuilder: (_, _, _) => fallback,
      ),
    );
  }
}
