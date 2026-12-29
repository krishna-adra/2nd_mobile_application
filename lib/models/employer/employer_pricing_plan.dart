import 'employer_currency.dart';

/// One bullet of a plan card: a headline and an optional grey note.
class EmployerPlanFeature {
  const EmployerPlanFeature({required this.title, this.note = ''});

  factory EmployerPlanFeature.fromJson(Map<String, dynamic> json) =>
      EmployerPlanFeature(
        title: (json['title'] ?? '') as String,
        note: (json['note'] ?? '') as String,
      );

  final String title;
  final String note;

  EmployerPlanFeature resolved(Map<String, String> tokens) =>
      EmployerPlanFeature(
        title: _fill(title, tokens),
        note: _fill(note, tokens),
      );
}

String _fill(String text, Map<String, String> tokens) => tokens.entries.fold(
  text,
  (value, token) => value.replaceAll('{${token.key}}', token.value),
);

Map<String, String> _byCurrency(Object? raw) => {
  for (final e in (raw as Map? ?? const {}).entries) '${e.key}': '${e.value}',
};

/// A plan as shown on the pricing page (web: `pricing_detail`), with prices
/// for both currencies.
class EmployerPricingPlan {
  const EmployerPricingPlan({
    required this.title,
    required this.iconKey,
    required this.billing,
    required this.summary,
    required this.features,
    required this.prices,
    required this.units,
    this.tagline = '',
    this.band = '',
    this.isIndiaOnly = false,
    this.fromFreePrices = const {},
  });

  factory EmployerPricingPlan.fromJson(Map<String, dynamic> json) =>
      EmployerPricingPlan(
        title: (json['title'] ?? '') as String,
        iconKey: (json['icon'] ?? '') as String,
        tagline: (json['tagline'] ?? '') as String,
        band: (json['band'] ?? '') as String,
        billing: (json['billing'] ?? '') as String,
        summary: (json['summary'] ?? '') as String,
        isIndiaOnly: json['india_only'] == true,
        fromFreePrices: _byCurrency(json['price_from_free']),
        prices: _byCurrency(json['price']),
        units: _byCurrency(json['unit']),
        features: [
          for (final f
              in (json['features'] as List? ?? const [])
                  .whereType<Map<String, dynamic>>())
            EmployerPlanFeature.fromJson(f),
        ],
      );

  final String title;

  /// Name of the icon in the pricing widgets (`bolt`, `workspace`, `diamond`).
  final String iconKey;
  final String tagline;

  /// Text of the orange band on top of the card; empty for no band.
  final String band;
  final String billing;

  /// One line for the compact row shown when the plan is not selected.
  final String summary;

  /// True for a plan sold in India only (web: Free).
  final bool isIndiaOnly;

  /// Price text per currency key for an employer coming from the Free plan.
  final Map<String, String> fromFreePrices;
  final List<EmployerPlanFeature> features;

  /// Price text per currency key (`inr`, `usd`).
  final Map<String, String> prices;

  /// Suffix text per currency key.
  final Map<String, String> units;

  String priceFor(EmployerCurrency currency) => prices[currency.key] ?? '';

  /// Suffix after the price, e.g. "* / year" (the asterisk marks "plus GST").
  String unitFor(EmployerCurrency currency) => units[currency.key] ?? '';

  bool get isOneTime => title.toLowerCase() == 'express';

  EmployerPricingPlan withFeatures(List<EmployerPlanFeature> next) =>
      EmployerPricingPlan(
        title: title,
        iconKey: iconKey,
        billing: billing,
        summary: summary,
        features: next,
        prices: prices,
        units: units,
        tagline: tagline,
        band: band,
        isIndiaOnly: isIndiaOnly,
        fromFreePrices: fromFreePrices,
      );

  /// The plan with the price an employer on the Free plan pays (web: Express
  /// costs ₹40,000 after Free); unchanged when it has no such price.
  EmployerPricingPlan forFreeUser() => fromFreePrices.isEmpty
      ? this
      : EmployerPricingPlan(
          title: title,
          iconKey: iconKey,
          billing: billing,
          summary: summary,
          features: features,
          prices: {...prices, ...fromFreePrices},
          units: units,
          tagline: tagline,
          band: band,
          isIndiaOnly: isIndiaOnly,
          fromFreePrices: fromFreePrices,
        );

  bool get isFree => title.toLowerCase() == 'free';
}
