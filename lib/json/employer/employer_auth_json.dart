import 'dart:convert';

import 'package:flutter/services.dart';

import '../../models/employer/country_dial_code.dart';
import '../common/auth_json.dart';

/// Static data of the employer signup, loaded from
/// `assets/json/employer/auth.json` and `country_codes.json` (web:
/// `employer_industry_sector`, `organization_type` and `employer_signup_success`).
class EmployerAuthJson {
  const EmployerAuthJson({
    required this.industries,
    required this.organizationTypes,
    required this.tips,
    required this.countryCodes,
  });

  factory EmployerAuthJson.fromJson(
    Map<String, dynamic> data,
    List<dynamic> countries,
  ) => EmployerAuthJson(
    industries: _options(data['industries']),
    organizationTypes: _options(data['organization_types']),
    tips: [
      for (final e
          in (data['success_tips'] as List).whereType<Map<String, dynamic>>())
        (title: e['title'] as String, content: e['content'] as String),
    ],
    countryCodes: [
      for (final e in countries.whereType<Map<String, dynamic>>())
        CountryDialCode.fromJson(e),
    ],
  );

  static Future<EmployerAuthJson> load() async {
    final data = jsonDecode(
      await rootBundle.loadString('assets/json/employer/auth.json'),
    ) as Map<String, dynamic>;
    final codes = jsonDecode(
      await rootBundle.loadString('assets/json/employer/country_codes.json'),
    ) as List;
    return EmployerAuthJson.fromJson(data, codes);
  }

  static List<Option> _options(Object? raw) => (raw as List)
      .map((e) => Option.fromJson(e as Map<String, dynamic>))
      .toList();

  final List<Option> industries;
  final List<Option> organizationTypes;
  final List<({String title, String content})> tips;
  final List<CountryDialCode> countryCodes;
}
