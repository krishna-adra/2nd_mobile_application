import 'job.dart';

List<String> _strings(Map<String, dynamic> data, String key) =>
    (data[key] as List? ?? const [])
        .map((e) => e.toString())
        .where((e) => e.isNotEmpty)
        .toList();

/// Values the filter sheet can offer, taken from the all-jobs response.
class JobFilterOptions {
  const JobFilterOptions({
    this.sectors = const [],
    this.specialisations = const [],
    this.jobTypes = const [],
    this.locations = const [],
  });

  factory JobFilterOptions.fromJson(Map<String, dynamic> data) =>
      JobFilterOptions(
        sectors: _strings(data, 'sector'),
        specialisations: _strings(data, 'specialisation'),
        jobTypes: _strings(data, 'job_type'),
        locations: _strings(data, 'location'),
      );

  final List<String> sectors;
  final List<String> specialisations;
  final List<String> jobTypes;
  final List<String> locations;

  bool get isEmpty =>
      sectors.isEmpty &&
      specialisations.isEmpty &&
      jobTypes.isEmpty &&
      locations.isEmpty;
}

/// One page of jobs plus the overall count the backend reports.
class JobPage {
  const JobPage({
    required this.jobs,
    required this.totalCount,
    this.options,
    this.searchId = '',
  });

  /// Reads `{ job_details: [...], total_count }`, or a bare list of jobs (the
  /// web's saved list: `data` is the array). Applied and saved lists carry
  /// `total_count` on the first job instead of the envelope.
  factory JobPage.fromJson(Object? data) {
    final map = data is Map<String, dynamic> ? data : const <String, dynamic>{};
    final rawJobs = data is List
        ? data
        : (map['job_details'] as List? ?? const []);
    final jobs = [
      for (final j in rawJobs.whereType<Map<String, dynamic>>())
        Job.fromJson(j),
    ];
    final firstCount = rawJobs.isNotEmpty && rawJobs.first is Map
        ? (rawJobs.first as Map)['total_count']
        : null;
    final total =
        (map['total_count'] as num?)?.toInt() ??
        (firstCount as num?)?.toInt() ??
        jobs.length;
    final options = JobFilterOptions.fromJson(map);
    return JobPage(
      jobs: jobs,
      totalCount: total,
      options: options.isEmpty ? null : options,
      searchId: (map['search_id'] ?? '').toString(),
    );
  }

  final List<Job> jobs;
  final int totalCount;
  final JobFilterOptions? options;

  /// Id of the search behind the list (SIL tracking); empty when none.
  final String searchId;
}
