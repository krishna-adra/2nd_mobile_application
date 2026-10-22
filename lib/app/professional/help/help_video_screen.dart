import 'package:flutter/material.dart';

import '../../../components/professional/agents/navi_fab.dart';
import '../../../components/professional/help/help_list_label.dart';
import '../../../components/professional/help/help_video_poster.dart';
import '../../../components/common/expandable_text.dart';
import '../../../components/professional/help/help_video_row.dart';
import '../../../components/professional/learn/sub_page_header.dart';
import '../../../models/professional/help_video.dart';
import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../../utils/external_link.dart';
import '../../../utils/video_source.dart';
import '../../common/app_routes.dart';
import '../learn/video_player_screen.dart';

const double _kPlayerHeight = 220;
const double _kPlaySize = 64;
const String _kWatchUrl = 'https://www.youtube.com/watch?v=';

/// One help video: player area, title, description, a "Watch on YouTube" link
/// and the other videos under "Up next". The play badge opens the in-app
/// player; "Watch on YouTube" opens the video in YouTube or the browser.
class HelpVideoScreen extends StatelessWidget {
  const HelpVideoScreen({
    super.key,
    required this.video,
    this.upNext = const [],
    this.naviRoute = AppRoutes.navi,
  });

  final HelpVideo video;
  final List<HelpVideo> upNext;

  /// Where the Navi button leads; the employer side passes its own route.
  final String naviRoute;

  void _play(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            VideoPlayerScreen(title: video.title, url: video.embedUrl),
      ),
    );
  }

  void _watch(BuildContext context) {
    final id = VideoSource.parse(video.embedUrl)?.id ?? '';
    openUrl(
      context,
      id.isEmpty ? video.embedUrl : '$_kWatchUrl$id',
      failureMessage: 'Could not open the video.',
    );
  }

  void _openVideo(BuildContext context, HelpVideo next) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute<void>(
        builder: (_) => HelpVideoScreen(
          video: next,
          naviRoute: naviRoute,
          upNext: upNext.where((v) => v.id != next.id).toList(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      floatingActionButton: NaviFab(route: naviRoute),
      body: Column(
        children: [
          const SubPageHeader(title: 'Help videos'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(bottom: AppSpacing.xl),
              children: [
                Semantics(
                  button: true,
                  label: 'Play ${video.title}',
                  child: GestureDetector(
                    onTap: () => _play(context),
                    child: HelpVideoPoster(
                      thumbnailUrl: video.thumbnailUrl,
                      height: _kPlayerHeight,
                      playSize: _kPlaySize,
                      width: double.infinity,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.gutter,
                    18,
                    AppSpacing.gutter,
                    0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          video.title,
                          style: AppText.titleLarge.copyWith(
                            fontSize: 18,
                            height: 1.3,
                            letterSpacing: -0.2,
                          ),
                        ),
                      ),
                      if (video.description.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.xs),
                        ExpandableText(video.description),
                      ],
                      const SizedBox(height: AppSpacing.xxs),
                      TextButton.icon(
                        onPressed: () => _watch(context),
                        icon: const Icon(AppIcons.openInNew, size: 18),
                        label: Text(
                          'Watch on YouTube',
                          style: AppText.bodyMedium.copyWith(
                            fontWeight: FontWeight.w800,
                            color: AppColors.primaryDark,
                          ),
                        ),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.primaryDark,
                          minimumSize: const Size(0, 44),
                          padding: EdgeInsets.zero,
                        ),
                      ),
                    ],
                  ),
                ),
                if (upNext.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.gutter,
                      10,
                      AppSpacing.gutter,
                      0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const HelpListLabel('Up next'),
                        for (final next in upNext) ...[
                          const SizedBox(height: 10),
                          HelpVideoRow(
                            video: next,
                            onTap: () => _openVideo(context, next),
                          ),
                        ],
                      ],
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
