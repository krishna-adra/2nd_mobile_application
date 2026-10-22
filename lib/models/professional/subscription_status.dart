const String _india = 'India';
const String _yes = 'Y';
final RegExp _livePayment = RegExp(
  'active|trialing|cancelled|canceled',
  caseSensitive: false,
);
final RegExp _inactivePayment = RegExp(
  'expired|unpaid|beta|trial_expired',
  caseSensitive: false,
);

/// The user's plan state from `/get_checkout_status`.
class SubscriptionStatus {
  const SubscriptionStatus({
    this.country = '',
    this.email = '',
    this.plan = '',
    this.paymentStatus = '',
    this.remainingDays = 0,
    this.isCancelled = false,
    this.isTrialStarted = false,
  });

  factory SubscriptionStatus.fromJson(Map<String, dynamic> json) =>
      SubscriptionStatus(
        country: (json['country'] ?? '') as String,
        email: (json['email_id'] ?? '') as String,
        plan: (json['product_plan'] ?? '') as String,
        paymentStatus: (json['payment_status'] ?? '') as String,
        remainingDays: (json['remaining_days'] as num?)?.toInt() ?? 0,
        isCancelled: json['is_cancelled'] == _yes,
        isTrialStarted: json['is_trial_started'] == _yes,
      );

  final String country;
  final String email;
  final String plan;
  final String paymentStatus;
  final int remainingDays;
  final bool isCancelled;
  final bool isTrialStarted;

  /// The same status with the country of the account summary (the web's
  /// `user_details.country`); an empty [value] keeps the current one.
  SubscriptionStatus withCountry(String value) => value.isEmpty
      ? this
      : SubscriptionStatus(
          country: value,
          email: email,
          plan: plan,
          paymentStatus: paymentStatus,
          remainingDays: remainingDays,
          isCancelled: isCancelled,
          isTrialStarted: isTrialStarted,
        );

  /// Indian users are charged in INR through Razorpay, others in USD through Stripe.
  bool get isIndian => country == _india;

  String get gateway => isIndian ? 'razorpay' : 'stripe';

  bool get isExpired => _inactivePayment.hasMatch(paymentStatus);

  /// Whether [planTitle] is the plan the user is currently on and it is
  /// still running (web: `active_card`).
  bool isCurrentPlan(String planTitle, {String? categoryOverride}) {
    final current = (categoryOverride == null || categoryOverride.isEmpty)
        ? plan
        : categoryOverride;
    return current.toLowerCase() == planTitle.toLowerCase() &&
        _livePayment.hasMatch(paymentStatus) &&
        remainingDays > 0;
  }
}
