import 'dart:convert';

import 'package:flutter/services.dart';

import '../../models/professional/learn_section.dart';

/// Static Learn and Community copy from `assets/json/learn.json`.
class LearnJson {
  const LearnJson._(this.sections, this.communityHighlights);

  static Future<LearnJson> load() async {
    final raw = jsonDecode(
      await rootBundle.loadString('assets/json/learn.json'),
    ) as Map<String, dynamic>;
    List<LearnSection> read(String key) => (raw[key] as List)
        .map((e) => LearnSection.fromJson(e as Map<String, dynamic>))
        .toList();
    return LearnJson._(read('sections'), read('community_highlights'));
  }

  final List<LearnSection> sections;
  final List<LearnSection> communityHighlights;
}
