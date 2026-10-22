const String _rupee = '₹';
const String _dollar = r'$';

/// Price of a learning listing in both currencies. Indian users pay in INR
/// through Razorpay, everyone else in USD through Stripe (web: `PriceDisplay`).
class ListingPricing {
  const ListingPricing({
    this.isFree = false,
    this.inrBase = 0,
    this.inrDiscountPct = 0,
    this.inrFinal = 0,
    this.usdBase = 0,
    this.usdDiscountPct = 0,
    this.usdFinal = 0,
  });

  factory ListingPricing.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const ListingPricing();
    return ListingPricing(
      isFree: json['is_free'] == true,
      inrBase: _amount(json['inr_base']),
      inrDiscountPct: _amount(json['inr_discount_pct']),
      inrFinal: _amount(json['inr_final']),
      usdBase: _amount(json['usd_base']),
      usdDiscountPct: _amount(json['usd_discount_pct']),
      usdFinal: _amount(json['usd_final']),
    );
  }

  /// Pricing of an external (Luma) event, which carries flat amounts.
  factory ListingPricing.external({
    required bool isFree,
    required dynamic inr,
    required dynamic usd,
  }) => ListingPricing(
    isFree: isFree,
    inrBase: _amount(inr),
    inrFinal: _amount(inr),
    usdBase: _amount(usd),
    usdFinal: _amount(usd),
  );

  final bool isFree;
  final num inrBase;
  final num inrDiscountPct;
  final num inrFinal;
  final num usdBase;
  final num usdDiscountPct;
  final num usdFinal;

  num finalAmount({required bool isIndian}) => isIndian ? inrFinal : usdFinal;

  num _baseAmount(bool isIndian) => isIndian ? inrBase : usdBase;

  num _discountPct(bool isIndian) => isIndian ? inrDiscountPct : usdDiscountPct;

  /// "Free", "₹2,000" or "$25".
  String label({required bool isIndian}) =>
      isFree ? 'Free' : _money(finalAmount(isIndian: isIndian), isIndian);

  /// Struck-through original price when a discount applies, else null.
  String? originalLabel({required bool isIndian}) =>
      !isFree && _discountPct(isIndian) > 0
      ? _money(_baseAmount(isIndian), isIndian)
      : null;

  /// "20% off" when a discount applies, else null.
  String? discountLabel({required bool isIndian}) {
    final pct = _discountPct(isIndian);
    return !isFree && pct > 0 ? '${pct.round()}% off' : null;
  }

  static String _money(num value, bool isIndian) {
    final digits = value == value.roundToDouble()
        ? value.round().toString()
        : value.toStringAsFixed(2);
    final grouped = digits.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => ',',
    );
    return '${isIndian ? _rupee : _dollar}$grouped';
  }

  static num _amount(dynamic raw) {
    if (raw is num) return raw;
    return num.tryParse('$raw') ?? 0;
  }
}
