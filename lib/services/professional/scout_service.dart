import 'package:flutter/foundation.dart' show visibleForTesting;

import '../../models/professional/scout_job.dart';
import '../../models/professional/scout_past_search.dart';
import '../../models/professional/scout_saved_page.dart';
import '../../models/professional/scout_search.dart';
import '../api/api_client.dart';
import '../api/api_endpoints.dart';
import '../api/api_exception.dart';
import '../api/api_response.dart';

const int _kCodeProcessing = 202;
const int _kCodeRestart = 203;
const String _kGenericError = 'Something went wrong. Please try again.';
const Set<String> _kPendingStatuses = {'processing', 'queued'};

/// Job Scout endpoints (web: `services/professional` job_scout / copilot calls).
class ScoutService {
  ScoutService(this._api);

  final ApiClient _api;

  Map<String, dynamic> _mapOrThrow(ApiResponse res) {
    final data = res.data;
    if (!res.isSuccess || data is! Map<String, dynamic>) {
      throw ApiException(
        res.message.isEmpty ? _kGenericError : res.message,
        code: res.errorCode,
      );
    }
    return data;
  }

  void _ensureSuccess(ApiResponse res) {
    if (!res.isSuccess) {
      throw ApiException(
        res.message.isEmpty ? _kGenericError : res.message,
        code: res.errorCode,
      );
    }
  }

  Future<ScoutUsage> fetchUsage() async => ScoutUsage.fromJson(
    _mapOrThrow(await _api.get(ApiEndpoints.jobRecommendationUsage)),
  );

  /// `flag: init` starts a session; `flag: step` sends the user's [message].
  Future<ScoutChatTurn> chat({
    required String flag,
    String sessionId = '',
    String message = '',
  }) async {
    final body = <String, dynamic>{
      'flag': flag,
      if (flag == 'step') ...{'session_id': sessionId, 'msg': message},
    };
    return ScoutChatTurn.fromJson(
      _mapOrThrow(await _api.post(ApiEndpoints.jobScoutChat, body: body)),
    );
  }

  /// Starts the search for a chat session (web: `get_job_scout_search_id`).
  Future<ScoutSearchStart> startSearch({
    required String sessionId,
    required bool fromProfile,
  }) async {
    final res = await _api.post(
      ApiEndpoints.jobScoutSearch,
      body: {'session_id': sessionId, 'isFromProfile': fromProfile},
    );
    _ensureSuccess(res);
    final data = res.data;
    if (data is List) return ScoutSearchStart(jobs: ScoutJob.listFrom(data));
    final id = data is Map ? (data['search_id'] ?? '').toString() : '';
    return ScoutSearchStart(searchId: id);
  }

  /// One poll of a search. Codes: 203 restart, 202 still working (with the
  /// jobs found so far), 0 done (web: `get_job_scout_search`).
  Future<ScoutPollResult> pollSearch(String searchId) async {
    final res = await _api.get(
      ApiEndpoints.jobScoutSearch,
      query: {'search_id': searchId},
    );
    if (res.errorCode == _kCodeRestart) {
      return const ScoutPollResult(ScoutPollOutcome.restart);
    }
    if (res.errorCode == _kCodeProcessing) return _parseProcessing(res.data);
    _ensureSuccess(res);
    return parseFinishedSearch(res.data, res.message);
  }

  @visibleForTesting
  static ScoutPollResult parseProcessing(Object? data) =>
      _parseProcessing(data);

  static ScoutPollResult _parseProcessing(Object? data) {
    final map = data is Map<String, dynamic> ? data : const <String, dynamic>{};
    final partial = ScoutJob.listFrom(map['jobs']);
    final pending =
        _kPendingStatuses.contains(map['status']) || partial.isNotEmpty;
    return ScoutPollResult(
      pending ? ScoutPollOutcome.pending : ScoutPollOutcome.stopped,
      jobs: partial,
    );
  }

  /// A finished search: a bare list of jobs, or a map with `jobs`, `job_role`,
  /// `filtered_results` / `other_results` and a closing `message`.
  static ScoutPollResult parseFinishedSearch(Object? data, String message) {
    if (data is List) {
      return ScoutPollResult(
        ScoutPollOutcome.finished,
        jobs: ScoutJob.listFrom(data),
        message: message,
      );
    }
    final map = data is Map<String, dynamic> ? data : const <String, dynamic>{};
    final own = (map['message'] ?? '').toString();
    return ScoutPollResult(
      ScoutPollOutcome.finished,
      jobs: ScoutJob.listFrom(map['jobs']),
      filters: ScoutFilterResults.fromJson(map),
      jobRole: (map['job_role'] ?? '').toString(),
      message: own.isNotEmpty ? own : message,
    );
  }

  Future<ScoutPastPage> fetchPastSearches({int page = 1}) async {
    final res = await _api.get(
      ApiEndpoints.jobScoutResults,
      query: {'page_number': page, 'logger': false},
    );
    return ScoutPastPage.fromJson(_mapOrThrow(res));
  }

  Future<ScoutSavedPage> fetchSavedJobs({
    int page = 1,
    String search = '',
  }) async {
    final res = await _api.get(
      ApiEndpoints.jobScoutSavedJobs,
      query: {'page_number': page, 'search_text': search, 'logger': false},
    );
    return ScoutSavedPage.fromJson(_mapOrThrow(res));
  }

  Future<void> setSaved(Object jobId, {required bool save}) async =>
      _ensureSuccess(
        await _api.post(
          ApiEndpoints.jobScoutSaveJob,
          body: {'job_id': jobId, 'save': save},
        ),
      );

  Future<void> sendFeedback(
    Object jobId, {
    required String thumb,
    List<String> reasons = const [],
  }) async {
    final body = {'job_id': jobId, 'reasons': reasons, 'thumb_type': thumb};
    _ensureSuccess(
      await _api.post(ApiEndpoints.jobScoutJobFeedback, body: body),
    );
  }

  Future<void> logDownload({
    required String searchId,
    required String pageFrom,
  }) async => _ensureSuccess(
    await _api.post(
      ApiEndpoints.jobScoutDownloadLogs,
      body: {'search_id': searchId, 'page_from': pageFrom},
    ),
  );

  Future<void> logTabVisit() async =>
      _ensureSuccess(await _api.post(ApiEndpoints.agentsTabLog, body: {}));
}
