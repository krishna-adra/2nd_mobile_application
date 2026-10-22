import 'dart:async';

import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../../components/employer/pricing/payment_cancel_dialog.dart';
import '../../../components/employer/pricing/payment_web_bar.dart';
import '../../../components/employer/pricing/payment_web_error.dart';
import '../../../config/app_config.dart';
import '../../../models/employer/payment_args.dart';
import '../../../models/employer/payment_return.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../utils/external_link.dart';
import '../../../utils/payment_app_launcher.dart';
import '../../../utils/payment_web_session.dart';
import '../../../utils/payment_webview.dart';
import '../../../utils/razorpay_checkout_page.dart';
import '../../../utils/toast.dart';
import '../employer_routes.dart';

const String _kNoApp = 'No app found to finish this payment. Try another method.';
const String _kCancelled = 'Payment cancelled.';
const String _kBadLink = 'The payment link is not valid. Please try again.';

/// The hosted payment page inside the app (Stripe Checkout, or Razorpay's
/// checkout for a subscription). When the page reaches the web's
/// `/checkout_success` or `/checkout_failure` address the screen is replaced
/// by the matching result screen. Back goes back in the page, then asks
/// "Cancel payment?".
class PaymentWebViewScreen extends StatefulWidget {
  const PaymentWebViewScreen({super.key, required this.args});

  final PaymentWebArgs args;

  @override
  State<PaymentWebViewScreen> createState() => _PaymentWebViewScreenState();
}

class _PaymentWebViewScreenState extends State<PaymentWebViewScreen> {
  late final WebViewController _web;
  late final PaymentWebSession _session;
  bool _isLinkInvalid = false;

  @override
  void initState() {
    super.initState();
    _web = buildPaymentWebView(() => _session);
    _session = PaymentWebSession(
      controller: WebViewPaymentController(_web),
      launchApp: launchPaymentApp,
      onReturn: _handleReturn,
      onAppUnavailable: _handleNoApp,
    );
    _openPage();
  }

  @override
  void dispose() {
    _session.dispose();
    super.dispose();
  }

  void _openPage() {
    final args = widget.args;
    if (args.usesRazorpayCheckout) {
      final html = razorpayCheckoutHtml(subscriptionId: args.razorpaySubscriptionId, email: args.email, userRole: args.userRole);
      unawaited(_session.openHtml(html, baseUrl: AppConfig.siteUrl));
      return;
    }
    final uri = parseExternalUrl(args.url);
    if (uri == null || !uri.scheme.startsWith('http')) {
      _isLinkInvalid = true;
      return;
    }
    unawaited(_session.openUrl(uri));
  }

  void _handleReturn(PaymentReturn result) {
    if (!mounted) return;
    final name = result.isSuccess ? EmployerRoutes.paymentSuccess : EmployerRoutes.paymentFailure;
    final resultArgs = PaymentResultArgs(paymentReturn: result, summary: widget.args.summary, email: widget.args.email);
    unawaited(Navigator.pushReplacementNamed(context, name, arguments: resultArgs));
  }

  void _handleNoApp() {
    if (mounted) showToast(context, _kNoApp);
  }

  Future<void> _handleClose() async {
    final shouldLeave = await confirmCancelPayment(context);
    if (!mounted || !shouldLeave) return;
    Navigator.pop(context);
    showToast(context, _kCancelled);
  }

  Future<void> _handleBack() async {
    if (!await _session.goBackInPage()) await _handleClose();
  }

  void _handleRetry() => unawaited(_session.retry());

  void _handleOpenBrowser() {
    final uri = _session.browserUrl;
    if (uri != null) unawaited(openUrl(context, uri.toString()));
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_handleBack());
      },
      child: Scaffold(
        backgroundColor: AppColors.white,
        body: ListenableBuilder(
          listenable: _session,
          builder: (context, _) {
            final canOpenBrowser = !widget.args.usesRazorpayCheckout && _session.browserUrl != null;
            return Column(
              children: [
                PaymentWebBar(
                  host: _session.host,
                  progress: _session.progress,
                  onClose: _handleClose,
                  onReload: _isLinkInvalid ? null : _handleRetry,
                  onOpenBrowser: canOpenBrowser ? _handleOpenBrowser : null,
                ),
                Expanded(
                  child: SafeArea(
                    top: false,
                    child: _isLinkInvalid
                        ? PaymentWebError(message: _kBadLink, retryLabel: 'Go back', onRetry: () => Navigator.pop(context))
                        : Stack(
                            children: [
                              WebViewWidget(controller: _web),
                              if (_session.hasError)
                                PaymentWebError(onRetry: _handleRetry, onOpenBrowser: canOpenBrowser ? _handleOpenBrowser : null),
                            ],
                          ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
