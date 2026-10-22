import 'dart:convert';

import 'package:flutter/services.dart';

/// Id of a step with no widget to highlight; the card is centred (web: `body`).
const String kTourBodyTarget = 'body';

/// One step of a guided tour (web: `*_joy_ride_steps` entries).
class TourStep {
  const TourStep({
    required this.order,
    required this.target,
    required this.title,
    required this.content,
  });

  factory TourStep.fromJson(Map<String, dynamic> json) => TourStep(
    order: (json['order'] as num?)?.toInt() ?? 0,
    target: (json['target'] as String?) ?? kTourBodyTarget,
    title: ((json['title'] as String?) ?? '').trim(),
    content: ((json['content'] as String?) ?? '').trim(),
  );

  /// Steps from a JSON list, sorted by `order`; anything else gives none.
  static List<TourStep> listFrom(Object? raw) {
    final steps = [
      for (final e in raw is List ? raw : const [])
        TourStep.fromJson(e as Map<String, dynamic>),
    ];
    return steps..sort((a, b) => a.order.compareTo(b.order));
  }

  final int order;

  /// A `TourKeys` id, or [kTourBodyTarget].
  final String target;
  final String title;
  final String content;
}

/// Professional tour steps from `assets/json/tour.json`, sorted by `order`.
/// The employer's are in `EmployerTourJson`.
class TourJson {
  const TourJson({required this.home, required this.profile});

  factory TourJson.fromJson(Map<String, dynamic> json) => TourJson(
    home: TourStep.listFrom(json['home']),
    profile: TourStep.listFrom(json['profile']),
  );

  static Future<TourJson> load() async {
    final raw = jsonDecode(
      await rootBundle.loadString('assets/json/tour.json'),
    ) as Map<String, dynamic>;
    return TourJson.fromJson(raw);
  }

  final List<TourStep> home;
  final List<TourStep> profile;
}
