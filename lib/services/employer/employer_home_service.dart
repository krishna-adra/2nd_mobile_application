import '../../models/common/json_read.dart';
import '../../models/employer/home_close_candidate.dart';
import '../../models/employer/home_dashboard.dart';
import '../../models/employer/home_job_detail.dart';
import '../../models/employer/home_job_status.dart';
import '../../validate/common/validators.dart';
import '../../validate/employer/home_validators.dart';
import '../api/api_client.dart';
import '../api/api_exception.dart';
import '../api/employer_endpoints.dart';
import '../professional/ensure_success.dart';
import 'applicants_service.dart' show idValue;

const String _kFallbackError = 'Something went wrong. Please try again.';
const String _kRoleFilled = 'Y';
const String _kRoleNotFilled = 'N';
const int _kNoResultsCode = 404;

/// The web sends `job_status: ""` when it opens a post to view or edit it.
const String _kAnyJobStatus = '';

/// Home-tab endpoints (web: `handle_get_home_page_data`,
/// `handle_employer_pause_job`, `handle_get_close_job_candidate_list`,
/// `handle_employer_close_job`, `handle_employer_delete_job`,
/// `handle_employer_assign_job` and `handle_get_job_post` in
/// `services/employer/index.js`).
class EmployerHomeService {
  EmployerHomeService(this._api);

  final ApiClient _api;

  /// Stops a call that the web's validator would stop, with its message.
  void _check(FormErrors errors) {
    if (errors.isNotEmpty) throw ApiException(errors.values.first);
  }

  /// The job posts under one status, plus the plan allowances.
  Future<HomeDashboard> fetchDashboard(HomeJobStatus status) async {
    _check(validateHomeData(jobStatus: status.apiValue));
    final raw = await _api.post(
      EmployerEndpoints.homeDashboard,
      body: {'job_status': status.apiValue},
    );
    // 404 "No ... found" is the backend's empty list: the web only logs it and
    // shows its "no data" card.
    if (raw.errorCode == _kNoResultsCode) {
      return HomeDashboard.fromJson(null, status: status);
    }
    final res = ensureSuccess(
      raw,
      'Could not load your job posts',
      allowFirstVisit: true,
    );
    return HomeDashboard.fromJson(
      res.data,
      status: status,
      isFirstVisit: res.errorCode == kHomeFirstVisitCode,
    );
  }

  /// Opens or pauses a job post ([status] is `opened` or `paused`).
  Future<void> setStatus({
    required String jobId,
    required HomeJobStatus status,
  }) async {
    _check(validateJobStatusChange(jobId: jobId, jobStatus: status.apiValue));
    final res = await _api.post(
      EmployerEndpoints.updateJobStatus,
      body: {'job_id': idValue(jobId), 'job_status': status.apiValue},
    );
    ensureSuccess(res, _kFallbackError);
  }

  /// Applicants who can be named as the hire when closing [jobId].
  Future<List<HomeCloseCandidate>> fetchCloseCandidates(String jobId) async {
    _check(validateJobId(jobId));
    final res = ensureSuccess(
      await _api.post(
        EmployerEndpoints.appliedClosedJobCandidates,
        body: {'job_id': idValue(jobId)},
      ),
      _kFallbackError,
    );
    return readList(res.data).map(HomeCloseCandidate.fromJson).toList();
  }

  /// Closes a job post with the employer's feedback.
  Future<void> closeJob({
    required String jobId,
    required bool isRoleFilled,
    required List<String> candidateIds,
    required String feedback,
  }) async {
    final flag = isRoleFilled ? _kRoleFilled : _kRoleNotFilled;
    _check(
      validateCloseJob(
        jobId: jobId,
        isRoleFilled: flag,
        candidateIds: candidateIds,
        feedback: feedback,
      ),
    );
    final res = await _api.post(
      EmployerEndpoints.closeJob,
      body: {
        'job_id': idValue(jobId),
        'is_role_filled': flag,
        'candidate_id': [for (final id in candidateIds) idValue(id)],
        'feedback': feedback,
      },
    );
    ensureSuccess(res, _kFallbackError);
  }

  /// Deletes a closed job post.
  Future<void> deleteJob(String jobId) async {
    _check(validateJobId(jobId));
    ensureSuccess(
      await _api.post(EmployerEndpoints.deleteJobPost, body: {'job_id': idValue(jobId)}),
      _kFallbackError,
    );
  }

  /// Hands an open job to another user of the organisation.
  Future<void> assignJob({
    required String jobId,
    required String managerId,
    required HomeJobStatus status,
    required String assigneeId,
    required String assigneeName,
    required bool isConfirmed,
  }) async {
    _check(
      validateAssignJob(
        jobId: jobId,
        employerId: managerId,
        jobStatus: status.apiValue,
        userId: assigneeId,
        isConfirmed: isConfirmed,
      ),
    );
    final res = await _api.post(
      EmployerEndpoints.assignJob,
      body: {
        'job_id': idValue(jobId),
        'employer_id': managerId,
        'job_status': status.apiValue,
        'user_id': assigneeId,
        'assigning_confirmation': isConfirmed,
        'assignee_name': assigneeName,
      },
    );
    ensureSuccess(res, _kFallbackError, allowFirstVisit: true);
  }

  /// One job post in full; null when the backend has no such post.
  Future<HomeJobDetail?> fetchJob({required String jobId}) async {
    final raw = await _api.post(
      EmployerEndpoints.getJobPost,
      body: {'job_id': idValue(jobId), 'job_status': _kAnyJobStatus},
    );
    if (raw.errorCode == _kNoResultsCode) return null;
    final res = ensureSuccess(raw, 'Could not load the job post');
    final jobs = readList(res.data);
    for (final job in jobs) {
      if (readString(job, 'id') == jobId) return HomeJobDetail.fromJson(job);
    }
    return null;
  }
}
