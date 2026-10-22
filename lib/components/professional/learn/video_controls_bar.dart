import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_text.dart';

const double _kControlSize = 44;
const double _kScrimAlpha = 0.7;
final LinearGradient _kScrim = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [
    AppColors.heading.withValues(alpha: 0),
    AppColors.heading.withValues(alpha: _kScrimAlpha),
  ],
);
const int _kSecondsPerMinute = 60;
const int _kSecondsPerHour = 3600;

/// Play/pause, seek slider, elapsed time and fullscreen toggle for a
/// `video_player` [controller]. Rebuilds from the controller's value.
class VideoControlsBar extends StatelessWidget {
  const VideoControlsBar({
    super.key,
    required this.controller,
    required this.isFullscreen,
    required this.onToggleFullscreen,
  });

  final VideoPlayerController controller;
  final bool isFullscreen;
  final VoidCallback onToggleFullscreen;

  void _togglePlay(VideoPlayerValue value) {
    if (value.isPlaying) {
      controller.pause();
    } else if (value.duration > Duration.zero &&
        value.position >= value.duration) {
      controller.seekTo(Duration.zero).then((_) => controller.play());
    } else {
      controller.play();
    }
  }

  void _seek(double millis) =>
      controller.seekTo(Duration(milliseconds: millis.round()));

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<VideoPlayerValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        final total = value.duration.inMilliseconds.toDouble();
        final at = value.position.inMilliseconds.toDouble().clamp(0.0, total);
        return DecoratedBox(
          decoration: BoxDecoration(gradient: _kScrim),
          child: Row(
            children: [
              IconButton(
                tooltip: value.isPlaying ? 'Pause' : 'Play',
                constraints: const BoxConstraints.tightFor(
                  width: _kControlSize,
                  height: _kControlSize,
                ),
                onPressed: () => _togglePlay(value),
                icon: Icon(
                  value.isPlaying ? AppIcons.pause : AppIcons.playArrow,
                  color: AppColors.white,
                ),
              ),
              Text(
                _format(value.position),
                style: AppText.bodySmall.copyWith(color: AppColors.white),
              ),
              Expanded(
                child: Slider(
                  value: at,
                  max: total <= 0 ? 1 : total,
                  activeColor: AppColors.white,
                  inactiveColor: AppColors.onActionSoft,
                  semanticFormatterCallback: (v) =>
                      _format(Duration(milliseconds: v.round())),
                  onChanged: total <= 0 ? null : _seek,
                ),
              ),
              Text(
                _format(value.duration),
                style: AppText.bodySmall.copyWith(color: AppColors.white),
              ),
              IconButton(
                tooltip: isFullscreen ? 'Exit full screen' : 'Full screen',
                constraints: const BoxConstraints.tightFor(
                  width: _kControlSize,
                  height: _kControlSize,
                ),
                onPressed: onToggleFullscreen,
                icon: Icon(
                  isFullscreen ? AppIcons.fullscreenExit : AppIcons.fullscreen,
                  color: AppColors.white,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

String _format(Duration d) {
  final s = d.inSeconds;
  final minutes = ((s % _kSecondsPerHour) ~/ _kSecondsPerMinute)
      .toString()
      .padLeft(2, '0');
  final seconds = (s % _kSecondsPerMinute).toString().padLeft(2, '0');
  return s >= _kSecondsPerHour
      ? '${s ~/ _kSecondsPerHour}:$minutes:$seconds'
      : '$minutes:$seconds';
}
