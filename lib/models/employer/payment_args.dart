import 'payment_return.dart';

/// What the result screens list under "Payment summary".
class PaymentSummaryInfo {
  const PaymentSummaryInfo({
    this.plan = '',
    this.amount = '',
    this.billingPeriod = '',
    this.gateway = '',
  });

  final String plan;
  final String amount;
  final String billingPeriod;

  /// `stripe` or `razorpay`, as the app sent it to the backend.
  final String gateway;

  String get providerLabel => switch (gateway) {
    'razorpay' => 'Razorpay',
    'stripe' => 'Stripe',
    _ => '',
  };
}

/// Argument of the payment WebView route: the hosted page to open ([url]) or,
/// for a Razorpay subscription, its id ([razorpaySubscriptionId]).
class PaymentWebArgs {
  const PaymentWebArgs({
    required this.email,
    required this.userRole,
    required this.summary,
    this.url = '',
    this.razorpaySubscriptionId = '',
  });

  final String url;
  final String razorpaySubscriptionId;
  final String email;
  final String userRole;
  final PaymentSummaryInfo summary;

  bool get usesRazorpayCheckout =>
      url.isEmpty && razorpaySubscriptionId.isNotEmpty;
}

/// Argument of the payment success and failure routes.
class PaymentResultArgs {
  const PaymentResultArgs({
    required this.paymentReturn,
    this.summary = const PaymentSummaryInfo(),
    this.email = '',
  });

  final PaymentReturn paymentReturn;
  final PaymentSummaryInfo summary;

  /// The signed-in employer's email; the web uses it as `user_id`.
  final String email;

  String get userId =>
      paymentReturn.userId.isEmpty ? email : paymentReturn.userId;
}
