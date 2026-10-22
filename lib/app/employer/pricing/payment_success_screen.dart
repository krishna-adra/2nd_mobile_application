import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../components/common/buttons/accent_button.dart';
import '../../../components/employer/pricing/payment_result_layout.dart';
import '../../../components/employer/pricing/payment_summary_card.dart';
import '../../../components/employer/pricing/payment_verifying_view.dart';
import '../../../models/employer/payment_args.dart';
import '../../../store/common/user_store.dart';
import '../../../store/employer/employer_payment_store.dart';
import '../../../store/employer/employer_pricing_store.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../employer_routes.dart';

const double _kButtonHeight = 52;

/// Payment success (web: `/checkout_success`). It first verifies the payment
/// with the backend ("Verifying payment…"), then shows success, or "Payment
/// pending" when the plan has not turned active in time. A paid result
/// refreshes the plan and the account so the banner and drawer show it.
class PaymentSuccessScreen extends StatefulWidget {
  const PaymentSuccessScreen({super.key, required this.args});

  final PaymentResultArgs args;

  @override
  State<PaymentSuccessScreen> createState() => _PaymentSuccessScreenState();
}

class _PaymentSuccessScreenState extends State<PaymentSuccessScreen> {
  bool _started = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_verify()));
  }

  Future<void> _verify() async {
    if (!mounted) return;
    final store = context.read<EmployerPaymentStore>();
    final pricing = context.read<EmployerPricingStore>();
    final user = context.read<UserStore>();
    final args = widget.args;
    final done = store.verifySuccess(args.paymentReturn, userId: args.userId, expectedPlan: args.summary.plan);
    setState(() => _started = true);
    await done;
    if (store.state != PaymentVerifyState.paid) return;
    await Future.wait([pricing.refresh(summary: user.summary), user.refresh()]);
  }

  void _handleDashboard() => unawaited(Navigator.pushNamedAndRemoveUntil(context, EmployerRoutes.home, (_) => false));

  void _handleViewPlan() => unawaited(
        Navigator.pushNamedAndRemoveUntil(context, EmployerRoutes.pricing, (route) => route.settings.name == EmployerRoutes.home || route.isFirst),
      );

  String get _message {
    final result = widget.args.paymentReturn;
    if (result.isAssistedSearch) return 'Your assisted search purchase was successful. The assisted searches are now being added to your account.';
    if (result.isAdditionalJob) return 'Your additional job postings have been purchased successfully. They are now being added to your account.';
    return 'Thank you for subscribing ${widget.args.userId}! Your payment has been processed successfully, and your plan is now active.';
  }

  Widget _summary() => PaymentSummaryCard(
        info: widget.args.summary,
        sessionId: widget.args.paymentReturn.sessionId,
        providerFallback: widget.args.paymentReturn.providerLabel,
      );

  Widget _viewPlanButton() => OutlinedButton(
        onPressed: _handleViewPlan,
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(_kButtonHeight),
          foregroundColor: AppColors.ink,
          side: const BorderSide(color: AppColors.borderStrong),
          shape: RoundedRectangleBorder(borderRadius: AppRadius.buttonRadius),
          textStyle: AppText.button,
        ),
        child: const Text('View plan'),
      );

  Widget _body(EmployerPaymentStore store) {
    if (!_started || store.state == PaymentVerifyState.verifying || store.state == PaymentVerifyState.idle) return const PaymentVerifyingView();
    if (store.state == PaymentVerifyState.paid) {
      return PaymentResultLayout(
        tone: PaymentTone.success,
        title: 'Payment successful',
        message: _message,
        body: _summary(),
        actions: [
          AccentButton(label: 'Go to dashboard', height: _kButtonHeight, onPressed: _handleDashboard),
          const SizedBox(height: AppSpacing.sm),
          _viewPlanButton(),
        ],
      );
    }
    return PaymentResultLayout(
      tone: PaymentTone.pending,
      title: 'Payment pending',
      message: 'We have not received the confirmation yet. Your plan activates as soon as the payment clears. You can check again, or come back later.',
      body: _summary(),
      actions: [
        AccentButton(label: 'Check again', height: _kButtonHeight, onPressed: () => unawaited(_verify())),
        const SizedBox(height: AppSpacing.sm),
        _viewPlanButton(),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<EmployerPaymentStore>();
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _handleDashboard();
      },
      child: Scaffold(backgroundColor: AppColors.bg, body: SafeArea(bottom: false, child: _body(store))),
    );
  }
}
