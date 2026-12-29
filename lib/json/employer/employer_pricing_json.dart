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
  final String gstNote;

  /// Checkout numbers per lower-case plan name (web: `plan_data`).
  final Map<String, dynamic> planData;
  final Map<String, String> assistPrice;
  final Map<String, String> assistLimit;

  List<String> get planTitles => [for (final p in plans) p.title];

  /// The plans an account can see: the Free plan is for India only (web:
  /// `is_indian_user || item.title !== "Free"`).
  EmployerPricingJson visibleFor(EmployerCurrency currency) =>
      EmployerPricingJson(
        plans: [
          for (final p in plans)
            if (!p.isIndiaOnly || currency == EmployerCurrency.inr) p,
        ],
        popularPlan: popularPlan,
        gstNote: gstNote,
        planData: planData,
        assistPrice: assistPrice,
        assistLimit: assistLimit,
      );

  /// Plan with its `{assist_price}` and `{assist_limit}` texts filled in for [currency].
  /// [fromFree] shows the price of an employer coming from the Free plan.
  EmployerPricingPlan? planFor(
    String title,
    EmployerCurrency currency, {
    bool fromFree = false,
  }) {
    final plan = plans
        .where((p) => p.title.toLowerCase() == title.toLowerCase())
        .firstOrNull;
    if (plan == null) return null;
    final tokens = {
      'assist_price': assistPrice[currency.key] ?? '',
      'assist_limit': assistLimit[currency.key] ?? '',
    };
    final resolved = plan.withFeatures([
      for (final f in plan.features) f.resolved(tokens),
    ]);
    return fromFree ? resolved.forFreeUser() : resolved;
  }

  /// Checkout numbers of the plan called [title], or null for an unknown plan.
  ///
  /// [fromFree] applies the Free to Express base price (web: 40000 INR).
  EmployerPlanRules? rulesFor(
    String title,
    EmployerCurrency currency, {
    bool fromFree = false,
  }) {
    final data = planData[title.toLowerCase()];
    if (data is! Map<String, dynamic>) return null;
    final rules = EmployerPlanRules.fromJson(data, currency);
    return fromFree && title.toLowerCase() == 'express'
        ? rules.forFreeUpgrade(currency)
        : rules;
  }

  /// The "assisted search costs ..." sentence under the plans.
  String assistedNote(EmployerCurrency currency) =>
      'Assisted search is ${assistPrice[currency.key] ?? ''} per job${assistLimit[currency.key] ?? ''}.';
}
