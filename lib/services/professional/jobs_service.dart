import 'dart:convert';

import '../../models/common/picked_document.dart';
import '../../models/professional/job.dart';
import '../../models/professional/job_filters.dart';
import '../../models/professional/job_page.dart';
import '../api/api_client.dart';
import '../api/api_endpoints.dart';
import '../api/api_exception.dart';
import '../api/api_response.dart';
import '../api/multipart_files.dart';
import 'apply_form.dart';
import 'sil_service.dart';

const String _fallbackError = 'Something went wrong. Please try again.';
const String _sortKey = 'sort';
const int _alternateSuccessCode = 200;

/// Error code of "No jobs found": the web shows an empty list, not an error.
const int _notFoundCode = 404;

/// A pre-screening answer sent with an application.
typedef QuestionAnswer = ({String questionId, String answer});

/// Jobs endpoints (web: the job functions in `services/professional/index.js`).
/// Pages are 1-based; the backend returns 10 jobs per page.
class JobsService {
  JobsService(this._api, {SilService? sil})
    : _sil = sil; // ignore: prefer_initializing_formals

  final ApiClient _api;
  final SilService? _sil;

  /// SIL `sil` field for an action on [jobId]: the list it came from and its position.
  Map<String, dynamic> _silContext(int jobId) =>
      _sil?.context(jobId) ?? const {};

  Future<ApiResponse> _post(
    String path,
    Map<String, dynamic> body, {
    bool Function(ApiResponse)? isOk,
  }) async {
    final res = await _api.post(path, body: body);
    if (!(isOk?.call(res) ?? res.isSuccess)) {
      throw ApiException(
        res.message.isEmpty ? _fallbackError : res.message,
        code: res.errorCode,
      );
    }
    return res;
  }

  /// A list call; "no jobs found" (404) is an empty page, as on the web.
  Future<JobPage> _page(String path, Map<String, dynamic> body) async {
    final res = await _api.post(path, body: body);
    return _toPage(res);
  }

  JobPage _toPage(ApiResponse res) {
    if (res.errorCode == _notFoundCode) {
      return const JobPage(jobs: [], totalCount: 0);
    }
    if (!res.isSuccess) {
      throw ApiException(
        res.message.isEmpty ? _fallbackError : res.message,
        code: res.errorCode,
      );
    }
    return JobPage.fromJson(res.data);
  }

  Map<String, dynamic> _listBody(int page, String sort) => {
    'page_number': page,
    'professional_id': 0,
    'key': sort.isEmpty ? '' : _sortKey,
    'param': sort,
  };

  Map<String, dynamic> _searchBody(String text, int page) => {
    'page_number': page,
    'search_text': text,
  };

  /// All jobs, no filter or search (web: `handle_get_all_jobs`).
  Future<JobPage> fetchAll({
    required int page,
    String sort = '',
    String country = '',
  }) => _page(ApiEndpoints.professionalDashboard, {
    ..._listBody(page, sort),
    'country': country,
    'job_id': '',
  });

  /// All jobs matching search text and filters (web: `handle_get_mellie_search_jobs`).
  Future<JobPage> search({
    required JobFilters filters,
    required String text,
    required int page,
  }) => _page(
    ApiEndpoints.jobsSearch,
    filters.toPayload(searchText: text, page: page),
  );

  Future<JobPage> fetchRecommended() async =>
      _toPage(await _api.get(ApiEndpoints.professionalRecommended));

  Future<JobPage> fetchApplied({required int page, String sort = ''}) =>
      _page(ApiEndpoints.professionalAppliedJobs, _listBody(page, sort));

  Future<JobPage> searchApplied({required String text, required int page}) =>
      _page(ApiEndpoints.searchResultApplied, _searchBody(text, page));

  Future<JobPage> fetchSaved({required int page, String sort = ''}) =>
      _page(ApiEndpoints.professionalSavedJobs, _listBody(page, sort));

  Future<JobPage> searchSaved({required String text, required int page}) =>
      _page(ApiEndpoints.searchResultSaved, _searchBody(text, page));

  /// One job with every detail field (web: `handle_get_individual_job`).
  Future<Job> fetchDetail(int jobId) async {
    final click = _sil?.takeClick(jobId);
    final res = await _post(ApiEndpoints.selectedJobDetails, {
      'job_id': '$jobId',
      'sil': ?click,
    });
    final data = res.data;
    final first = data is List && data.isNotEmpty ? data.first : data;
    if (first is! Map<String, dynamic>) {
      throw const ApiException('No Data Available');
    }
    return Job.fromJson(first);
  }

  /// Saves a job and returns the backend's message (empty when it sends none).
  Future<String> save(int jobId) async {
    final res = await _post(ApiEndpoints.professionalJobSave, {
      'job_id': jobId,
      if (_sil != null) 'sil': _silContext(jobId),
    });
    return res.message;
  }

  Future<void> unsave(int jobId) => _post(ApiEndpoints.unsaveJob, {
    'job_id': jobId,
    if (_sil != null) 'sil': _silContext(jobId),
  });

  /// Applies with multipart form data like the web and returns the backend's
  /// confirmation message. [resumeFile] replaces the saved resume [resumeName].
  Future<String> apply({
    required int jobId,
    List<QuestionAnswer> answers = const [],
    String resumeName = '',
    bool requiresResume = false,
    bool requiresCoverLetter = false,
    PickedDocument? resumeFile,
    PickedDocument? coverLetterFile,
    String resumeType = '',
  }) async {
    final fields = applyFormFields(
      jobId: jobId,
      answers: answers,
      requiresResume: requiresResume,
      requiresCoverLetter: requiresCoverLetter,
      resumeName: resumeName,
      resumeFileName: requiresResume ? resumeFile?.name : null,
      hasCoverLetterFile: coverLetterFile != null,
      sil: _sil == null
          ? null
          : jsonEncode({
              ..._silContext(jobId),
              if (resumeType.isNotEmpty) 'resume_type': resumeType,
            }),
    );
    final files = [
      if (requiresCoverLetter && coverLetterFile != null)
        await multipartFromPicked('cover_letter', coverLetterFile),
      if (requiresResume && resumeFile != null)
        await multipartFromPicked('resume', resumeFile),
    ];
    final res = await _api.postForm(
      ApiEndpoints.professionalJobApply,
      fields: fields,
      files: files,
    );
    if (!res.isSuccess) {
      throw ApiException(
        res.message.isEmpty ? _fallbackError : res.message,
        code: res.errorCode,
      );
    }
    return res.message;
  }

  /// Thumbs up (good match) or thumbs down (not interested) with reasons.
  Future<String> sendFeedback({
    required int jobId,
    required bool isThumbUp,
    required String actionType,
    required List<String> options,
    String text = '',
  }) async {
    final res = await _post(ApiEndpoints.recommendationFeedback, {
      'job_id': jobId,
      'thumb_type': isThumbUp ? 'up' : 'down',
      'action_type': actionType,
      'selected_options': options,
      'professional_recommendation_feedback_text': text,
      if (_sil != null) 'sil': _silContext(jobId),
    }, isOk: (r) => r.isSuccess || r.errorCode == _alternateSuccessCode);
    return res.message.isEmpty ? 'Feedback submitted.' : res.message;
  }

  /// Why a job was recommended (AI recommendations only).
  Future<String> fetchHint(int jobId) async {
    final res = await _post(ApiEndpoints.recommendedJobHint, {
      'job_id': '$jobId',
    }, isOk: (r) => r.isSuccess || r.errorCode == _alternateSuccessCode);
    final data = res.data;
    return data is Map ? (data['result'] ?? '').toString() : '';
  }

  /// [jobId] is `job.shareJobId` (the job's reference id when it has one).
  Future<String> fetchShareLink(Object jobId) async {
    final res = await _post(ApiEndpoints.publicJobLink, {'job_id': jobId});
    final data = res.data;
    return data is Map ? (data['public_url'] ?? '').toString() : '';
  }
}
