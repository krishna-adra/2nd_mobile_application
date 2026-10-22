import '../common/json_read.dart';
import 'applicant.dart';
import 'applicant_job.dart';
import 'best_fit_candidate.dart';

/// Everything one call of `/candidates_dashboard_view` (or a filter call)
/// returns: the employer's jobs, the job being shown, its applicants and the
/// best-fit candidates the backend prefetched.
class ApplicantsPage {
  const ApplicantsPage({
    required this.jobs,
    required this.job,
    required this.applicants,
    this.bestFit = const [],
  });

  const ApplicantsPage.empty()
    : this(jobs: const [], job: null, applicants: const []);

  /// [requestedJobId] is the job asked for; without it the first job wins, as on the web.
  factory ApplicantsPage.fromJson(
    Map<String, dynamic> data, {
    String requestedJobId = '',
  }) {
    final jobs = readList(data['job_list']).map(ApplicantJob.fromJson).toList();
    final wanted = requestedJobId.isNotEmpty
        ? requestedJobId
        : readString(data, 'job_id');
    final job =
        jobs.where((j) => j.id == wanted).firstOrNull ?? jobs.firstOrNull;
    final bestFit = readList(
      data['best_fit_applicants_details'] ?? data['best_fit_applicants'],
    );
    return ApplicantsPage(
      jobs: jobs,
      job: job,
      applicants: readList(data['candidates_short_desc'])
          .map(Applicant.fromJson)
          .where((a) => a.professionalId.isNotEmpty)
          .toList(),
      bestFit: bestFit.map(BestFitCandidate.fromJson).toList(),
    );
  }

  final List<ApplicantJob> jobs;
  final ApplicantJob? job;
  final List<Applicant> applicants;
  final List<BestFitCandidate> bestFit;
}
