import 'package:flutter/material.dart';

import '../../../config/app_config.dart';
import '../../../models/employer/employer_checkout_handoff.dart';
import '../../../models/employer/payment_args.dart';
import '../../../utils/toast.dart';
import '../employer_routes.dart';

const String _kMissingLink = 'The payment link could not be created. Please try again.';
const String _kNotConfigured = 'Payment gateway is not configured.';

/// Continues a created checkout session in the in-app payment page: Stripe
/// and Express orders open the hosted `url`, a Razorpay subscription opens
/// Razorpay's checkout (needs `RAZORPAY_KEY_ID`, like the web's env key).
Future<void> openEmployerPayment(
  BuildContext context, {
  required EmployerCheckoutHandoff handoff,
  required PaymentSummaryInfo summary,
  required String email,
  required String userRole,
}) async {
  if (!handoff.hasUrl && !handoff.needsRazorpay) return showToast(context, _kMissingLink);
  if (!handoff.hasUrl && AppConfig.razorpayKeyId.isEmpty) return showToast(context, _kNotConfigured);
  final args = PaymentWebArgs(
    url: handoff.url,
    razorpaySubscriptionId: handoff.razorpaySubscriptionId,
    email: email,
    userRole: userRole,
    summary: summary,
  );
  await Navigator.pushNamed(context, EmployerRoutes.paymentWebView, arguments: args);
}
