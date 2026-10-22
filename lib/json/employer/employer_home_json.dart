import 'dart:convert';

import 'package:flutter/services.dart';

import '../../models/common/json_read.dart';

/// A choice in a sort or status list: [value] is what the code and the
/// backend use, [label] what the sheet shows, [description] the line under it.
class HomeChoice {
  const HomeChoice({
    required this.value,
    required this.label,
    this.description = '',
  });

  factory HomeChoice.fromJson(Map<String, dynamic> json) => HomeChoice(
    value: readString(json, 'value'),
    label: readString(json, 'label'),
    description: readString(json, 'description'),
  );

  final String value;
  final String label;
  final String description;
}

/// Static data of the employer Home tab, loaded from
/// `assets/json/employer/home.json` (web: `employer_json.home_sort_by_options`,
/// `job_status` and `employer_home_card_footer_dropdown_options`).
class EmployerHomeJson {
  const EmployerHomeJson._({
    required this.sortOptions,
    required this.statusOptions,
  });

  static Future<EmployerHomeJson> load() async {
    final raw = await rootBundle.loadString('assets/json/employer/home.json');
    return EmployerHomeJson.fromMap(jsonDecode(raw) as Map<String, dynamic>);
  }

  /// Builds the data from an already decoded map (tests).
  factory EmployerHomeJson.fromMap(Map<String, dynamic> data) =>
      EmployerHomeJson._(
        sortOptions: readList(data['sort_options'])
            .map(HomeChoice.fromJson)
            .toList(),
        statusOptions: readList(data['status_options'])
            .map(HomeChoice.fromJson)
            .toList(),
      );

  final List<HomeChoice> sortOptions;
  final List<HomeChoice> statusOptions;

  /// Label for a backend status value, or the value itself when unknown.
  String statusLabel(String value) => statusOptions
      .firstWhere(
        (o) => o.value == value,
        orElse: () => HomeChoice(value: value, label: value),
      )
      .label;
}
