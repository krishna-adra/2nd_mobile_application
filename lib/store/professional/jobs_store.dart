import 'package:flutter/foundation.dart';

import '../../json/professional/jobs_json.dart';
import '../../models/professional/job.dart';
import '../../models/professional/job_filters.dart';
import '../../models/professional/job_page.dart';
import '../../services/api/api_exception.dart';
import '../../services/professional/jobs_service.dart';
import 'job_list_state.dart';

const String _savedStatus = 'saved';
const String _appliedStatus = 'applied';

/// The four lists on the Jobs tab, in sub-tab order (see `NavStore.jobsSubTab`).
enum JobsTab { all, recommended, applied, saved }

/// Lists, search, sort and filters for the Jobs tab. Detail loading and the
/// save/apply actions live in `JobDetailStore`, which reports changes back
/// through [replaceJob] and [removeRecommended].
class JobsStore extends ChangeNotifier {
  JobsStore(this._service) {
    _loadStatics();
  }

  final JobsService _service;
  final Map<JobsTab, JobListState> _lists = {
    for (final t in JobsTab.values) t: const JobListState(),
  };
  final Map<JobsTab, int> _requestIds = {for (final t in JobsTab.values) t: 0};

  /// Tabs whose list changed elsewhere (a job saved or applied for): they
  /// reload silently, keeping the current cards on screen, on their next visit.
  final Set<JobsTab> _stale = {};

  /// Jobs applied for in this session. A list or detail fetched before the
  /// backend catches up must not show them as open again.
  final Set<int> _appliedIds = {};

  JobFilters _filters = const JobFilters();
  JobFilterOptions _options = const JobFilterOptions();
  JobsJson? _statics;
  List<Job> _recommended = const [];
  String _allSearchId = '';

  /// Id of the All Jobs search behind the list, kept across its pages (SIL
  /// tracking); empty until the backend sends one.
  String get allSearchId => _allSearchId;

  /// The user's own country: the web sends it as `country` unless a country
  /// was picked in the filters.
  String defaultCountry = '';

  /// True once the user removed the country filter on purpose.
  bool _countryCleared = false;

  String? _refreshError;

  /// Why the last [refresh] failed, or null; the old list stays on screen.
  String? get refreshError => _refreshError;

  /// The filters on screen: like the web, the user's own country starts
  /// selected until the user removes it.
  JobFilters get filters => _filters.country.isEmpty && !_countryCleared
      ? _filters.copyWith(country: defaultCountry)
      : _filters;

  /// Changes whenever [filters] would show something different, so a screen
  /// can follow the filters without rebuilding on every other list change.
  Object get filtersKey => (_filters, _countryCleared, defaultCountry);

  JobFilterOptions get options => _options;

  /// Static option lists; null for the instant before the asset is read.
  JobsJson? get statics => _statics;

  JobListState listOf(JobsTab tab) => _lists[tab]!;

  /// True when this session applied for [jobId] successfully.
  bool hasApplied(int jobId) => _appliedIds.contains(jobId);

  Future<void> _loadStatics() async {
    _statics = await JobsJson.load();
    notifyListeners();
  }

  void _set(JobsTab tab, JobListState state) {
    _lists[tab] = state;
    notifyListeners();
  }

  /// A fresh visit to the Jobs tab: filters, search, sort and the loaded
  /// lists of every sub-tab go back to the defaults, so All jobs (and any
  /// other sub-tab, when opened) loads again with the skeleton. Replies of
  /// requests started before are ignored.
  void resetAll() {
    _filters = const JobFilters();
    _recommended = const [];
    _refreshError = null;
    _stale.clear();
    for (final tab in JobsTab.values) {
      _requestIds[tab] = _requestIds[tab]! + 1;
      _lists[tab] = const JobListState();
    }
    notifyListeners();
  }

  /// Loads [tab] the first time it is shown, or again when [force] is set.
  Future<void> load(
    JobsTab tab, {
    bool force = false,
    int profilePercentage = 0,
  }) async {
    final current = listOf(tab);
    if (current.isLoading) return;
    if (current.hasLoaded && !force) {
      if (_stale.remove(tab)) await _silentReload(tab);
      return;
    }
    _stale.remove(tab);
    if (tab == JobsTab.recommended &&
        profilePercentage <= kRecommendationsMinProfilePercent) {
      _recommended = const [];
      _set(
        tab,
        current.copyWith(
          jobs: const [],
          totalCount: 0,
          hasLoaded: true,
          clearError: true,
        ),
      );
      return;
    }
    await _fetchFirstPage(tab);
  }

  /// Pull-to-refresh: re-calls the tab's endpoint for page 1, keeping the
  /// search, sort and filters. A list with cards stays on screen (no skeleton)
  /// and keeps them if the call fails ([refreshError] says why); an empty or
  /// failed list reloads like a first visit.
  Future<void> refresh(JobsTab tab, {int profilePercentage = 0}) async {
    _refreshError = null;
    final current = listOf(tab);
    if (current.isLoading) return;
    if (current.jobs.isEmpty) {
      return load(tab, force: true, profilePercentage: profilePercentage);
    }
    final requestId = _requestIds[tab]! + 1;
    _requestIds[tab] = requestId;
    _stale.remove(tab);
    try {
      final page = await _fetch(tab, 1);
      if (requestId == _requestIds[tab]) _accept(tab, page, append: false);
    } on ApiException catch (e) {
      _refreshError = e.message;
    }
  }

  /// Re-reads page 1 without clearing the list or showing a skeleton.
  Future<void> _silentReload(JobsTab tab) async {
    final requestId = _requestIds[tab]! + 1;
    _requestIds[tab] = requestId;
    try {
      final page = await _fetch(tab, 1);
      if (requestId == _requestIds[tab]) _accept(tab, page, append: false);
    } on ApiException {
      _stale.add(tab);
    }
  }

  Future<void> _fetchFirstPage(JobsTab tab) async {
    final requestId = _requestIds[tab]! + 1;
    _requestIds[tab] = requestId;
    if (tab == JobsTab.all) _allSearchId = '';
    _set(
      tab,
      listOf(tab).copyWith(
        jobs: const [],
        totalCount: 0,
        isLoading: true,
        clearError: true,
      ),
    );
    try {
      final page = await _fetch(tab, 1);
      if (requestId != _requestIds[tab]) return;
      _accept(tab, page, append: false);
    } on ApiException catch (e) {
      if (requestId == _requestIds[tab]) {
        _set(
          tab,
          listOf(tab)
              .copyWith(isLoading: false, hasLoaded: true, error: e.message),
        );
      }
    }
  }

  /// Loads the next page when the list is scrolled near its end.
  Future<void> loadMore(JobsTab tab) async {
    final current = listOf(tab);
    if (current.isLoading ||
        current.isLoadingMore ||
        !current.hasMore ||
        tab == JobsTab.recommended) {
      return;
    }
    final requestId = _requestIds[tab];
    _set(tab, current.copyWith(isLoadingMore: true));
    try {
      final page = await _fetch(tab, current.nextPage);
      if (requestId == _requestIds[tab]) _accept(tab, page, append: true);
    } on ApiException catch (e) {
      if (requestId == _requestIds[tab]) {
        _set(tab, listOf(tab).copyWith(isLoadingMore: false, error: e.message));
      }
    }
  }

  void _accept(JobsTab tab, JobPage page, {required bool append}) {
    final state = listOf(tab);
    var jobs = append ? [...state.jobs, ...page.jobs] : page.jobs;
    var total = page.totalCount;
    jobs = [
      for (final j in jobs)
        j.isApplied || !(tab == JobsTab.applied || hasApplied(j.id))
            ? j
            : j.copyWith(appliedStatus: _appliedStatus),
    ];
    if (tab == JobsTab.recommended) {
      _recommended = page.jobs.where((j) => !hasApplied(j.id)).toList();
      jobs = _recommendedMatching(state.searchText);
      total = jobs.length;
    }
    if (tab == JobsTab.saved) {
      jobs = [
        for (final j in jobs)
          j.isSaved ? j : j.copyWith(savedStatus: _savedStatus),
      ];
    }
    if (page.options != null) _options = page.options!;
    if (tab == JobsTab.all && page.searchId.isNotEmpty) {
      _allSearchId = page.searchId;
    }
    _set(
      tab,
      state.copyWith(
        jobs: jobs,
        totalCount: total,
        isLoading: false,
        isLoadingMore: false,
        hasLoaded: true,
        clearError: true,
      ),
    );
  }

  Future<JobPage> _fetch(JobsTab tab, int page) {
    final state = listOf(tab);
    final text = state.searchText;
    return switch (tab) {
      JobsTab.all =>
        _filters.copyWith(country: '').isEmpty && text.isEmpty
            ? _service.fetchAll(
                page: page,
                sort: state.sort,
                country: _countryParam,
              )
            : _service.search(
                filters: _filters.copyWith(country: _countryParam),
                text: text,
                page: page,
              ),
      JobsTab.recommended => _service.fetchRecommended(),
      JobsTab.applied =>
        text.isEmpty
            ? _service.fetchApplied(page: page, sort: state.sort)
            : _service.searchApplied(text: text, page: page),
      JobsTab.saved =>
        text.isEmpty
            ? _service.fetchSaved(page: page, sort: state.sort)
            : _service.searchSaved(text: text, page: page),
    };
  }

  String get _countryParam => filters.country;

  List<Job> _recommendedMatching(String text) {
    final query = text.toLowerCase();
    return query.isEmpty
        ? _recommended
        : _recommended
              .where((j) => j.title.toLowerCase().contains(query))
              .toList();
  }

  /// Search text; an empty string clears the search. Searching resets the sort,
  /// as the web does.
  Future<void> search(JobsTab tab, String text) async {
    final trimmed = text.trim();
    if (tab == JobsTab.recommended) {
      _set(
        tab,
        listOf(tab).copyWith(
          searchText: trimmed,
          jobs: _recommendedMatching(trimmed),
          totalCount: _recommendedMatching(trimmed).length,
        ),
      );
      return;
    }
    _lists[tab] = listOf(tab).copyWith(searchText: trimmed, sort: '');
    await _fetchFirstPage(tab);
  }

  /// Sorting clears the search (and, on All jobs, the filters), as the web does.
  Future<void> sort(JobsTab tab, String value) async {
    _lists[tab] = listOf(tab).copyWith(sort: value, searchText: '');
    if (tab == JobsTab.all) {
      _filters = const JobFilters();
      _countryCleared = false;
    }
    await _fetchFirstPage(tab);
  }

  Future<void> applyFilters(JobFilters filters) async {
    _filters = filters;
    _countryCleared = filters.country.isEmpty;
    _lists[JobsTab.all] = listOf(JobsTab.all).copyWith(sort: '');
    await _fetchFirstPage(JobsTab.all);
  }

  Future<void> clearAllFilters() async {
    _filters = const JobFilters();
    _countryCleared = true;
    _lists[JobsTab.all] = listOf(JobsTab.all)
        .copyWith(searchText: '', sort: '');
    await _fetchFirstPage(JobsTab.all);
  }

  /// Keeps every list in step after a save, apply or feedback on [job].
  void replaceJob(Job job) {
    for (final tab in JobsTab.values) {
      final state = listOf(tab);
      if (state.jobs.any((j) => j.id == job.id)) {
        _lists[tab] = state.copyWith(
          jobs: [for (final j in state.jobs) j.id == job.id ? job : j],
        );
      }
    }
    _recommended = [for (final j in _recommended) j.id == job.id ? job : j];
    if (job.isSaved) {
      _insertSaved(job);
    } else {
      _removeFromSaved(job.id);
    }
    _markStale(JobsTab.saved);
    if (job.isApplied) {
      _appliedIds.add(job.id);
      _markStale(JobsTab.applied);
    }
    notifyListeners();
  }

  /// Optimistic: the saved job shows on the Saved tab at once; the silent
  /// reload on the next visit confirms it.
  void _insertSaved(Job job) {
    final state = listOf(JobsTab.saved);
    if (!state.hasLoaded || state.jobs.any((j) => j.id == job.id)) return;
    _lists[JobsTab.saved] = state.copyWith(
      jobs: [job, ...state.jobs],
      totalCount: state.totalCount + 1,
    );
  }

  void _removeFromSaved(int jobId) {
    final state = listOf(JobsTab.saved);
    if (!state.jobs.any((j) => j.id == jobId)) return;
    _lists[JobsTab.saved] = state.copyWith(
      jobs: state.jobs.where((j) => j.id != jobId).toList(),
      totalCount: state.totalCount > 0 ? state.totalCount - 1 : 0,
    );
  }

  /// Drops a job from Recommended once it is applied for or dismissed.
  void removeRecommended(int jobId) {
    _recommended = _recommended.where((j) => j.id != jobId).toList();
    final state = listOf(JobsTab.recommended);
    final jobs = state.jobs.where((j) => j.id != jobId).toList();
    _set(
      JobsTab.recommended,
      state.copyWith(jobs: jobs, totalCount: jobs.length),
    );
  }

  void _markStale(JobsTab tab) {
    if (listOf(tab).hasLoaded) _stale.add(tab);
  }
}
