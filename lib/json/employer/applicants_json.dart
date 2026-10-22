import 'dart:convert';

import 'package:flutter/services.dart';

import '../../validate/common/file_rules.dart';

const String _kAssetPath = 'assets/json/employer/applicants.json';
const int _kBytesPerMegabyte = 1024 * 1024;

/// A pick-list entry whose [value] goes to the backend and [label] is shown.
typedef ApplicantChoice = ({String label, String value});

/// A reason chip in the best-fit feedback sheet.
typedef FeedbackReason = ({String id, String label});

/// Static data of the Applicants tab, loaded from
/// `assets/json/employer/applicants.json` (the Flutter side of
/// `json/json_data/employer`).
class ApplicantsJson {
  const ApplicantsJson(this._data);

  static Future<ApplicantsJson> load() async {
    final raw = await rootBundle.loadString(_kAssetPath);
    return ApplicantsJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  final Map<String, dynamic> _data;

  List<String> _strings(String key) => List<String>.from(_data[key] as List);

  List<Map<String, dynamic>> _maps(String key) =>
      (_data[key] as List).cast<Map<String, dynamic>>();

  List<String> get jobStatuses => _strings('job_status');
  List<String> get categories => _strings('job_category');
  List<String> get rejectReasons => _strings('reject_reasons');

  List<ApplicantChoice> get sortOptions => [
    for (final e in _maps('sort_options'))
      (label: e['label'] as String, value: e['value'] as String),
  ];

  /// Invited-list filters; `value` is the backend `invited_mode` ('' = all).
  List<ApplicantChoice> get invitedFilters => [
    for (final e in _maps('invited_filters'))
      (label: e['label'] as String, value: e['mode'] as String),
  ];

  List<FeedbackReason> get notAMatchReasons => _reasons('not_a_match_options');
  List<FeedbackReason> get strongMatchReasons =>
      _reasons('strong_match_options');

  List<FeedbackReason> _reasons(String key) => [
    for (final e in _maps(key))
      (id: e['id'] as String, label: e['label'] as String),
  ];

  /// Subject prefilled in the interview invitation; `{job_title}` is replaced.
  String get inviteSubject => _data['invite_subject'] as String;

  String get meetingLinkPlaceholder =>
      _data['meeting_link_placeholder'] as String;

  /// Message template for 'link' or 'availability' scheduling.
  String inviteTemplate(String key) =>
      (_data['invite_templates'] as Map<String, dynamic>)[key] as String;

  Map<String, dynamic> get _attachments =>
      _data['attachments'] as Map<String, dynamic>;

  int get maxAttachments => (_attachments['max_files'] as num).toInt();

  /// Upload rule for interview attachments (web `schedule_interview` dropzone).
  FileRule get attachmentRule => FileRule(
    extensions: List<String>.from(_attachments['extensions'] as List),
    invalidTypeMessage: 'Invalid file type',
    maxBytes:
        (_attachments['max_megabytes'] as num).toInt() * _kBytesPerMegabyte,
    prefixNameInMessages: true,
  );
}
