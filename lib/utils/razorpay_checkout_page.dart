import 'dart:convert';

import '../config/app_config.dart';
import '../stylesheet/app_colors.dart';

const String _kCheckoutScript = 'https://checkout.razorpay.com/v1/checkout.js';
const String _kBusinessName = '2nd Careers';
const String _kClosedReason = 'Payment Window Closed';
const String _kFailedReason = 'Payment Failed';

String _hex(int argb) =>
    '#${(argb & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';

/// The web page that opens Razorpay's checkout for a subscription, as the web
/// does in `handle_employer_payment_gateway`: same options, and the same
/// `/checkout_success` / `/checkout_failure` redirects, which the payment
/// WebView intercepts. Every dynamic value is JSON encoded, never concatenated.
String razorpayCheckoutHtml({
  required String subscriptionId,
  required String email,
  required String userRole,
  String? returnBase,
  String? keyId,
}) {
  String js(Object value) => jsonEncode(value).replaceAll('<', r'\u003c');
  final options = {
    'key': keyId ?? AppConfig.razorpayKeyId,
    'subscription_id': subscriptionId,
    'name': _kBusinessName,
    'prefill': {'email': email},
    'theme': {'color': _hex(AppColors.action.toARGB32())},
  };
  return '''<!DOCTYPE html>
<html><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<script src="$_kCheckoutScript"></script></head>
<body style="margin:0;background:${_hex(AppColors.white.toARGB32())}"><script>
var base = ${js(returnBase ?? AppConfig.siteUrl)}, user = ${js(email)}, role = ${js(userRole)};
function go(path, reason) {
  var q = 'user_id=' + encodeURIComponent(user) + '&from=' + encodeURIComponent(role);
  if (path === 'checkout_success') q += '&by_razorpay=true';
  if (reason) q += '&reason=' + encodeURIComponent(reason);
  window.location.href = base + '/' + path + '?' + q;
}
var options = ${js(options)};
options.handler = function (r) { go(r && r.razorpay_payment_id ? 'checkout_success' : 'checkout_failure', ''); };
options.modal = { ondismiss: function () { go('checkout_failure', ${js(_kClosedReason)}); } };
var rzp = new Razorpay(options);
rzp.on('payment.failed', function (r) { go('checkout_failure', (r.error && r.error.description) || ${js(_kFailedReason)}); });
rzp.open();
</script></body></html>''';
}
