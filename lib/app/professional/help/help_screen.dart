import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../components/common/layout/app_refresh.dart';
import '../../../components/common/skeleton/help_list_skeleton.dart';
import '../../../components/professional/agents/navi_fab.dart';
import '../../../components/professional/help/help_featured_card.dart';
import '../../../components/professional/help/help_list_label.dart';
import '../../../components/professional/help/help_video_row.dart';
import '../../../components/professional/learn/load_state_view.dart';
import '../../../components/professional/learn/sub_page_header.dart';
import '../../../components/professional/learn/support_card.dart';
import '../../../config/app_config.dart';
import '../../../models/professional/help_video.dart';
import '../../../store/professional/help_store.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../utils/external_link.dart';
import '../../common/app_routes.dart';
import 'help_video_screen.dart';

const double _kListTop = 16;
const double _kListGap = 14;

/// Help videos (web: help page): a featured video, the full list and a
/// support shortcut. Tapping a video opens its detail page.
class HelpScreen extends StatefulWidget {
  const HelpScreen({
    super.key,
    this.naviRoute = AppRoutes.navi,
    this.isSupportShown = true,
  });

  /// Where the Navi button leads; the employer side passes its own route.
  final String naviRoute;

  /// Whether the "Still stuck?" support card ends the list.
  final bool isSupportShown;

  @override
  State<HelpScreen> createState() => _HelpScreenState();
}

class _HelpScreenState extends State<HelpScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<HelpStore>().resetAndLoad();
    });
  }

  void _contactSupport() => openEmailApp(context, to: AppConfig.supportEmail);

  void _openVideo(List<HelpVideo> videos, HelpVideo video) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => HelpVideoScreen(
          video: video,
          naviRoute: widget.naviRoute,
          upNext: videos.where((v) => v.id != video.id).toList(),
        ),
      ),
    );
  }

  Widget _list(HelpStore store, List<HelpVideo> videos) {
    return AppRefresh(
      onRefresh: store.refresh,
      failure: () => store.error,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.gutter,
          _kListTop,
          AppSpacing.gutter,
          AppSpacing.xl,
        ),
        children: [
          HelpFeaturedCard(
            video: videos.first,
            onTap: () => _openVideo(videos, videos.first),
          ),
          const SizedBox(height: _kListGap),
          const Padding(
            padding: EdgeInsets.only(
              top: AppSpacing.xs,
              bottom: AppSpacing.xxs,
            ),
            child: HelpListLabel('All videos'),
          ),
          for (final video in videos) ...[
            const SizedBox(height: AppSpacing.sm),
            HelpVideoRow(video: video, onTap: () => _openVideo(videos, video)),
          ],
          if (widget.isSupportShown) ...[
            const SizedBox(height: _kListGap),
            SupportCard(onContact: _contactSupport),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<HelpStore>();
    final videos = store.videos;
    return Scaffold(
      backgroundColor: AppColors.bg,
      floatingActionButton: NaviFab(route: widget.naviRoute),
      body: Column(
        children: [
          const SubPageHeader(title: 'Help videos'),
          Expanded(
            child: LoadStateView(
              loadingView: const HelpListSkeleton(),
              isLoading:
                  store.isLoading || (!store.isLoaded && store.error == null),
              hasData: videos.isNotEmpty,
              error: store.error,
              onRetry: store.refresh,
              onRefresh: store.refresh,
              emptyTitle: 'No help videos found',
              emptyMessage: 'Check back soon for new videos.',
              builder: (_) => _list(store, videos),
            ),
          ),
        ],
      ),
    );
  }
}
