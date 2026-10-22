import 'dart:convert';

import 'package:flutter/services.dart';

/// One choice in a select box, as in the web app's `{ value, label }` lists.
class Option {
  const Option(this.value, this.label);

  factory Option.fromJson(Map<String, dynamic> json) =>
      Option((json['value'] as num).toInt(), json['label'] as String);

  final int value;
  final String label;
}

/// Static auth data, loaded from `assets/json/auth.json` (the Flutter side of
/// `json/json_data/auth`).
class AuthJson {
  const AuthJson._(this._data);

  static Future<AuthJson> load() async {
    final raw = await rootBundle.loadString('assets/json/auth.json');
    return AuthJson._(jsonDecode(raw) as Map<String, dynamic>);
  }

  final Map<String, dynamic> _data;

  List<Option> _options(String key) => (_data[key] as List)
      .map((e) => Option.fromJson(e as Map<String, dynamic>))
      .toList();

  List<Option> get jobTypes => _options('register_job_type');
  List<Option> get locationPreferences => _options('location_preference');
  List<Option> get willingToRelocate => _options('willing_to_relocate');
  List<Option> get referralCodes => _options('referral_code');

  /// Job type label to the backend's value (web: `mapping_job_type`).
  Map<String, String> get jobTypeMapping =>
      Map<String, String>.from(_data['mapping_job_type'] as Map);

  List<Option> get genders => _options('gender');
  List<Option> get functionalSpecializations =>
      _options('functional_specialization');
  List<Option> get sectors => _options('sectors');
  List<Option> get industries => _options('industry_sector');

  /// Signup steps in order; the backend's `Registration_status` is one of these.
  List<String> get professionalSteps =>
      List<String>.from(_data['professional_registration_steps'] as List);

  List<({String title, String content})> get successTips =>
      (_data['professional_signup_success'] as List)
          .map(
            (e) =>
                (title: e['title'] as String, content: e['content'] as String),
          )
          .toList();
}
