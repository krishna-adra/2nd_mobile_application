import 'package:flutter/material.dart';

import '../../../app/professional/learn/video_player_screen.dart';
import '../../../config/app_config.dart';
import '../../../config/founders_media.dart';
import '../../../public/app_icons.dart';
import '../../../public/app_images.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../utils/toast.dart';
import 'cdn_image.dart';

const double _kCardHeight = 200;
const double _kWordmarkWidth = 240;
const double _kPlaySize = 64;
const double _kPlayIcon = 36;
const String _kTitle = 'Founders’ message';
const String _kUnavailable = 'The founders’ video is not available right now.';

/// Poster of the founders' video with an orange play badge. The whole poster
/// is tappable and opens the in-app player (the web plays the same mp4 from
/// the CDN); without a CDN address it tells the user instead.
class FoundersVideoCard extends StatelessWidget {
  const FoundersVideoCard({super.key, this.base});

  /// CDN base the video and poster are read from; defaults to [AppConfig.cdnBaseUrl].
  final String? base;

  void _play(BuildContext context) {
    final url = foundersVideoUrl(base: base ?? AppConfig.cdnBaseUrl);
    if (url.isEmpty) {
      showToast(context, _kUnavailable);
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            VideoPlayerScreen(title: _kTitle, headerTitle: _kTitle, url: url),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final fallback = ColoredBox(
      color: AppColors.white,
      child: Center(
        child: Image.asset(
          AppImages.brandWordmark,
          width: _kWordmarkWidth,
          excludeFromSemantics: true,
        ),
      ),
    );
    return ClipRRect(
      borderRadius: AppRadius.cardRadius,
      child: Semantics(
        button: true,
        label: 'Play founders’ message video',
        child: Material(
          color: AppColors.white,
          child: InkWell(
            onTap: () => _play(context),
            child: Container(
              height: _kCardHeight,
              decoration: BoxDecoration(
                borderRadius: AppRadius.cardRadius,
                border: Border.all(color: AppColors.border),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned.fill(
                    child: CdnImage(
                      path: kFoundersPosterPath,
                      base: base,
                      fallback: fallback,
                      width: double.infinity,
                      height: _kCardHeight,
                    ),
                  ),
                  Container(
                    width: _kPlaySize,
                    height: _kPlaySize,
                    decoration: const BoxDecoration(
                      color: AppColors.action,
                      shape: BoxShape.circle,
                    ),
                    child: const ExcludeSemantics(
                      child: Icon(
                        AppIcons.playArrow,
                        size: _kPlayIcon,
                        color: AppColors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
