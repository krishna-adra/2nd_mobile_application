import 'dart:convert';

import 'package:flutter/services.dart';

import '../professional/tour_json.dart';

/// Employer tour steps from `assets/json/employer/tour.json` (web:
/// `employer_json.home_joy_ride_steps` and `pool_joy_ride_steps`), sorted by
/// `order`. Empty until loaded, which keeps a tour from starting early.
class EmployerTourJson {
  const EmployerTourJson({this.home = const [], this.pool = const []});

  factory EmployerTourJson.fromJson(Map<String, dynamic> json) =>
      EmployerTourJson(
        home: TourStep.listFrom(json['home']),
        pool: TourStep.listFrom(json['pool']),
      );

  static const EmployerTourJson empty = EmployerTourJson();

  static Future<EmployerTourJson> load() async {
    final raw = jsonDecode(
      await rootBundle.loadString('assets/json/employer/tour.json'),
    ) as Map<String, dynamic>;
    return EmployerTourJson.fromJson(raw);
  }

  final List<TourStep> home;
  final List<TourStep> pool;
}
