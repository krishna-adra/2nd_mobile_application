import '../../json/common/auth_json.dart';
import '../../models/professional/next_chapter.dart';
import '../api/api_client.dart';
import '../api/api_endpoints.dart';
import '../api/api_exception.dart';

/// The web answers this endpoint with error_code 200 on success.
const int _kResumeBuilderOk = 200;

/// Profile overlay calls (web: `get_professional_resume_builder` and
/// `handle_professional_your_next_chapter`).
class ProfileOverlayService {
  ProfileOverlayService(this._api, this._auth);

  final ApiClient _api;
  final AuthJson _auth;

  Future<ResumeBuilderData> fetch() async {
    final res = await _api.get(ApiEndpoints.professionalResumeBuilder);
    if (res.errorCode != _kResumeBuilderOk) {
      throw ApiException(
        res.message.isEmpty ? 'Could not load your profile' : res.message,
        code: res.errorCode,
      );
    }
    final data = res.data is Map<String, dynamic>
        ? res.data as Map<String, dynamic>
        : const <String, dynamic>{};
    return ResumeBuilderData(
      about: '${data['about'] ?? ''}',
      answers: NextChapter.fromJson(data, _auth),
    );
  }

  Future<void> submit(NextChapter answers, {required String email}) async {
    final res = await _api.post(
      ApiEndpoints.professionalRegister,
      body: answers.toBody(email: email, jobTypeMapping: _auth.jobTypeMapping),
    );
    if (!res.isSuccess) {
      throw ApiException(
        res.message.isEmpty
            ? 'Something went wrong. Please try again.'
            : res.message,
        code: res.errorCode,
      );
    }
  }
}
