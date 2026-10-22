import '../../models/common/json_read.dart';
import '../../models/employer/applicant.dart';
import '../../models/employer/applicant_detail.dart';
import '../../models/employer/applicant_filters.dart';
import '../../models/employer/applicants_page.dart';
import '../api/api_client.dart';
import '../api/api_exception.dart';
import '../api/api_response.dart';
import '../api/employer_endpoints.dart';

const String _fallbackError = 'Something went wrong. Please try again.';
const int _kAlternateSuccessCode = 200;
const String _kOpenLabel = 'Open';
const String _kOpenParam = 'Opened';
const int _kNoResultsCode = 404;
const String _kClearNotes = 'clear_notes';
const String _kUpdateNotes = 'update_notes';

/// The id as the web sends it: a number when it is one, else the text.
Object idValue(String id) => int.tryParse(id) ?? id;

/// Applicants tab endpoints (web: the applicants functions in
/// `services/employer/index.js`): the job and applicant lists, filters,
/// profile, notes and the shortlist/reject status.
class ApplicantsService {
  ApplicantsService(this._api);

  final ApiClient _api;

  /// Status label to the value the backend filters by ("Open" is "Opened").
  static String statusParam(String label) =>
      label == _kOpenLabel ? _kOpenParam : label;

  Future<ApiResponse> _post(
    String path,
    Map<String, dynamic> body, {
    bool allowAlternate = false,
    bool emptyOnNotFound = false,
  }) async {
    final res = await _api.post(path, body: body);
    // 404 "No ... found" is the backend's empty list: the web only logs it
    // and shows no applicants.
    if (emptyOnNotFound && res.errorCode == _kNoResultsCode) {
      return const ApiResponse(errorCode: 0, message: '', data: {});
    }
    final ok =
        res.isSuccess ||
        (allowAlternate && res.errorCode == _kAlternateSuccessCode);
    if (!ok) {
      throw ApiException(
        res.message.isEmpty ? _fallbackError : res.message,
        code: res.errorCode,
      );
    }
    return res;
  }

  Map<String, dynamic> _map(ApiResponse res) => res.data is Map<String, dynamic>
      ? res.data as Map<String, dynamic>
      : const {};

  /// Jobs of [jobStatus] (a label) and the applicants of [jobId], or of the
  /// first job when [jobId] is empty.
  Future<ApplicantsPage> fetchApplicants({
    required String jobStatus,
    String jobId = '',
  }) async {
    final res = await _post(EmployerEndpoints.applicantsDashboard, {
      'job_id': jobId.isEmpty ? '' : idValue(jobId),
      'job_status': statusParam(jobStatus),
    }, allowAlternate: true, emptyOnNotFound: true);
    return ApplicantsPage.fromJson(_map(res), requestedJobId: jobId);
  }

  /// Applicants of [jobId] in one category such as "Shortlisted".
  Future<List<Applicant>> fetchByCategory({
    required String jobId,
    required String category,
  }) async {
    final res = await _post(EmployerEndpoints.filterApplicantsByStatus, {
      'job_id': idValue(jobId),
      'status': category,
    }, emptyOnNotFound: true);
    return _applicants(res);
  }

  /// Applicants of the job that match the chosen skills and cities.
  Future<List<Applicant>> filter({
    required String jobId,
    required ApplicantFilters filters,
  }) async {
    final res = await _post(
      EmployerEndpoints.filterApplicantsByRole,
      filters.toPayload(jobId),
      emptyOnNotFound: true,
    );
    return _applicants(res);
  }

  List<Applicant> _applicants(ApiResponse res) =>
      readList(_map(res)['candidates_short_desc'])
          .map(Applicant.fromJson)
          .where((a) => a.professionalId.isNotEmpty)
          .toList();

  Future<ApplicantDetail> fetchDetail({
    required String jobId,
    required String professionalId,
  }) async {
    final res = await _post(EmployerEndpoints.applicantDetail, {
      'job_id': idValue(jobId),
      'professional_id': idValue(professionalId),
    });
    return ApplicantDetail.fromJson(_map(res));
  }

  /// Sets the application status; [status] is an `ApplicantStatus.requestValue`.
  Future<void> updateStatus({
    required String jobId,
    required String professionalId,
    required String status,
    String feedback = '',
  }) async {
    await _post(EmployerEndpoints.updateApplicationStatus, {
      'job_id': idValue(jobId),
      'professional_id': idValue(professionalId),
      'status': status,
      'feedback': feedback,
    });
  }

  /// Saves [notes]; an empty text clears the note.
  Future<void> saveNotes({
    required String jobId,
    required String professionalId,
    required String notes,
  }) async {
    await _post(EmployerEndpoints.saveApplicantNotes, {
      'custom_notes': notes,
      'type': notes.isEmpty ? _kClearNotes : _kUpdateNotes,
      'professional_id': idValue(professionalId),
      'job_id': idValue(jobId),
    });
  }
}
