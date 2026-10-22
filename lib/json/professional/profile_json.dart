import 'dart:convert';

import 'package:flutter/services.dart';

import '../common/auth_json.dart';

const String _kConsultingLabel = 'Consulting (includes Board roles)';

/// Static profile data, loaded from `assets/json/profile.json` (the Flutter
/// side of the profile lists in web `json/json_data/auth`).
class ProfileJson {
  const ProfileJson._(this._data);

  static Future<ProfileJson> load() async {
    final raw = await rootBundle.loadString('assets/json/profile.json');
    return ProfileJson._(jsonDecode(raw) as Map<String, dynamic>);
  }

  final Map<String, dynamic> _data;

  List<String> _strings(String key) => List<String>.from(_data[key] as List);

  List<String> get skills => _strings('skills_list');
  List<String> get skillLevels => _strings('skills_level_list');
  List<String> get languages => _strings('languages_list');
  List<String> get languageLevels => _strings('languages_level_list');

  /// Registration job-type label -> the value the profile endpoints store.
  Map<String, String> get jobTypeMapping =>
      Map<String, String>.from(_data['mapping_job_type'] as Map);

  /// Options whose label contains one of the comma-separated tokens in [stored],
  /// the way the web profile preselects its multi-selects.
  List<Option> pickByTokens(List<Option> options, String stored) {
    final tokens = stored
        .split(',')
        .map((t) => t.trim().toLowerCase())
        .where((t) => t.isNotEmpty)
        .toList();
    return options
        .where((o) => tokens.any(o.label.toLowerCase().contains))
        .toList();
  }

  /// Job-type options for a stored value such as "Full-time,Advisory".
  List<Option> pickJobTypes(List<Option> options, String stored) {
    final mapping = jobTypeMapping;
    final labels = <String>{};
    for (final token
        in stored.split(',').map((t) => t.trim()).where((t) => t.isNotEmpty)) {
      if (token.toLowerCase() == _kConsultingLabel.toLowerCase() ||
          token == 'Board Roles and Consulting') {
        labels.add(_kConsultingLabel);
        continue;
      }
      for (final entry in mapping.entries) {
        if (entry.key == token || entry.value == token) labels.add(entry.key);
      }
    }
    return options
        .where(
          (o) => labels.any((l) => l.toLowerCase() == o.label.toLowerCase()),
        )
        .toList();
  }

  /// The comma-separated value the profile update expects for job types.
  String jobTypePayload(List<Option> selected) {
    final mapping = jobTypeMapping;
    return selected
        .map((o) => mapping[o.label] ?? '')
        .where((v) => v.isNotEmpty)
        .join(',');
  }
}
