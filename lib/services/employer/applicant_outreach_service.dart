import '../../models/common/json_read.dart';
import '../../models/employer/best_fit_candidate.dart';
import '../../models/employer/interview_invite.dart';
import '../../models/employer/interview_message.dart';
import '../../models/employer/invited_applicant.dart';
import '../api/api_client.dart';
import '../api/api_exception.dart';
import '../api/api_response.dart';
import '../api/employer_endpoints.dart';
import '../api/multipart_files.dart';
import 'applicants_service.dart';

const String _fallbackError = 'Something went wrong. Please try again.';
const int _kAlternateSuccessCode = 200;
const String _kAttachmentField = 'file';
const String _kStrongMatch = 'strong_match';
const String _kNotAMatch = 'not_a_match';
const int _kNoResultsCode = 404;
const String _kBestFitSearchSource = 'best_fit_applicants_details';

/// A job title with the professionals listed under it.
typedef OutreachPage<T> = ({String jobTitle, List<T> items});

/// Reaching out to professionals (web: `services/employer/index.js`): the
/// interview invitation, the invited and best-fit lists, best-fit feedback and
/// the invitation to apply.
class ApplicantOutreachService {
  ApplicantOutreachService(this._api);

  final ApiClient _api;

  Future<ApiResponse> _post(
    String path,
    Map<String, dynamic> body, {
    bool allowAlternate = false,
    bool emptyOnNotFound = false,
  }) async {
    final res = await _api.post(path, body: body);
    // 404 "No ... found" is the backend's empty list: the web only logs it
    // and shows no professionals.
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

  /// Emails the interview invitation with its attachments as a multipart form.
  Future<void> inviteToInterview(InterviewInvite invite) async {
    final fields = {
      'job_id': invite.jobId,
      'email_id': invite.email,
      'professional_id': invite.professionalId,
      'message': InterviewMessage.toHtml(invite.message),
      'subject': invite.subject,
    };
    final files = [
      for (final file in invite.attachments)
        await multipartFromPicked(_kAttachmentField, file),
    ];
    final res = await _api.postForm(
      EmployerEndpoints.inviteToInterview,
      fields: fields,
      files: files,
    );
    if (!res.isSuccess) {
      throw ApiException(
        res.message.isEmpty ? _fallbackError : res.message,
        code: res.errorCode,
      );
    }
  }

  Future<OutreachPage<InvitedApplicant>> fetchInvited(String jobId) async {
    final res = await _post(EmployerEndpoints.invitedApplicants, {
      'job_id': idValue(jobId),
    }, emptyOnNotFound: true);
    return _invited(_map(res));
  }

  /// Server-side search of the invited list (web: error code 200 means found).
  Future<OutreachPage<InvitedApplicant>> searchInvited({
    required String jobId,
    required String text,
  }) async {
    final res = await _post(EmployerEndpoints.searchInvitedApplicants, {
      'job_id': idValue(jobId),
      'search_text': text,
      'search_req_from': '',
      'search_req_from_required': false,
    }, allowAlternate: true, emptyOnNotFound: true);
    return _invited(_map(res));
  }

  /// Server-side search of the best-fit list: the web uses the same endpoint
  /// as the invited search, marked with `search_req_from`.
  Future<OutreachPage<BestFitCandidate>> searchBestFit({
    required String jobId,
    required String text,
  }) async {
    final res = await _post(EmployerEndpoints.searchInvitedApplicants, {
      'job_id': idValue(jobId),
      'search_text': text,
      'search_req_from': _kBestFitSearchSource,
      'search_req_from_required': true,
    }, allowAlternate: true, emptyOnNotFound: true);
    return _bestFit(_map(res));
  }

  OutreachPage<InvitedApplicant> _invited(Map<String, dynamic> data) => (
    jobTitle: readString(data, 'job_title'),
    items: readList(data['final_result'])
        .map(InvitedApplicant.fromJson)
        .toList(),
  );

  Future<OutreachPage<BestFitCandidate>> fetchBestFit(String jobId) async {
    final res = await _post(EmployerEndpoints.bestFitApplicants, {
      'job_id': idValue(jobId),
    }, emptyOnNotFound: true);
    return _bestFit(_map(res));
  }

  OutreachPage<BestFitCandidate> _bestFit(Map<String, dynamic> data) => (
    jobTitle: readString(data, 'job_title'),
    items: readList(data['final_result'])
        .map(BestFitCandidate.fromJson)
        .toList(),
  );

  /// Strong match or not a match, with the ticked reasons and an optional note.
  Future<String> sendBestFitFeedback({
    required String jobId,
    required String professionalId,
    required bool isStrongMatch,
    required List<String> options,
    String text = '',
  }) async {
    final res = await _post(EmployerEndpoints.bestFitFeedback, {
      'job_id': idValue(jobId),
      'professional_id': professionalId.split('-').last,
      'thumb_type': isStrongMatch ? _kStrongMatch : _kNotAMatch,
      'selected_options': options,
      'employer_candidate_feedback_text': text,
    }, allowAlternate: true);
    return res.message.isEmpty ? 'Feedback submitted.' : res.message;
  }

  /// Invites a best-fit professional to apply (web `invite_from` is empty there).
  Future<void> inviteToApply({
    required String jobId,
    required String professionalId,
    String message = '',
  }) async {
    await _post(EmployerEndpoints.inviteToApply, {
      'professional_id': professionalId.split('-').last,
      'job_id': idValue(jobId),
      'employer_feedback': message,
      'invite_from': '',
    });
  }
}
