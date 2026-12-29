import 'package:flutter/widgets.dart';

import '../../../models/employer/payment_args.dart';
import '../employer_routes.dart';
import 'employer_checkout_screen.dart';
import 'employer_pricing_screen.dart';
import 'free_plan_success_screen.dart';
import 'payment_failure_screen.dart';
import 'payment_success_screen.dart';
import 'payment_webview_screen.dart';

/// Routes owned by Employer Pricing (plans, checkout and subscription).
/// The checkout takes the plan name (`String`) as its argument. The registry
/// in `employer_route_registry.dart` already calls this function.
Widget? buildEmployerPricingRoute(RouteSettings settings) =>
    switch (settings.name) {
      EmployerRoutes.pricing => const EmployerPricingScreen(),
      EmployerRoutes.checkout => EmployerCheckoutScreen(
        plan: settings.arguments as String? ?? '',
      ),
      EmployerRoutes.paymentWebView => _withArgs<PaymentWebArgs>(
        settings,
        (args) => PaymentWebViewScreen(args: args),
      ),
      EmployerRoutes.paymentSuccess => _withArgs<PaymentResultArgs>(
        settings,
        (args) => PaymentSuccessScreen(args: args),
      ),
      EmployerRoutes.paymentFailure => _withArgs<PaymentResultArgs>(
        settings,
        (args) => PaymentFailureScreen(args: args),
      ),
      EmployerRoutes.freePlanSuccess => FreePlanSuccessScreen(
        email: settings.arguments as String? ?? '',
      ),
      _ => null,
    };

/// The screen for typed route arguments, or the pricing page when a payment
/// route is opened without them (for example after the app was restarted).
Widget _withArgs<T>(RouteSettings settings, Widget Function(T args) build) {
  final args = settings.arguments;
  return args is T ? build(args) : const EmployerPricingScreen();
}
