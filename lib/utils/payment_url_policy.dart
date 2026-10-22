import '../models/employer/payment_return.dart';

const Set<String> _kInViewSchemes = {'http', 'https', 'about', 'data', 'blob'};

/// Apps a payment page may open: UPI and the wallet schemes Razorpay and
/// Stripe link to, plus phone and mail links. Anything else is blocked.
const Set<String> kPaymentExternalSchemes = {
  'upi',
  'tez',
  'gpay',
  'phonepe',
  'paytmmp',
  'paytm',
  'bhim',
  'credpay',
  'mobikwik',
  'amazonpay',
  'tel',
  'mailto',
};

const String _kIntentPrefix = 'intent://';
const String _kIntentMarker = '#Intent;';

/// What the payment WebView does with one navigation request.
sealed class PaymentNav {
  const PaymentNav();
}

/// Load the page in the WebView.
class PaymentNavAllow extends PaymentNav {
  const PaymentNavAllow();
}

/// The web's success or failure page: close the WebView, show the result.
class PaymentNavReturn extends PaymentNav {
  const PaymentNavReturn(this.paymentReturn);

  final PaymentReturn paymentReturn;
}

/// Hand [uri] to another app (UPI app, dialer, mail) through url_launcher.
class PaymentNavExternal extends PaymentNav {
  const PaymentNavExternal(this.uri);

  final Uri uri;
}

/// Ignore the request (unknown scheme).
class PaymentNavBlock extends PaymentNav {
  const PaymentNavBlock();
}

/// Decides what to do with a navigation to [url] inside the payment page.
PaymentNav decidePaymentNavigation(String url) {
  final text = url.trim();
  if (text.startsWith(_kIntentPrefix)) return _decideIntent(text);
  final uri = Uri.tryParse(text);
  if (uri == null || uri.scheme.isEmpty) return const PaymentNavBlock();
  final scheme = uri.scheme.toLowerCase();
  if (_kInViewSchemes.contains(scheme)) {
    final result = PaymentReturn.tryParse(uri);
    return result == null ? const PaymentNavAllow() : PaymentNavReturn(result);
  }
  return kPaymentExternalSchemes.contains(scheme)
      ? PaymentNavExternal(uri)
      : const PaymentNavBlock();
}

/// Android `intent://host/path#Intent;scheme=upi;package=...;end` becomes
/// `upi://host/path` when its scheme is allowed.
PaymentNav _decideIntent(String text) {
  final markerAt = text.indexOf(_kIntentMarker);
  if (markerAt < 0) return const PaymentNavBlock();
  final target = text.substring(_kIntentPrefix.length, markerAt);
  final extras = text.substring(markerAt + _kIntentMarker.length).split(';');
  final schemeEntry = extras.firstWhere(
    (part) => part.startsWith('scheme='),
    orElse: () => '',
  );
  final scheme = schemeEntry.replaceFirst('scheme=', '').toLowerCase();
  if (!kPaymentExternalSchemes.contains(scheme)) return const PaymentNavBlock();
  final uri = Uri.tryParse('$scheme://$target');
  return uri == null ? const PaymentNavBlock() : PaymentNavExternal(uri);
}
