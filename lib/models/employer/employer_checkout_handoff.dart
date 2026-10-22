import '../common/json_read.dart';

/// How a created checkout session continues. Stripe and Express orders finish
/// on a hosted page ([url]); a Razorpay subscription needs Razorpay's own
/// checkout ([razorpaySubscriptionId]), which this app cannot open yet.
class EmployerCheckoutHandoff {
  const EmployerCheckoutHandoff({
    this.url = '',
    this.razorpaySubscriptionId = '',
  });

  /// [usesRazorpayCheckout] mirrors the web: Razorpay subscriptions of paid
  /// plans use the subscription id, everything else the hosted url.
  factory EmployerCheckoutHandoff.fromJson(
    Map<String, dynamic> json, {
    required bool usesRazorpayCheckout,
  }) => usesRazorpayCheckout
      ? EmployerCheckoutHandoff(razorpaySubscriptionId: readString(json, 'id'))
      : EmployerCheckoutHandoff(url: readString(json, 'url'));

  final String url;
  final String razorpaySubscriptionId;

  bool get hasUrl => url.isNotEmpty;

  bool get needsRazorpay => razorpaySubscriptionId.isNotEmpty;
}
