import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/common/offline/network_error.dart';
import '../../common/layout/app_refresh.dart';
import '../../../json/employer/employer_home_json.dart';
import '../../../models/employer/home_job.dart';
import '../../../models/employer/home_job_status.dart';
import '../../../public/app_icons.dart';
import '../../../store/employer/employer_home_store.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../common/buttons/accent_button.dart';
import '../../professional/jobs/job_search_bar.dart';
import '../../professional/tour/tour_keys.dart';
import 'home_allowance_card.dart';
import 'home_cards_skeleton.dart';
import 'home_empty_view.dart';
import 'home_filter_chip.dart';
import 'home_job_card.dart';
import 'home_radio_sheet.dart';
import 'home_summary_skeleton.dart';

const double _kListBottomPadding = 128;
const double _kCardGap = 14;
const String _kSortDefaultLabel = 'Default';

/// Everything under the Home header: allowances, search, filters, the post
/// button and the job cards or their empty and loading states. Reads the
/// [EmployerHomeStore]; the screen supplies what each card action does.
class HomeJobList extends StatefulWidget {
  const HomeJobList({
    super.key,
    required this.onPostJob,
    required this.onMenu,
    required this.onStatus,
    required this.onViewApplicants,
  });

  final VoidCallback onPostJob;
  final ValueChanged<HomeJob> onMenu;
  final ValueChanged<HomeJob> onStatus;
  final ValueChanged<HomeJob> onViewApplicants;

  @override
  State<HomeJobList> createState() => _HomeJobListState();
}

class _HomeJobListState extends State<HomeJobList> {
  final TextEditingController _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    _search.addListener(_handleSearchChanged);
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _handleSearchChanged() =>
      context.read<EmployerHomeStore>().setQuery(_search.text);

  Future<void> _pickSort(EmployerHomeStore store) async {
    final options = store.json?.sortOptions ?? const <HomeChoice>[];
    final value = await HomeRadioSheet.show(
      context,
      title: 'Sort by',
      options: options,
      selected: store.sort,
      confirmLabel: 'Apply',
    );
    if (value != null) store.setSort(value);
  }

  Future<void> _pickStatus(EmployerHomeStore store) async {
    final options = store.json?.statusOptions ?? const <HomeChoice>[];
    final value = await HomeRadioSheet.show(
      context,
      title: 'Status',
      options: options,
      selected: store.status.apiValue,
      confirmLabel: 'Apply',
    );
    if (value != null) {
      await store.setStatusFilter(HomeJobStatus.fromApi(value));
    }
  }

  String _sortLabel(EmployerHomeStore store) {
    final options = store.json?.sortOptions ?? const <HomeChoice>[];
    return options
        .firstWhere(
          (o) => o.value == store.sort,
          orElse: () => const HomeChoice(value: '', label: _kSortDefaultLabel),
        )
        .label;
  }

  /// The store went back to its defaults (a new visit): empty the field.
  void _syncSearchField(EmployerHomeStore store) {
    if (store.query.isNotEmpty || _search.text.isEmpty) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _search.clear();
    });
  }

  /// The slivers under the filters: skeleton, empty state, or the post
  /// button with the job cards (built lazily, only the ones on screen).
  Widget _content(EmployerHomeStore store) {
    if (store.isLoading) {
      return const SliverToBoxAdapter(child: HomeCardsSkeleton());
    }
    final jobs = store.visibleJobs;
    final isPlainEmpty =
        jobs.isEmpty &&
        store.query.trim().isEmpty &&
        store.status == HomeJobStatus.opened;
    if (isPlainEmpty) {
      return SliverToBoxAdapter(
        child: HomeEmptyView(
          title: 'No job posts yet',
          message: 'Post your first job to start receiving applications from experienced professionals.',
          onPostJob: widget.onPostJob,
        ),
      );
    }
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(bottom: _kCardGap),
            child: AccentButton(
              key: TourKeys.postJob,
              label: 'Post a job',
              leadingIcon: AppIcons.add,
              onPressed: widget.onPostJob,
            ),
          ),
        ),
        if (jobs.isEmpty)
          const SliverToBoxAdapter(
            child: HomeEmptyView(
              title: 'No job posts found',
              message: 'Try a different search or status.',
            ),
          )
        else
          SliverList.builder(
            itemCount: jobs.length,
            itemBuilder: (_, i) => Padding(
              key: ValueKey(jobs[i].id),
              padding: const EdgeInsets.only(bottom: _kCardGap),
              child: HomeJobCard(
                job: jobs[i],
                onMenu: () => widget.onMenu(jobs[i]),
                onStatus: () => widget.onStatus(jobs[i]),
                onViewApplicants: () => widget.onViewApplicants(jobs[i]),
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<EmployerHomeStore>();
    _syncSearchField(store);
    final dashboard = store.dashboard;
    const sidePadding = EdgeInsets.symmetric(horizontal: AppSpacing.gutter);
    return AppRefresh(
      onRefresh: store.refresh,
      failure: () => store.error ?? (store.isOffline ? kOfflineMessage : null),
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.only(top: AppSpacing.xxs),
            sliver: SliverToBoxAdapter(
              child: Padding(
                padding: sidePadding,
                child: store.isLoading || dashboard == null
                    ? const HomeSummarySkeleton()
                    : Row(
                        children: [
                          Expanded(
                            child: HomeAllowanceCard(
                              icon: AppIcons.manageSearch,
                              label: 'Assisted search',
                              value: dashboard.assistedSearchLabel,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: HomeAllowanceCard(
                              icon: AppIcons.allInclusive,
                              label: 'Remaining posts',
                              value: dashboard.remainingPostsLabel,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: JobSearchBar(
              controller: _search,
              hint: 'Search by job role',
              onSubmitted: store.setQuery,
              onClear: _search.clear,
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: sidePadding.copyWith(top: _kCardGap),
              child: Row(
                children: [
                  Expanded(
                    child: HomeFilterChip(
                      label: 'Sort',
                      semanticsLabel: 'Sort by',
                      value: _sortLabel(store),
                      onTap: () => _pickSort(store),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: HomeFilterChip(
                      label: 'Status',
                      semanticsLabel: 'Status filter',
                      value: store.status.label,
                      onTap: () => _pickStatus(store),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: sidePadding.copyWith(
              top: _kCardGap,
              bottom: _kListBottomPadding,
            ),
            sliver: _content(store),
          ),
        ],
      ),
    );
  }
}
