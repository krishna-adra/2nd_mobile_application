import '../../models/employer/post_job_access.dart';
import '../../models/employer/post_job_listing.dart';
import '../api/api_client.dart';
import '../api/api_exception.dart';
import '../api/api_response.dart';
import '../api/employer_endpoints.dart';

const String _fallbackError = 'Something went wrong. Please try again.';

/// What the backend answered when a job was published.
typedef PublishResult = ({String jobId, String shareUrl});

/// Post-a-job endpoints (web: `handle_get_job_post`, `handle_draft_job` and
/// `handle_post_job` in `services/employer/index.js`).
class PostJobService {
  PostJobService(this._api);

  final ApiClient _api;

  ApiResponse _ok(ApiResponse res) {
    if (res.isSuccess) return res;
    throw ApiException(
      res.message.isEmpty ? _fallbackError : res.message,
      code: res.errorCode,
    );
  }

  /// Plan and identity details of the signed-in employer.
  Future<PostJobAccess> fetchAccess() async {
    final res = await _api.get(EmployerEndpoints.userDashboardDetails);
    return PostJobAccess.fromJson(res.isSuccess ? res.data : null);
  }

  /// Unfinished posts, newest first as the backend sends them.
  Future<List<PostJobListing>> fetchDrafts() async {
    final res = await _api.get(EmployerEndpoints.jobPostDraft);
    final data = res.data;
    final jobs = res.isSuccess && data is Map ? data['jobs'] : null;
    if (jobs is! List) return const [];
    return [
      for (final entry in jobs.whereType<Map<String, dynamic>>())
        if (entry['job'] is Map<String, dynamic>)
          PostJobListing.fromJson(
            entry['job'] as Map<String, dynamic>,
            completedStep: '${entry['completed_step'] ?? ''}',
          ),
    ];
  }

  /// Past posts to copy from.
  Future<List<PostJobListing>> fetchTemplates() async {
    final res = await _api.post(
      EmployerEndpoints.getJobPost,
      body: {'job_status': ''},
    );
    final data = res.data;
    if (!res.isSuccess || data is! List) return const [];
    return [
      for (final job in data.whereType<Map<String, dynamic>>())
        PostJobListing.fromJson(job),
    ];
  }

  /// One saved job, to edit it or to resume a draft by id.
  Future<PostJobListing> fetchJob(String id, {bool drafted = false}) async {
    final list = drafted ? await fetchDrafts() : await _fetchPosted(id);
    for (final job in list) {
      if (job.id == id) return job;
    }
    throw const ApiException('This job could not be found.');
  }

  Future<List<PostJobListing>> _fetchPosted(String id) async {
    final res = await _api.post(
      EmployerEndpoints.getJobPost,
      body: {'job_status': '', 'job_id': int.tryParse(id) ?? id},
    );
    final data = _ok(res).data;
    return [
      for (final job
          in (data is List ? data : const []).whereType<Map<String, dynamic>>())
        PostJobListing.fromJson(job),
    ];
  }

  /// Saves one step as a draft; returns the draft's `key_id`.
  Future<String> saveDraft(Map<String, dynamic> body) async {
    final res = _ok(
      await _api.post(EmployerEndpoints.saveJobDraft, body: body),
    );
    final data = res.data;
    return data is Map ? '${data['key_id'] ?? ''}' : '';
  }

  /// Posts the job, or updates it when [isEdit].
  Future<PublishResult> publish(
    Map<String, dynamic> body, {
    required bool isEdit,
  }) async {
    final path = isEdit
        ? EmployerEndpoints.editJobPost
        : EmployerEndpoints.createJobPost;
    final res = _ok(await _api.post(path, body: body));
    final data = res.data is Map ? res.data as Map : const {};
    return (
      jobId: '${data['job_id'] ?? data['key_id'] ?? data['id'] ?? ''}',
      shareUrl: '${data['share_url'] ?? ''}',
    );
  }

  /// Deletes a draft (same endpoint the web uses to delete a job).
  Future<void> deleteDraft(String id) async {
    _ok(
      await _api.post(
        EmployerEndpoints.deleteJobPost,
        body: {'job_id': int.tryParse(id) ?? id},
      ),
    );
  }
}
