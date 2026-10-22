import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';

import '../stylesheet/app_colors.dart';
import 'payment_web_session.dart';

/// Adapts a `WebViewController` to what [PaymentWebSession] needs.
class WebViewPaymentController implements PaymentWebController {
  const WebViewPaymentController(this.web);

  final WebViewController web;

  @override
  Future<void> loadUrl(Uri uri) => web.loadRequest(uri);

  @override
  Future<void> loadHtml(String html, {String? baseUrl}) =>
      web.loadHtmlString(html, baseUrl: baseUrl);

  @override
  Future<void> reload() => web.reload();

  @override
  Future<bool> canGoBack() => web.canGoBack();

  @override
  Future<void> goBack() => web.goBack();
}

/// Builds the WebView of the payment page: JavaScript on (Razorpay and Stripe
/// need it), third-party cookies accepted (3-D Secure and bank pages), and a
/// navigation delegate that hands every request, progress and error to the
/// session. Popup and `target=_blank` windows load in this same view because
/// multiple windows stay off.
WebViewController buildPaymentWebView(PaymentWebSession Function() session) {
  final web = WebViewController()
    ..setJavaScriptMode(JavaScriptMode.unrestricted)
    ..setBackgroundColor(AppColors.white)
    ..setNavigationDelegate(
      NavigationDelegate(
        onNavigationRequest: (request) async {
          final result = await session().handleNavigationRequest(request.url);
          return result == PaymentNavResult.navigate
              ? NavigationDecision.navigate
              : NavigationDecision.prevent;
        },
        onUrlChange: (change) => session().handleUrlChange(change.url),
        onPageStarted: (url) => session().handlePageStarted(url),
        onProgress: (value) => session().handleProgress(value),
        onPageFinished: (_) => session().handlePageFinished(),
        onWebResourceError: (error) {
          if (error.isForMainFrame ?? true) session().handleLoadError();
        },
      ),
    );
  final platform = web.platform;
  if (platform is AndroidWebViewController) {
    final cookies = WebViewCookieManager().platform;
    if (cookies is AndroidWebViewCookieManager) {
      cookies.setAcceptThirdPartyCookies(platform, true);
    }
  }
  return web;
}
