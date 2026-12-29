import 'dart:typed_data';

import '../../models/professional/resume_builder/resume_agent_reply.dart';
import '../../models/professional/resume_builder/tailor_models.dart';
import '../api/api_client.dart';
import '../api/api_endpoints.dart';
import '../api/api_exception.dart';
import '../api/api_response.dart';
import 'resume_builder_service.dart' show parsePreviews;

const int _kSuccess = 200;
const String _kFailed = 'Something went wrong. Please try again.';
const String _kCouldNot = 'I couldn\'t do that just now. Please try again.';

Map<String, dynamic> _map(Object? data) =>
    data is Map<String, dynamic> ? data : const {};

ApiResponse _ok(ApiResponse res, String fallback) {
  if (res.errorCode == _kSuccess) return res;
  throw ApiException(res.message.isEmpty ? fallback : res.message);
}

/// A resume file with the name the backend gave it (`x-resume-name`).
typedef ResumeFile = ({Uint8List bytes, String name});

/// Customise a resume for a job (web: `services/professional/resume_tailor.js`).
/// Chat-style calls return [TailorReply]; failures throw [ApiException] with
/// the message the web shows in its toast.
class ResumeTailorService {
  ResumeTailorService(this._api);

  final ApiClient _api;

  Future<TailorReply> _reply(
    String path,
    Map<String, dynamic> body,
    String fallback,
  ) async => TailorReply.fromJson(
    _map(_ok(await _api.post(path, body: body), fallback).data),
  );

  /// The three ways to give the job. [params]: `{}`, `{replace_id}`,
  /// `{cancel: true}` or `{different: true}`.
  Future<TailorReply> choices([Map<String, dynamic> params = const {}]) =>
      _reply(ApiEndpoints.resumeTailorChoices, params, _kFailed);

  /// The resume to customise from: `original` or `generated`.
  Future<TailorReply> source(String source) => _reply(
    ApiEndpoints.resumeTailorSource,
    {'source': source},
    'I couldn\'t open that resume just now. Please try again.',
  );

  /// The 3 platform jobs that suit the profile best; `{query}` searches,
  /// `{none: true}` asks for the search box.
  Future<TailorReply> jobs([Map<String, dynamic> params = const {}]) =>
      _reply(ApiEndpoints.resumeTailorJobs, params, _kFailed);

  /// `{kind: jd|title|domain|job|mismatch_no, text | job_id, confirm?, ...}`.
  Future<TailorReply> target(Map<String, dynamic> params) => _reply(
    ApiEndpoints.resumeTailorTarget,
    params,
    'I couldn\'t customise your resume just now. Please try again.',
  );

  /// The answer to the current step.
  Future<TailorReply> step({
    required String versionId,
    required TailorAction action,
    String feedback = '',
    List<String>? selected,
  }) => _reply(ApiEndpoints.resumeTailorStep, {
    'version_id': versionId,
    'action': action.wire,
    'feedback': feedback,
    'selected': ?selected,
  }, _kCouldNot);

  /// "Continue where I left off".
  Future<TailorReply> continueVersion(String versionId) => _reply(
    ApiEndpoints.resumeTailorContinue,
    {'version_id': versionId},
    _kCouldNot,
  );

  /// Relevant Experience step: `start|section|details|confirm|cancel`.
  Future<TailorReply> missing(Map<String, dynamic> params) =>
      _reply(ApiEndpoints.resumeTailorMissing, params, _kCouldNot);

  /// The saved customised resumes (at most 2).
  Future<List<TailoredVersion>> list() async {
    final res = _ok(
      await _api.post(ApiEndpoints.resumeTailorList, body: const {}),
      _kFailed,
    );
    final items = _map(res.data)['versions'];
    return (items is List ? items : const [])
        .whereType<Map<String, dynamic>>()
        .map(TailoredVersion.fromJson)
        .toList();
  }

  /// The customised resume panel of a version; null when unavailable.
  Future<TailorView?> view(String versionId) async {
    try {
      final res = await _api.post(
        ApiEndpoints.resumeTailorView,
        body: {'version_id': versionId},
      );
      if (res.errorCode != _kSuccess) return null;
      return TailorView.fromJson(_map(res.data)['view']);
    } on ApiException {
      return null;
    }
  }

  /// The customised resume in every look.
  Future<Map<String, ResumeLookPreview>> previews(String versionId) async {
    try {
      final res = await _api.post(
        ApiEndpoints.resumeTailorPreviews,
        body: {'version_id': versionId},
      );
      return res.errorCode == _kSuccess
          ? parsePreviews(_map(res.data))
          : const {};
    } on ApiException {
      return const {};
    }
  }

  /// Confirms accuracy and creates the file in the chosen look.
  Future<TailorDownload> download({
    required String versionId,
    required String template,
    required String format,
    required String fileName,
  }) async {
    final res = _ok(
      await _api.post(
        ApiEndpoints.resumeTailorDownload,
        body: {
          'version_id': versionId,
          'template': ?(template.isEmpty ? null : template),
          'format': format,
          'file_name': fileName,
          'accuracy_confirmed': true,
        },
      ),
      _kFailed,
    );
    return TailorDownload.fromJson(_map(res.data));
  }

  /// The user's own original / generated resume (or a customised version) as
  /// a file, for the preview.
  Future<ResumeFile> file({String? source, String? versionId}) async {
    final r = await _api.getBytes(
      ApiEndpoints.resumeTailorFile,
      query: {
        if (versionId != null) 'version_id': versionId else 'source': source,
      },
    );
    return (bytes: r.bytes, name: r.headers['x-resume-name'] ?? '');
  }
}
