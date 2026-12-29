import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollCacheExtent;
import 'package:provider/provider.dart';

import '../../../components/common/layout/app_refresh.dart';
import '../../../components/common/layout/refreshable_state.dart';
import '../../../components/common/layout/tab_revisit.dart';
import '../../../components/professional/jobs/applied_job_card.dart';
import '../../../components/professional/jobs/job_card.dart';
import '../../../components/professional/jobs/job_filter_chips_row.dart';
import '../../../components/professional/jobs/job_filter_sheet.dart';
import '../../../components/common/skeleton/card_list_skeleton.dart';
import '../../../components/professional/jobs/job_search_bar.dart';
import '../../../components/professional/jobs/job_sort_sheet.dart';
import '../../../components/professional/jobs/jobs_error_view.dart';
import '../../../components/professional/jobs/jobs_result_bar.dart';
import '../../../components/professional/jobs/recommended_banner.dart';
import '../../../components/professional/jobs/applied_summary_row.dart';
import '../../../json/professional/jobs_json.dart';
import '../../../models/professional/job.dart';
import '../../../services/professional/sil_service.dart';
import '../../../store/professional/job_detail_store.dart';
import '../../../store/professional/job_list_state.dart';
import '../../../store/professional/jobs_store.dart';
import '../../../store/common/nav_store.dart';
import '../../../store/common/user_store.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../../utils/toast.dart';
import 'job_actions.dart';
import 'job_detail_args.dart';
import 'jobs_routes.dart';
import 'jobs_tab_empty.dart';

const double _kLoadMoreDistance = 320;
const double _kListCacheExtent = 600;
const String _emptySearchMessage = 'Please enter a search term.';
const Map<JobsTab, String> _searchHints = {
  JobsTab.all: 'Job title, company or skill',
  JobsTab.recommended: 'Search recommended jobs',
  JobsTab.applied: 'Search applied jobs',
  JobsTab.saved: 'Search saved jobs',
};
const String _applicationStatusShortlisted = 'Shortlisted';
const String _applicationStatusContacted = 'Contacted';

/// One list of the Jobs tab: search (and filters on All jobs), result bar,
/// paged cards, pull-to-refresh and the empty and error states.
class JobsTabView extends StatefulWidget {
  const JobsTabView({super.key, required this.tab});

  final JobsTab tab;

  @override
  State<JobsTabView> createState() => _JobsTabViewState();
}

class _JobsTabViewState extends State<JobsTabView> with TabRevisit {
  final _search = TextEditingController();
  final _scroll = ScrollController();

  /// Built list rows by job: a page arriving or the footer changing rebuilds
  /// only the rows that are new, not every card on screen.
  Expando<Widget> _rows = Expando<Widget>();
  JobsJson? _rowsStatics;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scroll.dispose();
    _search.dispose();
    super.dispose();
  }

  /// Back on the Jobs tab: the search field starts empty again.
  @override
  void onTabRevisit() {
    _search.clear();
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  JobsStore get _store => context.read<JobsStore>();

  int get _profilePercent =>
      context.read<UserStore>().summary?.profilePercentage ?? 0;

  void _onScroll() {
    if (_scroll.hasClients &&
        _scroll.position.extentAfter < _kLoadMoreDistance) {
      _store.loadMore(widget.tab);
    }
  }

  Future<void> _refresh() =>
      _store.load(widget.tab, force: true, profilePercentage: _profilePercent);

  Future<void> _pull() =>
      _store.refresh(widget.tab, profilePercentage: _profilePercent);

  void _submitSearch(String text) {
    if (text.trim().isEmpty) return showToast(context, _emptySearchMessage);
    _store.search(widget.tab, text);
  }

  void _clearSearch() {
    _search.clear();
    _store.search(widget.tab, '');
  }

  Future<void> _openFilters() async {
    final store = _store;
    final statics = store.statics;
    if (statics == null) return;
    final filters = await JobFilterSheet.show(
      context,
      initial: store.filters,
      options: store.options,
      workplaceOptions: statics.workplaceOptions,
      countries: statics.countries,
    );
    if (filters != null) unawaited(store.applyFilters(filters));
  }

  Future<void> _openSort(List<JobSortOption> options, String selected) async {
    final value = await JobSortSheet.show(
      context,
      options: options,
      selected: selected,
    );
    if (value == null) return;
    _search.clear();
    await _store.sort(widget.tab, value);
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  void _clearAll() {
    _search.clear();
    _store.clearAllFilters();
  }

  /// The All and Recommended lists report the tap to SIL before opening the job.
  void _trackClick(Job job) {
    final surface = switch (widget.tab) {
      JobsTab.all => silSurfaceAll,
      JobsTab.recommended => silSurfaceRecommended,
      _ => null,
    };
    if (surface == null) return;
    final index = _store
        .listOf(widget.tab)
        .jobs
        .indexWhere((j) => j.id == job.id);
    final position = SilService.listPosition(index < 0 ? 0 : index);
    final sil = context.read<SilService>();
    sil.recordClick(jobId: job.id, surface: surface, position: position);
    final searchId = widget.tab == JobsTab.all ? _store.allSearchId : '';
    unawaited(
      sil.sendEvent(
        silEventItemClicked,
        job.id,
        properties: {'search_id': searchId.isEmpty ? null : searchId},
        sil: {'surface': surface, 'position': position},
      ),
    );
  }

  void _openJob(Job job) {
    _trackClick(job);
    Navigator.pushNamed(
      context,
      JobsRoutes.detail,
      arguments: JobDetailArgs(id: job.id, source: widget.tab, seed: job),
    );
  }

  Widget _card(Job job, JobsStore store) {
    if (widget.tab == JobsTab.applied) {
      return AppliedJobCard(
        job: job,
        status: store.statics?.applicationStatus(job.applicationStatus),
        onTap: () => _openJob(job),
      );
    }
    if (widget.tab == JobsTab.saved) {
      return Selector<JobDetailStore, bool>(
        selector: (_, details) => details.isSaving(job.id),
        builder: (_, isRemoving, _) => JobCard(
          job: job,
          onTap: () => _openJob(job),
          onRemove: () => JobActions.removeSaved(context, job),
          isRemoving: isRemoving,
        ),
      );
    }
    return JobCard(
      job: job,
      isSaved: job.isSaved,
      onTap: () => _openJob(job),
      onSave: job.isSponsored ? () => JobActions.save(context, job) : null,
    );
  }

  Widget _header(JobListState state, JobsStore store) {
    final statics = store.statics;
    final sortOptions =
        widget.tab == JobsTab.applied || widget.tab == JobsTab.saved
        ? statics?.appliedSortOptions
        : statics?.sortOptions;
    final sortLabel =
        sortOptions
            ?.where((o) => o.value == state.sort)
            .map((o) => o.label)
            .firstOrNull ??
        'Sort';
    final jobs = state.jobs;
    return Column(
      children: [
        if (widget.tab == JobsTab.recommended) const RecommendedBanner(),
        if (widget.tab == JobsTab.applied)
          AppliedSummaryRow(
            applied: state.totalCount,
            shortlisted: jobs
                .where(
                  (j) => j.applicationStatus == _applicationStatusShortlisted,
                )
                .length,
            contacted: jobs
                .where(
                  (j) => j.applicationStatus == _applicationStatusContacted,
                )
                .length,
          ),
        if (widget.tab != JobsTab.recommended && sortOptions != null)
          JobsResultBar(
            count: state.totalCount,
            sortLabel: sortLabel,
            onSort: () => _openSort(sortOptions, state.sort),
          ),
      ],
    );
  }

  Widget _list(JobListState state, JobsStore store) {
    final jobs = state.jobs;
    if (!identical(_rowsStatics, store.statics)) {
      _rowsStatics = store.statics;
      _rows = Expando<Widget>();
    }
    return AppRefresh(
      onRefresh: _pull,
      failure: () => _store.refreshError,
      child: ListView.builder(
        controller: _scroll,
        physics: const AlwaysScrollableScrollPhysics(),
        scrollCacheExtent: const ScrollCacheExtent.pixels(_kListCacheExtent),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.gutter,
          AppSpacing.md,
          AppSpacing.gutter,
          AppSpacing.lg,
        ),
        itemCount: jobs.length + 2,
        itemBuilder: (_, i) {
          if (i == 0) {
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: _header(state, store),
            );
          }
          if (i == jobs.length + 1) {
            return state.isLoadingMore
                ? const Padding(
                    padding: EdgeInsets.all(AppSpacing.md),
                    child: Center(child: CircularProgressIndicator()),
                  )
                : Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xs),
                    child: Center(
                      child: Text(
                        'Showing ${jobs.length} of ${state.totalCount} jobs',
                        style: AppText.bodySmall,
                      ),
                    ),
                  );
          }
          final job = jobs[i - 1];
          return _rows[job] ??= RepaintBoundary(
            child: Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.cardGap),
              child: _card(job, store),
            ),
          );
        },
      ),
    );
  }

  Widget _body(JobListState state, JobsStore store) {
    if (state.isLoading ||
        (!state.hasLoaded && state.jobs.isEmpty && state.error == null)) {
      return const CardListSkeleton(label: 'Loading jobs');
    }
    if (state.error != null && state.jobs.isEmpty) {
      return RefreshableState(
        onRefresh: _pull,
        child: JobsErrorView(message: state.error!, onRetry: _refresh),
      );
    }
    if (state.jobs.isEmpty) {
      return RefreshableState(onRefresh: _pull, child: _empty(store, state));
    }
    return _list(state, store);
  }

  Widget _empty(JobsStore store, JobListState state) {
    final nav = context.read<NavStore>();
    return JobsTabEmpty(
      tab: widget.tab,
      hasQuery:
          state.isSearching ||
          (widget.tab == JobsTab.all && !store.filters.isEmpty),
      needsProfile: _profilePercent <= kRecommendationsMinProfilePercent,
      onClearAll: _clearAll,
      onBrowse: () => nav.select(MainTab.jobs, jobsSubTab: JobsTab.all.index),
      onCompleteProfile: () => nav.select(MainTab.profile),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tab = widget.tab;
    final isAll = tab == JobsTab.all;
    // Only this list's own changes rebuild it, not the other three tabs'.
    final state = context.select<JobsStore, JobListState>((s) => s.listOf(tab));
    context.select<JobsStore, JobsJson?>((s) => s.statics);
    if (isAll) context.select<JobsStore, Object>((s) => s.filtersKey);
    final store = context.read<JobsStore>();
    return Column(
      children: [
        JobSearchBar(
          controller: _search,
          hint: _searchHints[widget.tab]!,
          onSubmitted: _submitSearch,
          onClear: _clearSearch,
          onFilters: isAll ? _openFilters : null,
          activeFilterCount: isAll ? store.filters.activeCount : 0,
        ),
        if (isAll && !store.filters.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xs + 2),
            child: JobFilterChipsRow(
              filters: store.filters,
              onChanged: store.applyFilters,
              onOpenFilters: _openFilters,
            ),
          ),
        Expanded(child: _body(state, store)),
      ],
    );
  }
}
