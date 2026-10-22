import 'package:flutter/material.dart';

import '../../../components/common/layout/app_refresh.dart';
import '../../../components/common/skeleton/media_card_list_skeleton.dart';

import 'package:provider/provider.dart';

import '../../../components/professional/learn/header_icon_button.dart';
import '../../../components/professional/learn/learn_actions.dart';
import '../../../components/professional/learn/load_state_view.dart';
import '../../../components/professional/learn/on_demand_card.dart';
import '../../../components/professional/learn/pill_chip_bar.dart';
import '../../../components/professional/learn/sub_page_header.dart';
import '../../../models/professional/learning_post.dart';
import '../../../public/app_icons.dart';
import '../../../store/professional/on_demand_store.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';

const String _allLabel = 'All';

/// Full list of recordings with category chips and search (web: see-all
/// page, `q=recording`).
class OnDemandScreen extends StatefulWidget {
  const OnDemandScreen({super.key});

  @override
  State<OnDemandScreen> createState() => _OnDemandScreenState();
}

class _OnDemandScreenState extends State<OnDemandScreen> {
  final TextEditingController _search = TextEditingController();
  int _category = 0;
  bool _searching = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<OnDemandStore>().load();
    });
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _toggleSearch() {
    setState(() {
      _searching = !_searching;
      if (!_searching) _search.clear();
    });
  }

  List<LearningPost> _visible(
    List<LearningPost> posts,
    List<String> categories,
  ) {
    final category = _category == 0 || _category > categories.length
        ? null
        : categories[_category - 1];
    final query = _search.text.trim().toLowerCase();
    return posts
        .where((p) => category == null || p.category == category)
        .where((p) => query.isEmpty || p.title.toLowerCase().contains(query))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<OnDemandStore>();
    final categories = store.categories;
    final posts = _visible(store.posts, categories);

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Column(
        children: [
          SubPageHeader(
            title: 'On demand',
            trailing: HeaderIconButton(
              icon: _searching ? AppIcons.close : AppIcons.search,
              label: _searching ? 'Close search' : 'Search',
              onPressed: _toggleSearch,
            ),
          ),
          if (_searching)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.gutter,
                AppSpacing.sm,
                AppSpacing.gutter,
                0,
              ),
              child: TextField(
                controller: _search,
                autofocus: true,
                textInputAction: TextInputAction.search,
                decoration: const InputDecoration(
                  hintText: 'Search videos',
                  prefixIcon: Icon(AppIcons.search),
                ),
                onChanged: (_) => setState(() {}),
              ),
            ),
          if (categories.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: PillChipBar(
                labels: [_allLabel, ...categories],
                selectedIndex: _category,
                onSelected: (i) => setState(() => _category = i),
              ),
            ),
          Expanded(
            child: LoadStateView(
              loadingView: const MediaCardListSkeleton(),
              isLoading:
                  store.isLoading || (!store.isLoaded && store.error == null),
              hasData: posts.isNotEmpty,
              error: store.error,
              onRetry: store.refresh,
              onRefresh: store.refresh,
              emptyTitle: 'No videos found',
              emptyMessage: 'Try another category or search term.',
              builder: (_) => AppRefresh(
                onRefresh: store.refresh,
                failure: () => store.error,
                child: ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.gutter,
                    AppSpacing.md,
                    AppSpacing.gutter,
                    AppSpacing.gutter,
                  ),
                  itemCount: posts.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.cardGap),
                  itemBuilder: (_, i) => OnDemandCard(
                    post: posts[i],
                    onTap: () => playVideo(context, posts[i]),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
