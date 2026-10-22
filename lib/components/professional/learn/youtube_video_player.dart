import 'dart:async';

import 'package:flutter/material.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import 'video_error_view.dart';

const double _kAspect = 16 / 9;

/// Plays a YouTube video inline with the iframe player's own controls
/// (play/pause, seek, fullscreen). A player error shows the browser fallback.
class YoutubeVideoPlayer extends StatefulWidget {
  const YoutubeVideoPlayer({
    super.key,
    required this.videoId,
    required this.url,
  });

  final String videoId;

  /// The original address, used by the "Open in browser" fallback.
  final String url;

  @override
  State<YoutubeVideoPlayer> createState() => _YoutubeVideoPlayerState();
}

class _YoutubeVideoPlayerState extends State<YoutubeVideoPlayer> {
  late final YoutubePlayerController _controller =
      YoutubePlayerController.fromVideoId(
        videoId: widget.videoId,
        autoPlay: true,
        params: const YoutubePlayerParams(
          showFullscreenButton: true,
          strictRelatedVideos: true,
        ),
      );
  StreamSubscription<YoutubePlayerValue>? _errors;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _errors = _controller.stream.listen((value) {
      if (value.hasError && !_failed && mounted) setState(() => _failed = true);
    });
  }

  @override
  void dispose() {
    _errors?.cancel();
    _controller.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_failed) {
      return AspectRatio(
        aspectRatio: _kAspect,
        child: VideoErrorView(url: widget.url),
      );
    }
    return YoutubePlayer(controller: _controller, aspectRatio: _kAspect);
  }
}
