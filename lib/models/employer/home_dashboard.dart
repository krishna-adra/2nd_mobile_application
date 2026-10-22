import '../common/json_read.dart';
import 'home_job.dart';
import 'home_job_status.dart';

/// Backend code for "first visit": the employer has posted nothing yet.
const int kHomeFirstVisitCode = 200;

/// The Home tab payload (`/get_new_home_dashboard`): the job list plus the
/// plan's post and assisted-search allowances.
class HomeDashboard {
  const HomeDashboard({
    this.jobs = const [],
    this.jobsLeft = 0,
    this.totalJobs = 0,
    this.assistedJobs = 0,
    this.assistedJobsLeft = 0,
    this.isUnlimitedJobs = false,
    this.isFirstVisit = false,
  });

  factory HomeDashboard.fromJson(
    Object? data, {
    required HomeJobStatus status,
    bool isFirstVisit = false,
  }) {
    final map = data is Map<String, dynamic> ? data : const <String, dynamic>{};
    return HomeDashboard(
      jobs: readList(map['job_list'])
          .map((job) => HomeJob.fromJson(job, status: status))
          .toList(),
      jobsLeft: readInt(map, 'jobs_left'),
      totalJobs: readInt(map, 'total_jobs'),
      assistedJobs: readInt(map, 'assisted_jobs'),
      assistedJobsLeft: readInt(map, 'assisted_jobs_left'),
      isUnlimitedJobs: map['is_unlimited_jobs'] == true,
      isFirstVisit: isFirstVisit,
    );
  }

  final List<HomeJob> jobs;
  final int jobsLeft;
  final int totalJobs;
  final int assistedJobs;
  final int assistedJobsLeft;
  final bool isUnlimitedJobs;
  final bool isFirstVisit;

  /// "1/1" as on the board and the web header.
  String get assistedSearchLabel => '$assistedJobsLeft/$assistedJobs';

  /// "Unlimited", or "left/total" like the web.
  String get remainingPostsLabel =>
      isUnlimitedJobs ? 'Unlimited' : '$jobsLeft/$totalJobs';

  HomeDashboard withJobs(List<HomeJob> next) => HomeDashboard(
    jobs: next,
    jobsLeft: jobsLeft,
    totalJobs: totalJobs,
    assistedJobs: assistedJobs,
    assistedJobsLeft: assistedJobsLeft,
    isUnlimitedJobs: isUnlimitedJobs,
    isFirstVisit: isFirstVisit,
  );
}
