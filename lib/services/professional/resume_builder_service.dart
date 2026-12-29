import '../../config/app_config.dart';
import '../../models/common/picked_document.dart';
import '../../models/professional/resume_builder/conversation_models.dart';
import '../../models/professional/resume_builder/generated_resume.dart';
import '../../models/professional/resume_builder/resume_agent_reply.dart';
import '../api/api_client.dart';
import '../api/api_endpoints.dart';
import '../api/api_exception.dart';
import '../api/api_response.dart';
import '../api/multipart_files.dart';

/// The resume agent and its helpers answer `error_code: 200` on success.
const int _kAgentSuccess = 200;
const String _kFailed = 'Something went wrong. Please try again.';

/// Result of "Update Profile" / Finish: [status] is `done`,
/// `needs_confirmation` (ask the user to confirm accuracy) or `error`.
typedef CompleteResult = ({String status, Map<String, dynamic> data});

ApiResponse _ok(ApiResponse res, [String fallback = _kFailed]) {
  if (res.errorCode == _kAgentSuccess) return res;
  throw ApiException(
    res.message.isEmpty ? fallback : res.message,
    code: res.errorCode,
  );
}

Map<String, dynamic> _map(Object? data) =>
    data is Map<String, dynamic> ? data : const {};

/// Navi's resume builder chat, profile edits, looks, finish and private
/// details (web: `services/professional/resume_builder.js`, `navi.js`,
/// `resume_apply.js`).
class ResumeBuilderService {
  ResumeBuilderService(this._api);

  final ApiClient _api;

  /// One chat step against the Flue agent. [payload] is
  /// `{flag: init|clear|start|step, ...}`; [file] makes it a `start` upload.
  Future<ResumeAgentReply> agent(
    Map<String, dynamic> payload, {
    PickedDocument? file,
  }) async {
    final url = '${AppConfig.flueAgentUrl}${ApiEndpoints.resumeBuilderAgent}';
    final ApiResponse res;
    if (file != null) {
      res = await _api.postForm(
        url,
        fields: {'flag': 'start'},
        files: [await multipartFromPicked('file', file)],
      );
    } else {
      res = await _api.post(url, body: payload);
    }
    return ResumeAgentReply.fromJson(_map(_ok(res).data));
  }

  /// Saves an edit from the profile panel; returns the updated panel.
  /// [params] is `{section, data}` or `{section, restore}`.
  Future<ResumePanel?> updateProfile(Map<String, dynamic> params) async {
    final res = _ok(
      await _api.post(ApiEndpoints.resumeAgentProfileUpdate, body: params),
    );
    return ResumePanel.fromJson(_map(res.data));
  }

  /// Saves the chosen look.
  Future<void> setTemplate(String template, {bool refreshPreview = false}) =>
      _api
          .post(
            ApiEndpoints.resumeAgentTemplate,
            body: {'template': template, 'refresh_preview': refreshPreview},
          )
          .then(
            (res) =>
                _ok(res, 'Could not change the template. Please try again.'),
          )
          .then((_) {});

  /// The user's own resume in every look; empty when it cannot be made (the
  /// sample images are shown instead).
  Future<Map<String, ResumeLookPreview>> templatePreviews() async {
    try {
      final res = await _api.post(ApiEndpoints.resumeAgentTemplatePreviews);
      if (res.errorCode != _kAgentSuccess) return const {};
      return parsePreviews(_map(res.data));
    } on ApiException {
      return const {};
    }
  }

  /// "Update Profile": confirms everything and creates the resume.
  Future<CompleteResult> complete(Map<String, dynamic> params) async {
    try {
      final res = await _api.post(
        ApiEndpoints.resumeAgentComplete,
        body: params,
      );
      final data = _map(res.data);
      // "Confirm your resume is accurate" is a normal step, not an error.
      if (data['needs_accuracy_confirmation'] == true) {
        return (status: 'needs_confirmation', data: data);
      }
      if (res.errorCode == _kAgentSuccess) return (status: 'done', data: data);
      throw ApiException(res.message.isEmpty ? _kFailed : res.message);
    } on ApiException {
      rethrow;
    }
  }

  /// Confirms accuracy and returns the CDN path of the Navi resume.
  Future<String> downloadGenerated(String format) async {
    final res = _ok(
      await _api.post(
        ApiEndpoints.resumeAgentDownload,
        body: {'accuracy_confirmed': true, 'format': format},
      ),
    );
    return _map(res.data)['generated_resume']?.toString() ?? '';
  }

  /// The resume Navi generated last, for the profile page. Empty when there
  /// is none or it cannot be read (web only logs the failure).
  Future<GeneratedResume> generatedResume() async {
    try {
      final res = await _api.get(ApiEndpoints.resumeAgentGeneratedResume);
      if (res.errorCode != _kAgentSuccess) return GeneratedResume.empty;
      return GeneratedResume.fromJson(_map(res.data));
    } on Object {
      return GeneratedResume.empty;
    }
  }

  /// Fire-and-forget analytics (never shows an error). [event] is one of
  /// get_started, start_option, previous_chats, clear, compare, ...
  Future<void> track(String event, [Map<String, dynamic>? properties]) async {
    try {
      await _api.post(
        ApiEndpoints.resumeAgentTrack,
        body: {'event': event, 'properties': properties ?? const {}},
      );
    } on Object {
      // tracking must never bother the user
    }
  }

  Future<PrivateDetails> privateDetails() async {
    final res = _ok(
      await _api.post(ApiEndpoints.resumeAgentPrivateDetails, body: const {}),
    );
    return PrivateDetails.fromJson(_map(res.data));
  }

  Future<void> savePrivateDetails(PrivateDetails details) async {
    _ok(
      await _api.post(
        ApiEndpoints.resumeAgentPrivateDetailsSave,
        body: details.toPayload(),
      ),
    );
  }

  /// The Profile page data of the user, used as the "Before" of Compare.
  Future<Map<String, dynamic>> profileDashboard() async {
    final res = await _api.postForm(ApiEndpoints.professionalProfileDashboard);
    if (!res.isSuccess) throw ApiException(res.message);
    return _map(res.data);
  }
}

/// `{previews: [{key, image, images, pages}]}` -> by template key.
Map<String, ResumeLookPreview> parsePreviews(Map<String, dynamic> data) {
  final list = data['previews'];
  if (list is! List) return const {};
  return {
    for (final item in list.whereType<Map<String, dynamic>>())
      (item['key'] ?? '').toString(): ResumeLookPreview.fromJson(item),
  };
}
