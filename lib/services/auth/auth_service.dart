import '../../models/common/picked_document.dart';
import '../../models/common/session.dart';
import '../../models/common/user_role.dart';
import '../../utils/hash.dart';
import '../../utils/token_storage.dart';
import '../api/api_client.dart';
import '../api/api_endpoints.dart';
import '../api/api_exception.dart';
import '../api/api_response.dart';
import '../api/multipart_files.dart';

/// Result of a login attempt. [needsEmailVerification] mirrors the web's
/// "error 401 with user_role" case that offers to resend the verification mail.
class LoginResult {
  const LoginResult({this.session, this.resendToken});

  final Session? session;
  final String? resendToken;

  bool get needsEmailVerification => resendToken != null;
}

/// Port of `services/auth`: login, password reset and professional signup.
class AuthService {
  AuthService(this._api, this._tokens);

  final ApiClient _api;
  final TokenStorage _tokens;

  Future<LoginResult> login({
    required String email,
    required String password,
  }) async {
    final res = await _api.post(
      ApiEndpoints.login,
      authHeaders: {
        'Authorization': basicAuthHeader(
          email.trim(),
          sha256Hex(password.trim()),
        ),
      },
    );
    final data = res.data is Map ? res.data as Map : const {};

    if (!res.isSuccess) {
      final hasRole = res.errorCode == 401 && data['user_role'] != null;
      if (hasRole) {
        return LoginResult(resendToken: (data['access_token'] ?? '') as String);
      }
      throw ApiException(
        res.message.isEmpty ? 'Login failed' : res.message,
        code: res.errorCode,
      );
    }

    final rawRole = (data['user_role'] ?? '') as String;
    final userRole = UserRole.fromBackend(rawRole);
    await _tokens.save((data['access_token'] ?? '') as String, role: userRole);

    final role = userRole == UserRole.employer
        ? UserRole.employer.headerValue
        : rawRole;

    return LoginResult(
      session: Session(
        email: email.trim(),
        role: role,
        registrationStatus: (data['Registration_status'] ?? '') as String,
        paymentStatus: (data['payment_status'] ?? '') as String,
        pricingCategory: (data['pricing_category'] ?? '') as String,
        showProfileOverlay: data['resume_builder_model'] == true,
        isRecruiter: rawRole.contains('recruiter'),
      ),
    );
  }

  Future<String> forgotPassword(String email) async {
    final res = await _api.post(
      ApiEndpoints.forgotPassword,
      body: {'email_id': email},
    );
    return _messageOrThrow(
      res,
      'Could not send the reset link. Please try again.',
    );
  }

  Future<String> resendVerification({
    required String email,
    required String token,
  }) async {
    final res = await _api.post(
      ApiEndpoints.resendEmail,
      body: {'email_id': email},
      authHeaders: {'Authorization': 'Bearer $token'},
    );
    if (res.isSuccess || res.errorCode == 200) return res.message;
    throw ApiException(
      res.message.isEmpty
          ? 'Resend email failed. Please try again.'
          : res.message,
    );
  }

  Future<String> resetPassword({
    required String email,
    required String password,
    String? token,
  }) async {
    final res = await _api.post(
      ApiEndpoints.updatePassword,
      body: {'email_id': email, 'user_pwd': sha256Hex(password)},
      authHeaders: token == null ? null : {'Authorization': 'Bearer $token'},
    );
    return _messageOrThrow(res, 'Reset password failed. Please try again.');
  }

  /// Signup step 1. Returns nothing; the backend creates the pending account.
  Future<void> registerAccount({
    required String email,
    required String password,
    required bool searchAuthorization,
  }) async {
    final res = await _api.post(
      ApiEndpoints.professionalRegister,
      body: {
        'flag': 'new_user_signup',
        'email_id': email,
        'login_mode': 'Manual',
        'user_pwd': sha256Hex(password),
        'is_age_verified': 'Y',
        'search_authorization': searchAuthorization ? 'Y' : 'N',
      },
    );
    _messageOrThrow(res, 'Signup failed. Please try again.');
  }

  /// Signup step 2.
  Future<void> saveAboutYou(Map<String, dynamic> details) async {
    final res = await _api.post(
      ApiEndpoints.professionalRegister,
      body: {...details, 'flag': 'about_you'},
    );
    _messageOrThrow(res, 'Saving About You details failed. Please try again.');
  }

  /// Signup step 3. Always multipart form data, as the web's `FormData`: the
  /// resume goes in `file`; with none, `file` is the text `[]` (the web
  /// JSON-encodes its empty file list).
  Future<void> saveCareerStory(
    Map<String, dynamic> story, {
    PickedDocument? file,
  }) async {
    final body = {...story, 'flag': 'your_career_story'};
    final res = await _api.postForm(
      ApiEndpoints.professionalRegister,
      fields: {
        for (final e in body.entries) e.key: '${e.value}',
        if (file == null) 'file': '[]',
      },
      files: [if (file != null) await multipartFromPicked('file', file)],
    );
    _messageOrThrow(res, 'Something went wrong. Please try again.');
  }

  /// Removes the resume saved on the server for a signup in progress (web:
  /// `/delete_file` with `{email_id, file}`, `file` being the saved file name).
  Future<void> deleteSignupResume({
    required String email,
    required String file,
  }) async {
    final res = await _api.post(
      ApiEndpoints.deleteFile,
      body: {'email_id': email, 'file': file},
    );
    _messageOrThrow(res, 'Something went wrong. Please try again.');
  }

  String _messageOrThrow(ApiResponse res, String fallback) {
    if (res.isSuccess) return res.message;
    throw ApiException(
      res.message.isEmpty ? fallback : res.message,
      code: res.errorCode,
    );
  }
}
