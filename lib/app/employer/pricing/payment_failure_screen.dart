import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../components/common/buttons/accent_button.dart';
import '../../../components/employer/pricing/payment_result_layout.dart';
import '../../../components/employer/pricing/payment_summary_card.dart';
import '../../../config/app_config.dart';
import '../../../models/employer/payment_args.dart';
import '../../../store/employer/employer_payment_store.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../../utils/external_link.dart';
import '../employer_routes.dart';

const double _kButtonHeight = 52;
const String _kDefaultMessage = 'We were unable to process your payment. You have not been charged. Please try again.';

/// Payment failure (web: `/checkout_failure`). Reports the failure to the
/// backend and shows the reason it gave (or the one in the return address).
/// Try again goes back to the checkout, Back to plans to the plan list.
class PaymentFailureScreen extends StatefulWidget {
  const PaymentFailureScreen({super.key, required this.args});

  final PaymentResultArgs args;

  @override
  State<PaymentFailureScreen> createState() => _PaymentFailureScreenState();
}

class _PaymentFailureScreenState extends State<PaymentFailureScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final args = widget.args;
      unawaited(context.read<EmployerPaymentStore>().reportFailure(args.paymentReturn, userId: args.userId));
    });
  }

  void _handleTryAgain() => Navigator.popUntil(context, (route) => route.settings.name == EmployerRoutes.checkout || route.isFirst);

  void _handleBackToPlans() => unawaited(
        Navigator.pushNamedAndRemoveUntil(context, EmployerRoutes.pricing, (route) => route.settings.name == EmployerRoutes.home || route.isFirst),
      );

  void _handleDashboard() => unawaited(Navigator.pushNamedAndRemoveUntil(context, EmployerRoutes.home, (_) => false));

  void _handleSupport() => unawaited(openEmailApp(context, to: AppConfig.supportEmail, subject: 'Payment help'));

  String _message(EmployerPaymentStore store) {
    if (store.message.isNotEmpty) return store.message;
    final reason = widget.args.paymentReturn.reason;
    return reason.isEmpty ? _kDefaultMessage : '$reason. You have not been charged.';
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<EmployerPaymentStore>();
    final args = widget.args;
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
            tone: PaymentTone.failure,
            title: 'Payment failed',
            message: _message(store),
            body: PaymentSummaryCard(info: args.summary, sessionId: args.paymentReturn.sessionId, providerFallback: args.paymentReturn.providerLabel),
            actions: [
              AccentButton(label: 'Try again', height: _kButtonHeight, onPressed: _handleTryAgain),
              const SizedBox(height: AppSpacing.sm),
              OutlinedButton(
                onPressed: _handleBackToPlans,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(_kButtonHeight),
                  foregroundColor: AppColors.ink,
                  side: const BorderSide(color: AppColors.borderStrong),
                  shape: RoundedRectangleBorder(borderRadius: AppRadius.buttonRadius),
                  textStyle: AppText.button,
                ),
                child: const Text('Back to plans'),
              ),
              TextButton(
                onPressed: _handleSupport,
                style: TextButton.styleFrom(foregroundColor: AppColors.primaryDark, minimumSize: const Size(0, 44)),
                child: const Text('Contact support'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
