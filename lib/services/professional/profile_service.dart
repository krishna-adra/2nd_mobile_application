import '../../models/common/picked_document.dart';
import '../../models/professional/profile_data.dart';
import '../api/api_client.dart';
import '../api/api_endpoints.dart';
import '../api/multipart_files.dart';
import 'ensure_success.dart';

const String _kSaveFailed = 'Something went wrong. Please try again.';

/// Profile dashboard and every section edit (web: `handle_get_professional_profile`
/// and the `handle_professional_*` update/delete functions). Each write returns
/// nothing; the store reloads the profile afterwards, as the web does.
class ProfileService {
  ProfileService(this._api);

  final ApiClient _api;

  Future<ProfileData> fetchProfile() async {
    final res = ensureSuccess(
      await _api.postForm(ApiEndpoints.professionalProfileDashboard),
      'Could not load your profile',
    );
    final data = res.data;
    return ProfileData.fromJson(data is Map<String, dynamic> ? data : const {});
  }

  Future<void> updatePersonalDetails(Map<String, dynamic> params) =>
      _write(ApiEndpoints.professionalProfileUpdate, params);

  Future<void> updateAbout(String about) =>
      _write(ApiEndpoints.professionalAboutUpdate, {'about': about});

  Future<void> updatePreferences(String preferences) => _write(
    ApiEndpoints.professionalPreferencesUpdate,
    {'preferences': preferences},
  );

  Future<void> saveExperience(Map<String, dynamic> params) =>
      _write(ApiEndpoints.professionalExperienceUpdate, params);

  Future<void> deleteExperience(int id) =>
      _write(ApiEndpoints.professionalExperienceDelete, {'experience_id': id});

  Future<void> saveEducation(Map<String, dynamic> params) =>
      _write(ApiEndpoints.professionalEducationUpdate, params);

  Future<void> deleteEducation(int id) =>
      _write(ApiEndpoints.professionalEducationDelete, {'education_id': id});

  Future<void> saveSkill(Map<String, dynamic> params) =>
      _write(ApiEndpoints.professionalSkillsUpdate, params);

  Future<void> deleteSkill(int id) =>
      _write(ApiEndpoints.professionalSkillDelete, {'skill_id': id});

  Future<void> saveLanguage(Map<String, dynamic> params) =>
      _write(ApiEndpoints.professionalLanguageUpdate, params);

  Future<void> deleteLanguage(int id) =>
      _write(ApiEndpoints.professionalLanguageDelete, {'language_id': id});

  Future<void> saveAdditionalInfo(Map<String, dynamic> params) =>
      _write(ApiEndpoints.updateProfessionalAdditionalInfo, params);

  Future<void> deleteAdditionalInfo(int id) =>
      _write(ApiEndpoints.deleteProfessionalAdditionalInfo, {'info_id': id});

  Future<void> saveSocialLink(Map<String, dynamic> params) =>
      _write(ApiEndpoints.professionalSocialLinkUpdate, params);

  Future<void> deleteSocialLink(int id) =>
      _write(ApiEndpoints.professionalSocialLinkDelete, {'link_id': id});

  /// Uploads a PDF resume; the backend parses it into the profile (web
  /// `handle_update_user_resume`).
  Future<void> uploadResume(PickedDocument file) async {
    final res = await _api.postForm(
      ApiEndpoints.professionalProfileExtraction,
      fields: const {'from_profile_dashboard': 'false'},
      files: [await multipartFromPicked('file', file)],
    );
    ensureSuccess(res, _kSaveFailed);
  }

  Future<void> deleteResume() async {
    ensureSuccess(await _api.get(ApiEndpoints.deleteUserResume), _kSaveFailed);
  }

  /// Uploads the intro video, an MP4 (web `handle_update_user_video`).
  Future<void> uploadVideo(PickedDocument file) async {
    final res = await _api.postForm(
      ApiEndpoints.professionalVideoUpload,
      files: [await multipartFromPicked('intro_video', file)],
    );
    ensureSuccess(res, _kSaveFailed);
  }

  Future<void> deleteVideo() =>
      _write(ApiEndpoints.deleteProfessionalIntroVideo, const {});

  Future<void> uploadPhoto(PickedDocument file) async {
    final res = await _api.postForm(
      ApiEndpoints.uploadUserProfilePic,
      files: [await multipartFromPicked('profile_pic', file)],
    );
    ensureSuccess(res, _kSaveFailed);
  }

  Future<void> deletePhoto() =>
      _write(ApiEndpoints.deleteUserProfilePic, const {});

  Future<void> _write(String path, Map<String, dynamic> body) async {
    ensureSuccess(await _api.post(path, body: body), _kSaveFailed);
  }
}
