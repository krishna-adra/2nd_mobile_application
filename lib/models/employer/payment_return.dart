/// How a hosted payment ended, read from the web's return page.
enum PaymentOutcome { success, failure }

const String _kSuccessPath = '/checkout_success';
const String _kFailurePath = '/checkout_failure';
const Set<String> _kProviderHostSuffixes = {'stripe.com', 'razorpay.com'};
const Set<String> _kTruthy = {'true', '1', 'yes'};

/// The result the backend or the Razorpay page sends the browser back with
/// (web: `app/(routes)/(auth)/checkout_success` and `checkout_failure`, e.g.
/// `/checkout_success?user_id=a@b.c&from=employer&session_id=cs_1&by_razorpay=true`).
class PaymentReturn {
  const PaymentReturn({
    required this.outcome,
    this.userId = '',
    this.from = '',
    this.sessionId = '',
    this.reason = '',
    this.byRazorpay = false,
    this.isAssistedSearch = false,
    this.isAdditionalJob = false,
  });

  /// Reads [uri] when it is the web's success or failure page, else null.
  /// The host is not compared (the backend decides it per environment), but
  /// Stripe and Razorpay hosts never count as a return.
  static PaymentReturn? tryParse(Uri uri) {
    if (uri.scheme != 'https' && uri.scheme != 'http') return null;
    if (_isProviderHost(uri.host)) return null;
    final path = uri.path.endsWith('/') && uri.path.length > 1
        ? uri.path.substring(0, uri.path.length - 1)
        : uri.path;
    final outcome = switch (path) {
      _kSuccessPath => PaymentOutcome.success,
      _kFailurePath => PaymentOutcome.failure,
      _ => null,
    };
    if (outcome == null) return null;
    final query = uri.queryParameters;
    return PaymentReturn(
      outcome: outcome,
      userId: query['user_id'] ?? '',
      from: query['from'] ?? '',
      sessionId: query['session_id'] ?? '',
      reason: query['reason'] ?? '',
      byRazorpay: _kTruthy.contains((query['by_razorpay'] ?? '').toLowerCase()),
      isAssistedSearch: _kTruthy.contains(
        (query['assist_job'] ?? '').toLowerCase(),
      ),
      isAdditionalJob: _kTruthy.contains(
        (query['additional_job'] ?? '').toLowerCase(),
      ),
    );
  }

  final PaymentOutcome outcome;
  final String userId;
  final String from;
  final String sessionId;
  final String reason;
  final bool byRazorpay;
  final bool isAssistedSearch;
  final bool isAdditionalJob;

  bool get isSuccess => outcome == PaymentOutcome.success;

  /// The provider shown on the result screen.
  String get providerLabel =>
      byRazorpay ? 'Razorpay' : (sessionId.isEmpty ? '' : 'Stripe');

  static bool _isProviderHost(String host) {
    final lower = host.toLowerCase();
    return _kProviderHostSuffixes.any(
      (suffix) => lower == suffix || lower.endsWith('.$suffix'),
    );
  }
}
