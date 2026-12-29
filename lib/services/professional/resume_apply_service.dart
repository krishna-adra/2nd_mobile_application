import 'dart:typed_data';

import '../../models/professional/apply_check.dart';
import '../api/api_client.dart';
import '../api/api_endpoints.dart';
import '../api/api_exception.dart';
import '../api/api_response.dart';

const String _kFailed = 'Something went wrong. Please try again.';
const String _kPrepareFailed =
    'I couldn’t prepare your customised resume just now. Please try again.';
const int _kOkCode = 200;

/// The resume agent answers success with 200 (the rest of the API uses 0).
bool _isOk(ApiResponse r) => r.errorCode == _kOkCode || r.isSuccess;

/// A cover letter drafted by AI: the [text] and an optional [note] for the user.
typedef CoverLetterDraft = ({String text, String note});

/// A file made on the spot (a customised or generated resume).
typedef ApplyResumeFile = ({Uint8List bytes, String name});

/// Apply-flow endpoints (web: `services/professional/resume_apply.js` and the
/// cover-letter draft in `jobs.js`).
class ResumeApplyService {
  ResumeApplyService(this._api);

  final ApiClient _api;

  /// Body of the check call (web: `params`).
  static Map<String, dynamic> checkBody(
    int jobId, {
    bool preview = false,
    String? part,
    String? resumeId,
  }) => {
    'job_id': jobId,
    if (preview) 'preview': true,
    'part': ?part,
    if (resumeId != null && resumeId.isNotEmpty) 'resume_id': resumeId,
  };

  /// Body of the prepare call (web: `{ version_id, generated? }`).
  static Map<String, dynamic> prepareBody({
    String? versionId,
    bool generated = false,
  }) => {'version_id': versionId, if (generated) 'generated': true};

  /// Fire-and-forget analytics event for the Navi flows (`/resume_agent/track`),
  /// e.g. `apply_popup_shown`, `apply_popup_choice`, `applied_with`.
  Future<void> track(String event, [Map<String, dynamic>? properties]) async {
    try {
      await _api.post(
        ApiEndpoints.resumeAgentTrack,
        body: {'event': event, 'properties': properties ?? const {}},
      );
    } on Object {
      // Tracking must never bother the user.
    }
  }

  /// `POST /resume_agent/apply/check`. With [preview] it also returns the
  /// job-match `field_check` and the `sample`; [part] (`field` or `sample`)
  /// asks for just that slow part. [resumeId] keeps a customised resume
  /// selected only while it still exists.
  Future<ApplyCheck> check(
    int jobId, {
    bool preview = false,
    String? part,
    String? resumeId,
  }) async {
    final res = await _api.post(
      ApiEndpoints.resumeApplyCheck,
      body: checkBody(jobId, preview: preview, part: part, resumeId: resumeId),
    );
    if (!_isOk(res)) {
      throw ApiException(res.message.isEmpty ? _kFailed : res.message);
    }
    final data = res.data;
    return ApplyCheck.fromJson(data is Map<String, dynamic> ? data : const {});
  }

  /// `POST /resume_agent/apply/gate`: the user came from the "profile isn't
  /// ready" prompt. Returns `active`; false on any failure.
  Future<bool> gate() async {
    try {
      final res = await _api.post(ApiEndpoints.resumeApplyGate, body: {});
      final data = res.data;
      return _isOk(res) && data is Map && data['active'] == true;
    } on ApiException {
      return false;
    }
  }

  /// `POST /resume_agent/apply/used`: the resume file the user applied to
  /// [jobId] with; empty when unknown.
  Future<String> usedResume(int jobId) async {
    try {
      final res = await _api.post(
        ApiEndpoints.resumeApplyUsed,
        body: {'job_id': jobId},
      );
      final data = res.data;
      return _isOk(res) && data is Map
          ? (data['resume_name'] ?? '').toString()
          : '';
    } on ApiException {
      return '';
    }
  }

  /// `POST /resume_agent/apply/resume`: makes a customised resume ([versionId])
  /// or the 2C resume ([generated]) ready to apply with and returns its file
  /// name. Throws [ApiException] with the user-facing message.
  Future<String> prepareResume({
    String? versionId,
    bool generated = false,
  }) async {
    final res = await _api.post(
      ApiEndpoints.resumeApplyResume,
      body: prepareBody(versionId: versionId, generated: generated),
    );
    final data = res.data;
    final name = _isOk(res) && data is Map
        ? (data['resume_name'] ?? '').toString()
        : '';
    if (name.isEmpty) {
      throw ApiException(res.message.isEmpty ? _kPrepareFailed : res.message);
    }
    return name;
  }

  /// `POST /generate_cover_letter`: an AI draft for the job (web:
  /// `handle_get_cover_letter_with_ai`).
  Future<CoverLetterDraft> draftCoverLetter({
    required String companyName,
    required String jobTitle,
    required String jobDesc,
  }) async {
    final res = await _api.post(
      ApiEndpoints.generateCoverLetter,
      body: {
        'company_name': companyName,
        'job_title': jobTitle,
        'job_desc': jobDesc,
      },
    );
    final data = res.data;
    if (!res.isSuccess || data is! String || data.isEmpty) {
      throw ApiException(res.message.isEmpty ? _kFailed : res.message);
    }
    return (text: data, note: res.note);
  }

  /// A customised ([versionId]) or 2C resume as a file
  /// (`/resume_agent/tailor/file`), to view or download from the apply sheet.
  Future<ApplyResumeFile> file({String? versionId}) async {
    final r = await _api.getBytes(
      ApiEndpoints.resumeTailorFile,
      query: {
        if (versionId != null)
          'version_id': versionId
        else
          'source': 'generated',
      },
    );
    return (bytes: r.bytes, name: r.headers['x-resume-name'] ?? '');
  }
}
