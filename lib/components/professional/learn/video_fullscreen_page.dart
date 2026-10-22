import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';

import '../../../stylesheet/app_colors.dart';
import 'video_frame.dart';

/// Landscape, immersive view of an already-initialised [controller]. The
/// portrait orientation and system bars come back when the page closes.
class VideoFullscreenPage extends StatefulWidget {
  const VideoFullscreenPage({super.key, required this.controller});

  final VideoPlayerController controller;

  @override
  State<VideoFullscreenPage> createState() => _VideoFullscreenPageState();
}

class _VideoFullscreenPageState extends State<VideoFullscreenPage> {
  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setPreferredOrientations(const [DeviceOrientation.portraitUp]);
    super.dispose();
  }

  void _close() => Navigator.of(context).maybePop();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.heading,
      body: VideoFrame(
        controller: widget.controller,
        isFullscreen: true,
        onToggleFullscreen: _close,
      ),
    );
  }
}
