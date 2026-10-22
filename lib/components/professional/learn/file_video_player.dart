import 'dart:async';

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../../../stylesheet/app_colors.dart';
import 'video_error_view.dart';
import 'video_frame.dart';
import 'video_fullscreen_page.dart';

const double _kDefaultAspect = 16 / 9;

/// Plays a direct video file or HLS stream (mp4, webm, m3u8 ...) with
/// play/pause, seeking and fullscreen; shows a spinner while it loads and the
/// "Open in browser" fallback when it fails.
class FileVideoPlayer extends StatefulWidget {
  const FileVideoPlayer({super.key, required this.url});

  final String url;

  @override
  State<FileVideoPlayer> createState() => _FileVideoPlayerState();
}

class _FileVideoPlayerState extends State<FileVideoPlayer> {
  VideoPlayerController? _controller;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    final previous = _controller;
    final controller = VideoPlayerController.networkUrl(Uri.parse(widget.url));
    setState(() {
      _controller = controller;
      _failed = false;
    });
    unawaited(previous?.dispose());
    try {
      await controller.initialize();
      await controller.play();
    } on Exception {
      if (mounted) setState(() => _failed = true);
    }
    if (mounted) setState(() {});
  }

  Future<void> _openFullscreen() async {
    final controller = _controller;
    if (controller == null) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => VideoFullscreenPage(controller: controller),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    if (_failed || (controller != null && controller.value.hasError)) {
      return AspectRatio(
        aspectRatio: _kDefaultAspect,
        child: VideoErrorView(url: widget.url, onRetry: _start),
      );
    }
    if (controller == null || !controller.value.isInitialized) {
      return const AspectRatio(
        aspectRatio: _kDefaultAspect,
        child: ColoredBox(
          color: AppColors.heading,
          child: Center(
            child: CircularProgressIndicator(color: AppColors.white),
          ),
        ),
      );
    }
    return AspectRatio(
      aspectRatio: _kDefaultAspect,
      child: VideoFrame(
        controller: controller,
        onToggleFullscreen: _openFullscreen,
      ),
    );
  }
}
