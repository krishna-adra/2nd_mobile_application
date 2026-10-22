import 'dart:convert';

import 'package:flutter/services.dart';

import '../common/auth_json.dart';

/// A country in the pool filter; [code] is the ISO alpha-2 used to restrict
/// city search (empty for "All").
class PoolCountry {
  const PoolCountry(this.label, this.code);

  final String label;
  final String code;
}

/// An access level a hiring-team member can have (web `employer_details_access`).
class EmployerAccess {
  const EmployerAccess({
    required this.label,
    required this.apiValue,
    required this.description,
  });

  final String label;

  /// Value the backend stores: `employer_sub_admin` or `recruiter`.
  final String apiValue;
  final String description;
}

/// A phone country code, without the plus sign.
class DialCode {
  const DialCode(this.country, this.code);

  final String country;
  final String code;
}

/// Static data of the employer Pool and Profile tabs, loaded from
/// `assets/json/employer/pool_profile.json` (the Flutter side of the lists in
/// web `json/json_data/auth` and `employer`).
class PoolProfileJson {
  const PoolProfileJson._(this._data);

  static Future<PoolProfileJson> load() async {
    final raw = await rootBundle.loadString(
      'assets/json/employer/pool_profile.json',
    );
    return PoolProfileJson._(jsonDecode(raw) as Map<String, dynamic>);
  }

  /// For tests: wraps already decoded data.
  PoolProfileJson.fromMap(this._data);

  final Map<String, dynamic> _data;

  List<Map<String, dynamic>> _maps(String key) =>
      (_data[key] as List).cast<Map<String, dynamic>>();

  List<PoolCountry> get countries => [
    for (final c in _maps('pool_countries'))
      PoolCountry(c['label'] as String, c['code'] as String),
  ];

  List<Option> get experienceOptions => [
    for (final o in _maps('pool_filter_experience')) Option.fromJson(o),
  ];

  List<Option> get organizationTypes => [
    for (final o in _maps('organization_type')) Option.fromJson(o),
  ];

  List<EmployerAccess> get accessTypes => [
    for (final a in _maps('employer_access'))
      EmployerAccess(
        label: a['label'] as String,
        apiValue: a['api_value'] as String,
        description: a['description'] as String,
      ),
  ];

  List<DialCode> get dialCodes => [
    for (final d in _maps('dial_codes'))
      DialCode(d['country'] as String, d['code'] as String),
  ];
}
