import '../../models/common/picked_document.dart';
import '../../models/employer/employer_org_profile.dart';
import '../api/api_client.dart';
import '../api/employer_endpoints.dart';
import '../api/multipart_files.dart';
import '../professional/ensure_success.dart';

const String _kLoadFailed = 'Could not load your organisation';
const String _kSaveFailed = 'Something went wrong. Please try again.';

/// Organisation profile and hiring team calls (web: `handle_get_employer_profile`
/// and the update, team and logo handlers). Writes return nothing; the store
/// reloads the profile afterwards.
class EmployerProfileService {
  EmployerProfileService(this._api);

  final ApiClient _api;

  Future<EmployerOrgProfile> fetchProfile() async {
    final res = ensureSuccess(
      await _api.get(EmployerEndpoints.profileDashboard),
      _kLoadFailed,
    );
    final data = res.data;
    return EmployerOrgProfile.fromJson(
      data is Map<String, dynamic> ? data : const {},
    );
  }

  /// Body: `org_type`, `sector`, `city`, `country`, `website_url`.
  Future<void> updateOrganisation(Map<String, dynamic> body) =>
      _write(EmployerEndpoints.updateCompanyDetails, body);

  Future<void> updateDescription(String description) => _write(
    EmployerEndpoints.updateOrganisationDescription,
    {'org_desc': description},
  );

  Future<void> addMember(Map<String, dynamic> body) =>
      _write(EmployerEndpoints.addTeamMember, body);

  /// The owner's row goes through a different endpoint than everyone else's.
  Future<void> updateMember(
    Map<String, dynamic> body, {
    required bool isOwner,
  }) => _write(
    isOwner
        ? EmployerEndpoints.updateHiringTeamDetails
        : EmployerEndpoints.updateTeamMember,
    body,
  );

  Future<void> deleteMember(String userId) => _write(
    EmployerEndpoints.deleteTeamMember,
    {'sub_user_id': int.tryParse(userId) ?? userId},
  );

  Future<void> uploadLogo(PickedDocument file) async {
    final res = await _api.postForm(
      EmployerEndpoints.uploadLogo,
      files: [await multipartFromPicked('profile_pic', file)],
    );
    ensureSuccess(res, _kSaveFailed);
  }

  Future<void> deleteLogo() => _write(EmployerEndpoints.deleteLogo, const {});

  Future<void> _write(String path, Map<String, dynamic> body) async {
    ensureSuccess(await _api.post(path, body: body), _kSaveFailed);
  }
}
