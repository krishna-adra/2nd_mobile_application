import 'employer_currency.dart';

num _read(Object? map, EmployerCurrency currency) =>
    ((map as Map?)?[currency.key] as num?) ?? 0;

/// Numbers that drive the checkout total of one plan (web: `plan_data`).
class EmployerPlanRules {
  const EmployerPlanRules({
    required this.baseAmount,
    required this.assistedPrice,
    required this.assistedMin,
    required this.assistedMax,
    required this.gstPercentage,
    required this.isDurationEligible,
    required this.minYears,
    required this.maxYears,
    required this.discountPercent,
  });

  factory EmployerPlanRules.fromJson(
    Map<String, dynamic> json,
    EmployerCurrency currency,
  ) {
    final assisted = json['assisted'] as Map<String, dynamic>? ?? const {};
    final duration = json['duration'] as Map<String, dynamic>? ?? const {};
    return EmployerPlanRules(
      baseAmount: _read(json['base_amount'], currency),
      assistedPrice: _read(assisted['price'], currency),
      assistedMin: _read(assisted['min'], currency).toInt(),
      assistedMax: _read(assisted['max'], currency).toInt(),
      gstPercentage: currency.hasGst
          ? (json['gst_percentage'] as num? ?? 0)
          : 0,
      isDurationEligible: duration['is_eligible'] == true,
      minYears: (duration['min_count'] as num? ?? 1).toInt(),
      maxYears: (duration['max_count'] as num? ?? 1).toInt(),
      discountPercent: _read(duration['discount'], currency),
    );
  }

  /// Base price in rupees when an employer on the Free plan buys Express
  /// (web: `FREE_TO_EXPRESS_BASE_AMOUNT`).
  static const num freeToExpressBase = 40000;

  /// These rules with the Free to Express base price; dollar accounts cannot
  /// hold the Free plan, so they keep their own price.
  EmployerPlanRules forFreeUpgrade(EmployerCurrency currency) =>
      currency == EmployerCurrency.inr
      ? EmployerPlanRules(
          baseAmount: freeToExpressBase,
          assistedPrice: assistedPrice,
          assistedMin: assistedMin,
          assistedMax: assistedMax,
          gstPercentage: gstPercentage,
          isDurationEligible: isDurationEligible,
          minYears: minYears,
          maxYears: maxYears,
          discountPercent: discountPercent,
        )
      : this;

  final num baseAmount;
  final num assistedPrice;
  final int assistedMin;
  final int assistedMax;
  final num gstPercentage;

  /// Only subscriptions can be bought for more than one year.
  final bool isDurationEligible;
  final int minYears;
  final int maxYears;

  /// Discount on the plan amount when more than one year is bought.
  final num discountPercent;
}
