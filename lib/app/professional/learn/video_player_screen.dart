import 'package:flutter/material.dart';

import '../../../components/professional/learn/sub_page_header.dart';
import '../../../components/professional/learn/video_player_view.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';

/// Inline player page for an on-demand recording (web: the `on_demand_video`
/// modal). [url] is the post's `share_url`.
class VideoPlayerScreen extends StatelessWidget {
  const VideoPlayerScreen({
    super.key,
    required this.title,
    required this.url,
    this.headerTitle = 'On demand',
  });

  final String title;
  final String url;

  /// Title in the top bar.
  final String headerTitle;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Column(
        children: [
          SubPageHeader(title: headerTitle),
          VideoPlayerView(url: url),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.gutter),
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: AppText.titleLarge.copyWith(
                      fontSize: 18,
                      height: 1.3,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
