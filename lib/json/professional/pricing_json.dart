import 'dart:convert';

import 'package:flutter/services.dart';

import '../../models/professional/pricing_plan.dart';

/// Static plan data from `assets/json/pricing.json` (the Flutter side of
/// `pricing_card_content` in the web's professional json).
class PricingJson {
  const PricingJson._(this.plans, {required this.isCheckoutOpen});

  static Future<PricingJson> load() async {
    final raw = jsonDecode(
      await rootBundle.loadString('assets/json/pricing.json'),
    ) as Map<String, dynamic>;
    return PricingJson._(
      (raw['plans'] as List)
          .map((e) => PricingPlan.fromJson(e as Map<String, dynamic>))
          .toList(),
      isCheckoutOpen: raw['checkout_open'] == true,
    );
  }

  final List<PricingPlan> plans;

  /// The web hard-codes "Coming Soon" for professionals; flip this flag in the
  /// json once plans open and the Subscribe flow takes over.
  final bool isCheckoutOpen;
}
