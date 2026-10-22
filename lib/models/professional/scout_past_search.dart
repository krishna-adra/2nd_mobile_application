import 'scout_job.dart';

/// One earlier search with its stored results (web: `jb_his`).
class ScoutPastSearch {
  const ScoutPastSearch({
    required this.jobRole,
    required this.location,
    required this.jobType,
    required this.searchId,
    required this.results,
    this.date = '',
  });

  factory ScoutPastSearch.fromJson(Map<String, dynamic> json) =>
      ScoutPastSearch(
        jobRole: (json['job_role'] ?? '').toString(),
        location: (json['location'] ?? '').toString(),
        jobType: (json['job_type'] ?? '').toString(),
        searchId: (json['search_id'] ?? '').toString(),
        results: ScoutJob.listFrom(json['results']),
      );

  final String jobRole;
  final String location;
  final String jobType;
  final String searchId;
  final List<ScoutJob> results;

  /// Day heading this search is listed under; part of the export file name.
  final String date;

  ScoutPastSearch onDate(String value) => ScoutPastSearch(
    jobRole: jobRole,
    location: location,
    jobType: jobType,
    searchId: searchId,
    results: results,
    date: value,
  );

  /// "Role, Location" row title.
  String get title => [jobRole, location].where((e) => e.isNotEmpty).join(', ');
}

/// Searches grouped under one date heading.
class ScoutPastDay {
  const ScoutPastDay({required this.date, required this.searches});

  factory ScoutPastDay.fromJson(Map<String, dynamic> json) {
    final date = (json['date'] ?? '').toString();
    return ScoutPastDay(
      date: date,
      searches: ((json['searches'] as List?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map((e) => ScoutPastSearch.fromJson(e).onDate(date))
          .toList(),
    );
  }

  final String date;
  final List<ScoutPastSearch> searches;
}

/// One page of `/get_job_scout_results`.
class ScoutPastPage {
  const ScoutPastPage({required this.days, required this.totalPages});

  factory ScoutPastPage.fromJson(Map<String, dynamic> json) => ScoutPastPage(
    days: ((json['days'] as List?) ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(ScoutPastDay.fromJson)
        .toList(),
    totalPages: int.tryParse('${json['total_pages'] ?? ''}') ?? 0,
  );

  final List<ScoutPastDay> days;
  final int totalPages;
}
