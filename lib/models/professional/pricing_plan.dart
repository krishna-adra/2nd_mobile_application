import 'plan_feature.dart';

/// A subscription tier shown on the pricing screen.
class PricingPlan {
  const PricingPlan({
    required this.title,
    required this.features,
    this.isPopular = false,
  });

  factory PricingPlan.fromJson(Map<String, dynamic> json) => PricingPlan(
    title: (json['title'] ?? '') as String,
    isPopular: json['is_popular'] == true,
    features: (json['features'] as List? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(PlanFeature.fromJson)
        .toList(),
  );

  final String title;
  final List<PlanFeature> features;
  final bool isPopular;
}
