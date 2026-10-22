import 'dart:async';

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import 'video_controls_bar.dart';

const Duration _kHideDelay = Duration(seconds: 3);
const Duration _kFade = Duration(milliseconds: 200);
const double _kBadgeSize = 64;
const double _kBadgeIcon = 36;

/// The picture area of a video: the video letterboxed inside a dark frame that
/// fills its parent, with the control bar attached to the bottom edge (like the
/// web's native `<video controls>`). Tapping the video shows or hides the
/// controls; while playing they hide after 3 seconds. A play badge sits in the
/// middle only until the first play.
class VideoFrame extends StatefulWidget {
  const VideoFrame({
    super.key,
    required this.controller,
    required this.onToggleFullscreen,
    this.isFullscreen = false,
  });

  final VideoPlayerController controller;
  final VoidCallback onToggleFullscreen;
  final bool isFullscreen;

  @override
  State<VideoFrame> createState() => _VideoFrameState();
}

class _VideoFrameState extends State<VideoFrame> {
  Timer? _hideTimer;
  bool _controlsVisible = true;
  bool _hasStarted = false;
  bool _wasPlaying = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_handleValue);
    _handleValue();
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    widget.controller.removeListener(_handleValue);
    super.dispose();
  }

  void _handleValue() {
    final value = widget.controller.value;
    if (value.isPlaying == _wasPlaying && (_hasStarted || !value.isPlaying)) {
      return;
    }
    _wasPlaying = value.isPlaying;
    if (value.isPlaying) _hasStarted = true;
    if (!mounted) return;
    setState(() => _controlsVisible = true);
    _restartHideTimer();
  }

  void _restartHideTimer() {
    _hideTimer?.cancel();
    if (!widget.controller.value.isPlaying) return;
    _hideTimer = Timer(_kHideDelay, () {
      if (mounted) setState(() => _controlsVisible = false);
    });
  }

  void _handleTap() {
    if (!_hasStarted) {
      widget.controller.play();
      return;
    }
    setState(() => _controlsVisible = !_controlsVisible);
    _restartHideTimer();
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final fade = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : _kFade;
    Widget bar = VideoControlsBar(
      controller: controller,
      isFullscreen: widget.isFullscreen,
      onToggleFullscreen: widget.onToggleFullscreen,
    );
    if (widget.isFullscreen) bar = SafeArea(top: false, child: bar);
    return ColoredBox(
      color: AppColors.heading,
      child: Stack(
        fit: StackFit.expand,
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _handleTap,
            child: Center(
              child: AspectRatio(
                aspectRatio: controller.value.aspectRatio,
                child: VideoPlayer(controller),
              ),
            ),
          ),
          ValueListenableBuilder<VideoPlayerValue>(
            valueListenable: controller,
            builder: (context, value, _) => value.isBuffering
                ? const Center(
                    child: CircularProgressIndicator(color: AppColors.white),
                  )
                : const SizedBox.shrink(),
          ),
          if (!_hasStarted)
            Center(
              child: Semantics(
                button: true,
                label: 'Play video',
                child: GestureDetector(
                  onTap: _handleTap,
                  child: Container(
                    width: _kBadgeSize,
                    height: _kBadgeSize,
                    decoration: const BoxDecoration(
                      color: AppColors.action,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      AppIcons.playArrow,
                      size: _kBadgeIcon,
                      color: AppColors.white,
                    ),
                  ),
                ),
              ),
            ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: IgnorePointer(
              ignoring: !_controlsVisible,
              child: AnimatedOpacity(
                opacity: _controlsVisible ? 1 : 0,
                duration: fade,
                child: Listener(
                  onPointerDown: (_) => _restartHideTimer(),
                  child: bar,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
