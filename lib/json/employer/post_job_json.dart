import 'dart:convert';

import 'package:flutter/services.dart';

import '../common/auth_json.dart';

/// One way to start a job post (board step 1): the web's
/// `employer_post_job_option` plus its subtitle and icon key.
class PostOption {
  const PostOption({
    required this.value,
    required this.subtitle,
    required this.icon,
  });

  factory PostOption.fromJson(Map<String, dynamic> json) => PostOption(
    value: json['value'] as String,
    subtitle: json['subtitle'] as String,
    icon: json['icon'] as String,
  );

  /// The string the web keeps in `post_job_option`.
  final String value;
  final String subtitle;
  final String icon;
}

/// A wizard step as shown in the header: title and subtitle.
class PostStepInfo {
  const PostStepInfo({
    required this.key,
    required this.title,
    required this.subtitle,
  });

  factory PostStepInfo.fromJson(Map<String, dynamic> json) => PostStepInfo(
    key: json['key'] as String,
    title: json['title'] as String,
    subtitle: (json['subtitle'] ?? '') as String,
  );

  final String key;
  final String title;
  final String subtitle;
}

/// Static data of the post-a-job wizard, loaded from
/// `assets/json/employer/post_job.json` (web: `auth_json` post-job lists and
/// `employer_json`).
class PostJobJson {
  const PostJobJson._(this._data);

  static Future<PostJobJson> load() async {
    final raw = await rootBundle.loadString(
      'assets/json/employer/post_job.json',
    );
    return PostJobJson.fromMap(jsonDecode(raw) as Map<String, dynamic>);
  }

  /// Builds the data from an already decoded map (tests).
  factory PostJobJson.fromMap(Map<String, dynamic> data) => PostJobJson._(data);

  final Map<String, dynamic> _data;

  List<String> _strings(String key) => List<String>.from(_data[key] as List);

  List<PostStepInfo> get steps => (_data['steps'] as List)
      .map((e) => PostStepInfo.fromJson(e as Map<String, dynamic>))
      .toList();
  List<PostOption> get postOptions => (_data['post_options'] as List)
      .map((e) => PostOption.fromJson(e as Map<String, dynamic>))
      .toList();

  List<String> get workplaceTypes => _strings('workplace_type');
  List<String> get timeCommitments => _strings('time_commitment');
  List<String> get timeZones => _strings('time_zone');
  List<String> get jobTypes => _strings('job_type');
  List<String> get durations => _strings('duration');
  List<String> get schedules => _strings('schedule');
  List<String> get compensations => _strings('compensation');
  List<String> get candidateExperiences => _strings('candidate_experience');
  List<String> get specialisations => _strings('specialisation');
  List<String> get currencies => _strings('currencies');
  List<String> get yesNo => _strings('yes_no');
  List<String> get skills => _strings('skills');

  /// [values] as select options (value = position), for `SelectField`.
  static List<Option> asOptions(List<String> values) => [
    for (var i = 0; i < values.length; i++) Option(i, values[i]),
  ];

  /// The option whose label is [label], or null.
  static Option? optionFor(List<Option> options, String label) {
    for (final o in options) {
      if (o.label == label) return o;
    }
    return null;
  }
}
