import 'package:flutter/material.dart';

import '../../../utils/video_source.dart';
import 'file_video_player.dart';
import 'video_error_view.dart';
import 'youtube_video_player.dart';

const double _kAspect = 16 / 9;

/// Picks the right in-app player for [url]: the YouTube iframe player, the
/// file player for direct links, or the "Open in browser" view for sources
/// that cannot play in-app (Vimeo, empty or malformed links).
class VideoPlayerView extends StatelessWidget {
  const VideoPlayerView({super.key, required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    final source = VideoSource.parse(url);
    if (source == null || !source.isPlayable) {
      return AspectRatio(
        aspectRatio: _kAspect,
        child: VideoErrorView(
          url: url,
          message: 'This video plays in your browser.',
        ),
      );
    }
    if (source.kind == VideoKind.youtube) {
      return YoutubeVideoPlayer(videoId: source.id, url: url);
    }
    return FileVideoPlayer(url: source.uri.toString());
  }
}
