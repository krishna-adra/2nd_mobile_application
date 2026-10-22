import 'dart:convert';

import 'package:flutter/services.dart';

import '../../models/employer/employer_currency.dart';
import '../../models/employer/employer_plan_rules.dart';
import '../../models/employer/employer_pricing_plan.dart';

/// Static plan data of the employer pricing and checkout pages, loaded from
/// `assets/json/employer/pricing.json` (web: `pricing_detail` and `plan_data`).
class EmployerPricingJson {
  const EmployerPricingJson({
    required this.plans,
    required this.popularPlan,
    required this.yearEndOffer,
    required this.gstNote,
    required this.planData,
    required this.assistPrice,
    required this.assistLimit,
  });

  factory EmployerPricingJson.fromJson(Map<String, dynamic> json) =>
      EmployerPricingJson(
        plans: [
          for (final p
              in (json['plans'] as List).whereType<Map<String, dynamic>>())
            EmployerPricingPlan.fromJson(p),
        ],
        popularPlan: (json['popular_plan'] ?? '') as String,
        yearEndOffer: (json['year_end_offer'] ?? '') as String,
        gstNote: (json['gst_note'] ?? '') as String,
        planData: json['plan_data'] as Map<String, dynamic>? ?? const {},
        assistPrice: _strings(json['assist_price']),
        assistLimit: _strings(json['assist_limit']),
      );

  static Future<EmployerPricingJson> load() async {
    final raw = await rootBundle.loadString(
      'assets/json/employer/pricing.json',
    );
    return EmployerPricingJson.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
  }

  static Map<String, String> _strings(Object? raw) => {
    for (final e in (raw as Map? ?? const {}).entries) '${e.key}': '${e.value}',
  };

  final List<EmployerPricingPlan> plans;
  final String popularPlan;
  final String yearEndOffer;
  final String gstNote;

  /// Checkout numbers per lower-case plan name (web: `plan_data`).
  final Map<String, dynamic> planData;
  final Map<String, String> assistPrice;
  final Map<String, String> assistLimit;

  List<String> get planTitles => [for (final p in plans) p.title];

  /// Plan with its `{assist_price}` and `{assist_limit}` texts filled in for [currency].
  EmployerPricingPlan? planFor(String title, EmployerCurrency currency) {
    final plan = plans
        .where((p) => p.title.toLowerCase() == title.toLowerCase())
        .firstOrNull;
    if (plan == null) return null;
    final tokens = {
      'assist_price': assistPrice[currency.key] ?? '',
      'assist_limit': assistLimit[currency.key] ?? '',
    };
    return plan.withFeatures([
      for (final f in plan.features) f.resolved(tokens),
    ]);
  }

  /// Checkout numbers of the plan called [title], or null for an unknown plan.
  EmployerPlanRules? rulesFor(String title, EmployerCurrency currency) {
    final data = planData[title.toLowerCase()];
    return data is Map<String, dynamic>
        ? EmployerPlanRules.fromJson(data, currency)
        : null;
  }

  /// The "assisted search costs ..." sentence under the plans.
  String assistedNote(EmployerCurrency currency) =>
      'Assisted search is ${assistPrice[currency.key] ?? ''} per job${assistLimit[currency.key] ?? ''}.';
}
