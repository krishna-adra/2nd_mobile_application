import '../../models/common/user_role.dart';
import '../../utils/hash.dart';
import '../api/api_client.dart';
import '../api/api_exception.dart';
import '../api/api_response.dart';
import '../api/employer_endpoints.dart';

/// Backend `flag` of each signup step on `/employer_register`.
const String kEmployerAccountFlag = 'new_user_signup';
const String kEmployerDetailsFlag = 'employer_account_details';

/// Signup steps in order; the backend's `Registration_status` is one of these.
const List<String> kEmployerSignupSteps = [
  kEmployerAccountFlag,
  kEmployerDetailsFlag,
];

/// Employer signup (web: `handle_employer_new_user_signup` and
/// `handle_employer_account_details`). The calls go out with the employer
/// role even though nobody is signed in yet.
class EmployerSignupService {
  EmployerSignupService(this._api);

  final ApiClient _api;

  /// Step 1: creates the pending account.
  Future<void> registerAccount({
    required String email,
    required String organizationName,
    required String password,
  }) => _register({
    'flag': kEmployerAccountFlag,
    'email_id': email,
    'organization_name': organizationName,
    'terms_and_conditions': true,
    'user_pwd': sha256Hex(password),
    'login_mode': 'Manual',
  });

  /// Step 2: the contact person and organisation details.
  Future<void> saveDetails(Map<String, dynamic> details) =>
      _register({...details, 'flag': kEmployerDetailsFlag});

  Future<void> _register(Map<String, dynamic> body) async {
    final res = await _post(body);
    if (res.isSuccess) return;
    throw ApiException(
      res.message.isEmpty
          ? 'Something went wrong. Please try again.'
          : res.message,
      code: res.errorCode,
    );
  }

  Future<ApiResponse> _post(Map<String, dynamic> body) async {
    final previous = _api.role;
    _api.role = UserRole.employer;
    try {
      return await _api.post(EmployerEndpoints.employerRegister, body: body);
    } finally {
      _api.role = previous;
    }
  }
}
