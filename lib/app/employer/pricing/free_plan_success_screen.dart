import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../components/common/buttons/accent_button.dart';
import '../../../components/employer/pricing/payment_result_layout.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../store/common/user_store.dart';
import '../../../store/employer/employer_pricing_store.dart';
import '../employer_routes.dart';

const double _kButtonHeight = 52;

/// Seconds before the page returns to the dashboard on its own (web: 10).
const int kFreePlanRedirectSeconds = 10;

/// The Free plan is active (web: `/checkout_success?employer_free_plan=true`,
/// which hides the "Payment Success" heading). It reloads the account so the
/// plan shows as free and active, then goes to the dashboard after 10 seconds.
class FreePlanSuccessScreen extends StatefulWidget {
  const FreePlanSuccessScreen({super.key, required this.email});

  /// Email shown in the thank-you line.
  final String email;

  @override
  State<FreePlanSuccessScreen> createState() => _FreePlanSuccessScreenState();
}

class _FreePlanSuccessScreenState extends State<FreePlanSuccessScreen> {
  Timer? _timer;
  int _seconds = kFreePlanRedirectSeconds;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), _tick);
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_refresh()));
  }

  Future<void> _refresh() async {
    final users = context.read<UserStore>();
    final pricing = context.read<EmployerPricingStore>();
    await Future.wait([
      pricing.refresh(summary: users.summary),
      users.refresh(),
    ]);
  }

  void _tick(Timer timer) {
    if (!mounted) return;
    if (_seconds <= 1) {
      timer.cancel();
      _handleDashboard();
      return;
    }
    setState(() => _seconds--);
  }

  void _handleDashboard() {
    _timer?.cancel();
    unawaited(
      Navigator.pushNamedAndRemoveUntil(
        context,
        EmployerRoutes.home,
        (_) => false,
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _handleDashboard();
      },
      child: Scaffold(
        backgroundColor: AppColors.bg,
        body: SafeArea(
          bottom: false,
          child: PaymentResultLayout(
            tone: PaymentTone.success,
            title: 'Free plan active',
            message:
                'Thank you for subscribing, ${widget.email}! Your free plan is now active. '
                "You can start exploring and enjoying your plan's features.\n\n"
                'You will be redirected to your dashboard within ${_seconds}s',
            actions: [
              AccentButton(
                label: 'Go to dashboard',
                height: _kButtonHeight,
                onPressed: _handleDashboard,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
