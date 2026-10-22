import 'dart:convert';

import '../../config/app_config.dart';

/// Ids in [raw]; anything that is not a JSON list of integers gives none
/// (web: `parseAllowedUsers`).
List<int> parseAllowedUserIds(String raw) {
  try {
    final ids = jsonDecode(raw.isEmpty ? '[]' : raw);
    if (ids is! List) return const [];
    return [for (final id in ids) ?int.tryParse('$id')];
  } on FormatException {
    return const [];
  }
}

/// Whether [userId] sees the about-company box on the basics step.
bool canEditAboutCompany(
  int? userId, {
  String? raw,
}) =>
    userId != null &&
    parseAllowedUserIds(raw ?? AppConfig.aboutCompanyAllowedUsers).contains(userId);
