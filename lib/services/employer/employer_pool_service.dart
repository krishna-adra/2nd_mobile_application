import '../../models/employer/pool_invite_job.dart';
import '../../models/employer/pool_page.dart';
import '../../models/employer/pool_professional.dart';
import '../api/api_client.dart';
import '../api/employer_endpoints.dart';
import '../professional/ensure_success.dart';
import 'pool_mock_filter.dart';

const int _kNoResultsCode = 404;
const String _kLoadFailed = 'Could not load the talent pool';
const String _kProfileFailed = 'Could not load this profile';
const String _kJobsFailed = 'Could not load your job posts';
const String _kInviteFailed = 'Could not send the invite. Please try again.';
const String _kLinkFailed = 'Could not create the share link';

Map<String, dynamic> _asMap(Object? data) =>
    data is Map<String, dynamic> ? data : const {};

/// Talent pool calls (web: `handle_get_pool_data`, `handle_get_pool_filter_Search`,
/// `handle_get_pool_candidate_full_data`, the invite and share handlers).
class EmployerPoolService {
  EmployerPoolService(this._api);

  final ApiClient _api;

  /// Unfiltered list; [page] starts at 1.
  Future<PoolPage> fetchPage(int page) async {
    final res = ensureSuccess(
      await _api.post(
        EmployerEndpoints.poolDashboard,
        body: {'page_number': page},
      ),
      _kLoadFailed,
    );
    return PoolPage.fromJson(_asMap(res.data));
  }

  /// Search and filter; [body] comes from `PoolFilters.toRequest`. The web
  /// accepts error code 200 here as well as 0.
  Future<PoolPage> search(Map<String, dynamic> body) async {
    final raw = await _api.post(EmployerEndpoints.poolSearchFilter, body: body);
    // 404 "No professionals found!" is the backend's empty result: the web
    // only logs it and shows an empty list, so it is not an error here.
    if (raw.errorCode == _kNoResultsCode) {
      return const PoolPage(professionals: [], total: 0);
    }
    final res = ensureSuccess(raw, _kLoadFailed, allowFirstVisit: true);
    final data = _asMap(res.data);
    return PoolPage.fromJson(_api.isMock ? filterMockPool(data, body) : data);
  }

  /// Full profile of [professionalId] (the display id, `2C-PR-...`).
  Future<PoolProfessional> fetchProfile(String professionalId) async {
    final res = ensureSuccess(
      await _api.post(
        EmployerEndpoints.poolCandidateDetail,
        body: {'professional_id': professionalId},
      ),
      _kProfileFailed,
    );
    return PoolProfessional.fromJson({
      ..._asMap(res.data),
      'professional_id': professionalId,
    });
  }

  Future<List<PoolInviteJob>> fetchInviteJobs(String professionalId) async {
    final res = ensureSuccess(
      await _api.post(
        EmployerEndpoints.employerJobs,
        body: {'professional_id': professionalId},
      ),
      _kJobsFailed,
    );
    final data = res.data;
    return [
      for (final job in data is List ? data : const [])
        if (job is Map<String, dynamic>) PoolInviteJob.fromJson(job),
    ];
  }

  /// Invites a professional to apply; [numericId] is the id without `2C-PR-`.
  Future<void> invite({
    required String numericId,
    required String jobId,
    required String message,
    required String inviteFrom,
  }) async {
    final body = {
      'professional_id': numericId,
      'job_id': int.tryParse(jobId) ?? jobId,
      'employer_feedback': message,
      'invite_from': inviteFrom,
    };
    ensureSuccess(
      await _api.post(EmployerEndpoints.inviteToApply, body: body),
      _kInviteFailed,
    );
  }

  /// Public profile link to share; [numericId] is the id without `2C-PR-`.
  Future<String> fetchShareLink(String numericId) async {
    final res = ensureSuccess(
      await _api.post(
        EmployerEndpoints.publicProfileLink,
        body: {'professional_id': numericId},
      ),
      _kLinkFailed,
    );
    return (_asMap(res.data)['public_url'] ?? '').toString();
  }
}
