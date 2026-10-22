import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../components/common/layout/app_refresh.dart';
import '../../../components/common/layout/refreshable_state.dart';
import '../../../components/common/layout/tab_revisit.dart';
import '../../../components/employer/nav/employer_top_bar.dart';
import '../../../components/employer/pool/pool_empty_view.dart';
import '../../../components/employer/pool/pool_error_view.dart';
import '../../../components/employer/pool/pool_filter_chips_row.dart';
import '../../../components/employer/pool/pool_filter_sheet.dart';
import '../../../components/employer/pool/pool_results_list.dart';
import '../../../components/employer/pool/pool_search_bar.dart';
import '../../../components/employer/pool/pool_skeleton.dart';
import '../../../components/employer/tour/employer_pool_tour.dart';
import '../../../components/professional/tour/tour_keys.dart';
import '../../../json/common/auth_json.dart';
import '../../../json/employer/pool_profile_json.dart';
import '../../../store/employer/employer_nav_store.dart';
import '../../../store/employer/employer_pool_store.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../../utils/toast.dart';
import '../../../validate/employer/pool_validators.dart';
import '../../common/offline/network_error.dart';
import 'pool_actions.dart';

/// Load the next page when this close to the end of the list.
const double _kLoadMoreThreshold = 300;

/// Pool tab (boards App-Emp-Pool, PoolLoading, PoolEmpty): talent pool search
/// with filters and result cards that load page after page while scrolling. Loads the first page when the tab
/// is first shown. Renders its own `EmployerTopBar` and no Scaffold.
class EmployerPoolScreen extends StatefulWidget {
  const EmployerPoolScreen({super.key});

  @override
  State<EmployerPoolScreen> createState() => _EmployerPoolScreenState();
}

class _EmployerPoolScreenState extends State<EmployerPoolScreen>
    with TabRevisit {
  final _search = TextEditingController();
  final _searchFocus = FocusNode();
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_handleScroll);
  }

  @override
  void dispose() {
    _scroll.removeListener(_handleScroll);
    _search.dispose();
    _searchFocus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  void onTabRevisit() {
    _search.clear();
    _searchFocus.unfocus();
    _scrollToTop();
    unawaited(context.read<EmployerPoolStore>().resetAndLoad());
  }

  void _handleScroll() {
    final position = _scroll.position;
    if (position.maxScrollExtent - position.pixels > _kLoadMoreThreshold) {
      return;
    }
    final store = context.read<EmployerPoolStore>();
    if (store.loadMoreError == null) unawaited(store.loadMore());
  }

  /// A new search or filter starts a new list: show it from the top.
  void _scrollToTop() {
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  void _loadWhenShown(EmployerTab tab, EmployerPoolStore store) {
    if (tab != EmployerTab.pool || store.hasLoaded || store.isLoading) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(store.load());
    });
  }

  void _submitSearch(String text) {
    if (text.trim().isEmpty) {
      showToast(context, kPoolSearchRequired);
      return;
    }
    _searchFocus.unfocus();
    _scrollToTop();
    unawaited(context.read<EmployerPoolStore>().search(text));
  }

  void _clearSearch() {
    _search.clear();
    final store = context.read<EmployerPoolStore>();
    if (store.searchText.isEmpty) return;
    _scrollToTop();
    unawaited(store.clearSearch());
  }

  Future<void> _openFilters() async {
    final store = context.read<EmployerPoolStore>();
    final (auth, data) = await (AuthJson.load(), PoolProfileJson.load()).wait;
    if (!mounted) return;
    final result = await PoolFilterSheet.show(
      context,
      initial: store.filters,
      auth: auth,
      data: data,
    );
    if (result == null) return;
    _scrollToTop();
    unawaited(store.applyFilters(result));
  }

  void _clearFilters(EmployerPoolStore store) {
    _scrollToTop();
    unawaited(store.clearFilters());
  }

  void _removeFilter(EmployerPoolStore store, String label) {
    _scrollToTop();
    unawaited(store.removeFilter(label));
  }

  Widget _body(EmployerPoolStore store) {
    if (store.isLoading ||
        !store.hasLoaded && store.error == null && !store.isOffline) {
      return const SingleChildScrollView(
        physics: NeverScrollableScrollPhysics(),
        padding: EdgeInsets.only(top: 18),
        child: PoolSkeleton(),
      );
    }
    if (store.error != null || store.isOffline) {
      return RefreshableState(
        onRefresh: store.refresh,
        child: PoolErrorView(
          message: store.error ?? kOfflineMessage,
          onRetry: store.retry,
        ),
      );
    }
    if (store.professionals.isEmpty) {
      return AppRefresh(
        onRefresh: store.refresh,
        failure: () => store.refreshError,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.gutter,
                  18,
                  AppSpacing.gutter,
                  0,
                ),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    poolResultSummary(shown: 0, total: 0),
                    style: AppText.labelLarge.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              PoolEmptyView(
                hasQuery: store.hasQuery,
                hasFilters: !store.filters.isEmpty,
                onClearFilters: () => _clearFilters(store),
                onEditSearch: _searchFocus.requestFocus,
              ),
            ],
          ),
        ),
      );
    }
    return PoolResultsList(
      controller: _scroll,
      professionals: store.professionals,
      total: store.total,
      isLoadingMore: store.isLoadingMore,
      loadMoreError: store.loadMoreError,
      onView: (p) => PoolActions.openProfile(context, p),
      onInvite: (p) => PoolActions.invite(context, p),
      onShare: (p) => PoolActions.share(context, p),
      onRefresh: store.refresh,
      refreshFailure: () => store.refreshError,
      onRetryMore: () => unawaited(store.loadMore()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<EmployerPoolStore>();
    _loadWhenShown(
      context.select<EmployerNavStore, EmployerTab>((n) => n.tab),
      store,
    );
    final chips = store.filters.chipLabels;
    return ColoredBox(
      color: AppColors.bg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const EmployerTopBar(),
          const EmployerPoolTour(),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.gutter,
              AppSpacing.md,
              AppSpacing.gutter,
              AppSpacing.xs,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    'Talent pool',
                    style: AppText.titleLarge.copyWith(letterSpacing: -0.3),
                  ),
                ),
                Text(
                  'Browse curated professionals',
                  style: AppText.bodySmall.copyWith(fontSize: 12, height: 1.4),
                ),
              ],
            ),
          ),
          PoolSearchBar(
            key: TourKeys.poolSearch,
            controller: _search,
            focusNode: _searchFocus,
            onSubmitted: _submitSearch,
            onClear: _clearSearch,
            onFilters: _openFilters,
            activeFilterCount: store.filters.activeCount,
          ),
          if (chips.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            PoolFilterChipsRow(
              labels: chips,
              onRemove: (label) => _removeFilter(store, label),
            ),
          ],
          Expanded(child: _body(store)),
        ],
      ),
    );
  }
}
