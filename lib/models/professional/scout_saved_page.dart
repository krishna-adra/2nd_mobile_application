import 'scout_job.dart';

/// One page of `/get_job_scout_saved_jobs`.
class ScoutSavedPage {
  const ScoutSavedPage({required this.jobs, required this.totalPages});

  factory ScoutSavedPage.fromJson(Map<String, dynamic> json) => ScoutSavedPage(
    jobs: ScoutJob.listFrom(json['jobs']),
    totalPages: int.tryParse('${json['total_pages'] ?? ''}') ?? 0,
  );

  final List<ScoutJob> jobs;
  final int totalPages;
}
