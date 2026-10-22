/// One bullet of a pricing plan (web: `pricing_card_content[].features`).
class PlanFeature {
  const PlanFeature({required this.name, this.description = ''});

  factory PlanFeature.fromJson(Map<String, dynamic> json) => PlanFeature(
    name: (json['name'] ?? '') as String,
    description: (json['description'] ?? '') as String,
  );

  final String name;
  final String description;
}
