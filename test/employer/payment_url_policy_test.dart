import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/models/employer/payment_return.dart';
import 'package:second_careers/utils/payment_url_policy.dart';
import 'package:second_careers/utils/payment_web_session.dart';
import 'package:second_careers/utils/razorpay_checkout_page.dart';

const String _successUrl = 'https://dev.2ndcareers.com/checkout_success?user_id=priya%40northwind.example&from=employer&session_id=cs_test_a1b2c3&assist_job=true';
const String _failureUrl = 'https://dev.2ndcareers.com/checkout_failure?user_id=priya%40northwind.example&from=employer&reason=Payment%20Window%20Closed';

class _FakeController implements PaymentWebController {
  final List<String> calls = [];
  bool canGoBackValue = false;

  @override
  Future<void> loadUrl(Uri uri) async => calls.add('url:$uri');

  @override
  Future<void> loadHtml(String html, {String? baseUrl}) async => calls.add('html:$baseUrl');

  @override
  Future<void> reload() async => calls.add('reload');

  @override
  Future<bool> canGoBack() async => canGoBackValue;

  @override
  Future<void> goBack() async => calls.add('back');
}

void main() {
  group('decidePaymentNavigation', () {
    test('the web success page is a return with its query values', () {
      final nav = decidePaymentNavigation(_successUrl);
      expect(nav, isA<PaymentNavReturn>());
      final result = (nav as PaymentNavReturn).paymentReturn;
      expect(result.outcome, PaymentOutcome.success);
      expect(result.userId, 'priya@northwind.example');
      expect(result.from, 'employer');
      expect(result.sessionId, 'cs_test_a1b2c3');
      expect(result.isAssistedSearch, isTrue);
      expect(result.byRazorpay, isFalse);
    });

    test('the web failure page is a return with its reason', () {
      final result = (decidePaymentNavigation(_failureUrl) as PaymentNavReturn).paymentReturn;
      expect(result.outcome, PaymentOutcome.failure);
      expect(result.reason, 'Payment Window Closed');
    });

    test('by_razorpay=true marks a Razorpay return', () {
      final result = PaymentReturn.tryParse(Uri.parse('https://x.example/checkout_success/?user_id=a&from=employer&by_razorpay=true'));
      expect(result?.byRazorpay, isTrue);
      expect(result?.providerLabel, 'Razorpay');
    });

    test('Stripe and Razorpay pages load in the view, even on a success-like path', () {
      expect(decidePaymentNavigation('https://checkout.stripe.com/c/pay/cs_test_1#fid'), isA<PaymentNavAllow>());
      expect(decidePaymentNavigation('https://api.razorpay.com/v1/checkout/embedded'), isA<PaymentNavAllow>());
      expect(decidePaymentNavigation('https://checkout.stripe.com/checkout_success'), isA<PaymentNavAllow>());
      expect(decidePaymentNavigation('https://dev.2ndcareers.com/pricing'), isA<PaymentNavAllow>());
      expect(decidePaymentNavigation('about:blank'), isA<PaymentNavAllow>());
    });

    test('UPI and wallet schemes go to another app', () {
      for (final url in ['upi://pay?pa=shop@bank&am=10', 'tez://upi/pay?pa=a@b', 'phonepe://pay?pa=a@b', 'paytmmp://pay?pa=a@b', 'tel:+911234567890', 'mailto:help@x.example']) {
        expect(decidePaymentNavigation(url), isA<PaymentNavExternal>(), reason: url);
      }
      final upi = decidePaymentNavigation('upi://pay?pa=shop@bank&am=10') as PaymentNavExternal;
      expect(upi.uri.scheme, 'upi');
      expect(upi.uri.queryParameters['pa'], 'shop@bank');
    });

    test('an Android intent link becomes its scheme link when allowed', () {
      final nav = decidePaymentNavigation('intent://pay?pa=shop@bank&am=10#Intent;scheme=upi;package=com.example.pay;end');
      expect(nav, isA<PaymentNavExternal>());
      expect((nav as PaymentNavExternal).uri.toString(), 'upi://pay?pa=shop@bank&am=10');
      expect(decidePaymentNavigation('intent://x#Intent;scheme=sms;package=a.b;end'), isA<PaymentNavBlock>());
      expect(decidePaymentNavigation('intent://no-marker'), isA<PaymentNavBlock>());
    });

    test('other schemes are blocked', () {
      for (final url in ['javascript:alert(1)', 'file:///data/x', 'market://details?id=a.b', 'whatsapp://send', 'not a url']) {
        expect(decidePaymentNavigation(url), isA<PaymentNavBlock>(), reason: url);
      }
    });
  });

  group('PaymentWebSession', () {
    late _FakeController web;
    late List<PaymentReturn> returns;
    late List<Uri> launched;
    late int unavailable;
    bool canLaunch = true;

    PaymentWebSession build() => PaymentWebSession(
          controller: web,
          launchApp: (uri) async {
            launched.add(uri);
            return canLaunch;
          },
          onReturn: returns.add,
          onAppUnavailable: () => unavailable++,
        );

    setUp(() {
      web = _FakeController();
      returns = [];
      launched = [];
      unavailable = 0;
      canLaunch = true;
    });

    test('a success address closes the page once and is not loaded', () async {
      final session = build();
      expect(await session.handleNavigationRequest(_successUrl), PaymentNavResult.prevent);
      session.handleUrlChange(_successUrl);
      expect(returns, hasLength(1));
      expect(returns.single.isSuccess, isTrue);
      expect(session.hasReturned, isTrue);
    });

    test('a page change that skips the request is still caught', () {
      build().handleUrlChange(_failureUrl);
      expect(returns.single.outcome, PaymentOutcome.failure);
    });

    test('normal pages navigate, UPI links launch an app, no app tells the user', () async {
      final session = build();
      expect(await session.handleNavigationRequest('https://checkout.stripe.com/c/pay/cs_1'), PaymentNavResult.navigate);
      expect(await session.handleNavigationRequest('upi://pay?pa=a@b'), PaymentNavResult.prevent);
      expect(launched.single.scheme, 'upi');
      expect(unavailable, 0);
      canLaunch = false;
      await session.handleNavigationRequest('tez://upi/pay?pa=a@b');
      expect(unavailable, 1);
      expect(returns, isEmpty);
    });

    test('progress, host, error and retry', () async {
      final session = build();
      await session.openUrl(Uri.parse('https://checkout.stripe.com/c/pay/cs_1'));
      expect(session.host, 'checkout.stripe.com');
      expect(session.isLoading, isTrue);
      session.handlePageStarted('https://bank.example/3ds');
      session.handleProgress(60);
      expect(session.host, 'bank.example');
      expect(session.progress, 60);
      session.handlePageFinished();
      expect(session.isLoading, isFalse);
      session.handleLoadError();
      expect(session.hasError, isTrue);
      await session.retry();
      expect(session.hasError, isFalse);
      expect(web.calls.last, 'reload');
    });

    test('back goes back in the page only when it has history', () async {
      final session = build();
      expect(await session.goBackInPage(), isFalse);
      web.canGoBackValue = true;
      expect(await session.goBackInPage(), isTrue);
      expect(web.calls, contains('back'));
    });
  });

  group('razorpayCheckoutHtml', () {
    test('uses the web options and redirects to the web return pages', () {
      final html = razorpayCheckoutHtml(subscriptionId: 'sub_demo_0001', email: 'priya@northwind.example', userRole: 'employer', returnBase: 'https://dev.2ndcareers.com', keyId: 'rzp_test_demo');
      expect(html, contains('checkout.razorpay.com/v1/checkout.js'));
      expect(html, contains('"subscription_id":"sub_demo_0001"'));
      expect(html, contains('"key":"rzp_test_demo"'));
      expect(html, contains('checkout_success'));
      expect(html, contains('checkout_failure'));
      expect(html, contains('Payment Window Closed'));
    });

    test('values cannot break out of the script', () {
      final html = razorpayCheckoutHtml(subscriptionId: '</script><b>x', email: 'a"b@x.example', userRole: 'employer', returnBase: 'https://x.example', keyId: 'k');
      expect(html, isNot(contains('</script><b>')));
      expect(html, contains(r'</script>'));
    });
  });
}
