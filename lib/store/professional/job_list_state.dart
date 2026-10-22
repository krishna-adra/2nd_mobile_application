import '../../models/professional/job.dart';

/// Jobs per page the backend returns.
const int kJobsPageSize = 10;

/// One tab's list: its jobs, paging position, search text and sort.
class JobListState {
  const JobListState({
    this.jobs = const [],
    this.totalCount = 0,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.hasLoaded = false,
    this.error,
    this.searchText = '',
    this.sort = '',
  });

  final List<Job> jobs;
  final int totalCount;
  final bool isLoading;
  final bool isLoadingMore;
  final bool hasLoaded;
  final String? error;
  final String searchText;
  final String sort;

  bool get isSearching => searchText.isNotEmpty;
  bool get hasMore => jobs.length < totalCount;

  /// Next 1-based page to request.
  int get nextPage => (jobs.length ~/ kJobsPageSize) + 1;

  JobListState copyWith({
    List<Job>? jobs,
    int? totalCount,
    bool? isLoading,
    bool? isLoadingMore,
    bool? hasLoaded,
    String? error,
    bool clearError = false,
    String? searchText,
    String? sort,
  }) {
    return JobListState(
      jobs: jobs ?? this.jobs,
      totalCount: totalCount ?? this.totalCount,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasLoaded: hasLoaded ?? this.hasLoaded,
      error: clearError ? null : (error ?? this.error),
      searchText: searchText ?? this.searchText,
      sort: sort ?? this.sort,
    );
  }
}
