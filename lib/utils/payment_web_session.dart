import 'package:flutter/foundation.dart';

import '../models/employer/payment_return.dart';
import 'payment_url_policy.dart';

const int _kProgressDone = 100;
const String _kRazorpayHost = 'checkout.razorpay.com';

/// What the session needs from a WebView; the screen adapts a
/// `WebViewController`, tests use a fake.
abstract interface class PaymentWebController {
  Future<void> loadUrl(Uri uri);
  Future<void> loadHtml(String html, {String? baseUrl});
  Future<void> reload();
  Future<bool> canGoBack();
  Future<void> goBack();
}

/// Whether a WebView should load a requested address.
enum PaymentNavResult { navigate, prevent }

/// Logic of the in-app payment page: what each navigation does (stay, close
/// with a result, open a UPI app), the loading progress, the page host shown
/// in the bar and the error state with Retry.
class PaymentWebSession extends ChangeNotifier {
  PaymentWebSession({
    required this.controller,
    required this.launchApp,
    required this.onReturn,
    this.onAppUnavailable,
  });

  final PaymentWebController controller;

  /// Opens a UPI, phone or mail link in another app; false when none handles it.
  final Future<bool> Function(Uri uri) launchApp;
  final void Function(PaymentReturn result) onReturn;
  final VoidCallback? onAppUnavailable;

  int _progress = 0;
  String _host = '';
  bool _hasError = false;
  bool _returned = false;
  Uri? _firstUrl;
  String? _lastUrl;

  /// 0 to 100; 100 once the page has loaded.
  int get progress => _progress;
  bool get isLoading => _progress < _kProgressDone && !_hasError;
  bool get hasError => _hasError;

  /// Host of the page on screen, next to the lock icon.
  String get host => _host;

  /// The address to offer in "Open in browser"; null for the Razorpay page.
  Uri? get browserUrl => Uri.tryParse(_lastUrl ?? '') ?? _firstUrl;

  /// Whether a return page was reached and the result already handed over.
  bool get hasReturned => _returned;

  Future<void> openUrl(Uri uri) {
    _firstUrl = uri;
    _begin(uri.host);
    return controller.loadUrl(uri);
  }

  Future<void> openHtml(String html, {String? baseUrl}) {
    _begin(_kRazorpayHost);
    return controller.loadHtml(html, baseUrl: baseUrl);
  }

  /// `NavigationDelegate.onNavigationRequest`.
  Future<PaymentNavResult> handleNavigationRequest(String url) async {
    switch (decidePaymentNavigation(url)) {
      case PaymentNavAllow():
        return PaymentNavResult.navigate;
      case PaymentNavReturn(:final paymentReturn):
        _handOver(paymentReturn);
      case PaymentNavExternal(:final uri):
        if (!await launchApp(uri)) onAppUnavailable?.call();
      case PaymentNavBlock():
        break;
    }
    return PaymentNavResult.prevent;
  }

  /// `NavigationDelegate.onUrlChange`: catches in-page route changes that
  /// never pass through a navigation request.
  void handleUrlChange(String? url) {
    if (url == null) return;
    final result = PaymentReturn.tryParse(Uri.tryParse(url) ?? Uri());
    if (result != null) _handOver(result);
  }

  void handlePageStarted(String url) {
    _lastUrl = url;
    final host = Uri.tryParse(url)?.host ?? '';
    if (host.isNotEmpty) _host = host;
    _hasError = false;
    _progress = 0;
    notifyListeners();
  }

  void handleProgress(int value) {
    _progress = value.clamp(0, _kProgressDone);
    notifyListeners();
  }

  void handlePageFinished() {
    _progress = _kProgressDone;
    notifyListeners();
  }

  /// A failed main-frame load (no network, bad certificate, DNS).
  void handleLoadError() {
    _hasError = true;
    notifyListeners();
  }

  Future<void> retry() {
    _hasError = false;
    _progress = 0;
    notifyListeners();
    return controller.reload();
  }

  /// Back inside the page when it has history; false when the screen should
  /// ask to cancel the payment instead.
  Future<bool> goBackInPage() async {
    if (!await controller.canGoBack()) return false;
    await controller.goBack();
    return true;
  }

  void _begin(String host) {
    _host = host;
    _hasError = false;
    _progress = 0;
    notifyListeners();
  }

  void _handOver(PaymentReturn result) {
    if (_returned) return;
    _returned = true;
    onReturn(result);
  }
}
