import 'dart:convert';

import 'package:flutter/services.dart';

/// A sort choice: [value] is sent to the backend as `param` (empty = default).
class JobSortOption {
  const JobSortOption(this.value, this.label);

  factory JobSortOption.fromJson(Map<String, dynamic> json) =>
      JobSortOption(json['value'] as String, json['label'] as String);

  final String value;
  final String label;
}

/// How an application status is shown: chip label, colour family and how
/// many of the four progress segments are filled.
class ApplicationStatusStyle {
  const ApplicationStatusStyle({
    required this.label,
    required this.tone,
    required this.steps,
  });

  factory ApplicationStatusStyle.fromJson(Map<String, dynamic> json) =>
      ApplicationStatusStyle(
        label: json['label'] as String,
        tone: json['tone'] as String,
        steps: (json['steps'] as num).toInt(),
      );

  final String label;
  final String tone;
  final int steps;
}

/// Static jobs data, loaded from `assets/json/jobs.json` (the Flutter side of
/// `json/json_data/professional` and `filters`).
class JobsJson {
  const JobsJson._(this._data);

  static Future<JobsJson> load() async {
    final raw = await rootBundle.loadString('assets/json/jobs.json');
    return JobsJson._(jsonDecode(raw) as Map<String, dynamic>);
  }

  final Map<String, dynamic> _data;

  List<String> _strings(String key) => List<String>.from(_data[key] as List);

  List<JobSortOption> _sorts(String key) => (_data[key] as List)
      .map((e) => JobSortOption.fromJson(e as Map<String, dynamic>))
      .toList();

  List<JobSortOption> get sortOptions => _sorts('job_sort_by_options');
  List<JobSortOption> get appliedSortOptions =>
      _sorts('applied_job_sort_by_options');
  List<String> get countries => _strings('filter_country_list');
  List<String> get workplaceOptions => _strings('workplace_options');
  List<String> get notInterestedOptions =>
      _strings('not_interested_feedback_options');
  List<String> get goodMatchOptions => _strings('good_match_feedback_options');

  /// Style for a backend `application_status`, or null when unknown.
  ApplicationStatusStyle? applicationStatus(String? status) {
    final map = _data['application_statuses'] as Map<String, dynamic>;
    final entry = map[status];
    return entry == null
        ? null
        : ApplicationStatusStyle.fromJson(entry as Map<String, dynamic>);
  }
}
