import 'package:flutter/foundation.dart';

import '../../models/employer/employer_plan_status.dart';
import '../../models/employer/payment_return.dart';
import '../../services/api/api_exception.dart';
import '../../services/employer/employer_pricing_service.dart';

const String _kExpress = 'Express';
const String _kExpressBackendName = 'Basic';

/// Waits between status checks. Stripe's webhook lands within seconds, so the
/// web waits 10 s on the success page; Razorpay subscriptions take longer (70 s).
const List<Duration> kStripePollDelays = [
  Duration(seconds: 2),
  Duration(seconds: 3),
  Duration(seconds: 5),
];
const List<Duration> kRazorpayPollDelays = [
  Duration(seconds: 3),
  Duration(seconds: 5),
  Duration(seconds: 8),
  Duration(seconds: 13),
  Duration(seconds: 20),
  Duration(seconds: 21),
];

enum PaymentVerifyState { idle, verifying, paid, pending, failed }

/// Verifies a payment after the WebView returns (web: the checkout success and
/// failure pages call `update_checkout_status`, then wait for the plan to turn
/// active): reports the result, then polls `/get_checkout_status` with a
/// growing delay until the plan is paid, or gives up as "pending".
class EmployerPaymentStore extends ChangeNotifier {
  EmployerPaymentStore(this._service, {Future<void> Function(Duration)? wait})
    : _wait = wait ?? Future<void>.delayed;

  final EmployerPricingService _service;
  final Future<void> Function(Duration) _wait;

  PaymentVerifyState _state = PaymentVerifyState.idle;
  EmployerPlanStatus? _status;
  String _message = '';
  int _checks = 0;
  bool _disposed = false;

  PaymentVerifyState get state => _state;

  /// The plan state seen by the last check, once the payment is paid.
  EmployerPlanStatus? get status => _status;

  /// The backend's explanation of a failure, if it gave one.
  String get message => _message;

  /// How many times `/get_checkout_status` was called (for tests).
  int get checks => _checks;

  /// Whether [status] shows [expectedPlan] (display name) as live. Without a
  /// plan to compare (assisted search, extra jobs) any live plan counts.
  static bool isPaid(EmployerPlanStatus status, {String expectedPlan = ''}) {
    if (!status.isLive) return false;
    if (expectedPlan.isEmpty) return true;
    final backend = expectedPlan == _kExpress
        ? _kExpressBackendName
        : expectedPlan;
    return status.plan.toLowerCase() == backend.toLowerCase();
  }

  /// Reports the success to the backend and waits until the plan is active.
  Future<void> verifySuccess(
    PaymentReturn result, {
    required String userId,
    String expectedPlan = '',
  }) async {
    _state = PaymentVerifyState.verifying;
    _checks = 0;
    _notify();
    await _report(userId: userId, sessionId: result.sessionId, isSuccess: true);
    if (result.isAssistedSearch || result.isAdditionalJob) expectedPlan = '';
    final delays = result.byRazorpay ? kRazorpayPollDelays : kStripePollDelays;
    for (var attempt = 0; attempt <= delays.length; attempt++) {
      if (_disposed) return;
      if (await _check(expectedPlan)) return _finish(PaymentVerifyState.paid);
      if (attempt < delays.length) await _wait(delays[attempt]);
    }
    _finish(PaymentVerifyState.pending);
  }

  /// Reports the failure (best effort) and keeps the backend's message.
  Future<void> reportFailure(
    PaymentReturn result, {
    required String userId,
  }) async {
    _state = PaymentVerifyState.verifying;
    _notify();
    final text = await _report(
      userId: userId,
      sessionId: result.sessionId,
      isSuccess: false,
    );
    _message = text.isNotEmpty ? text : result.reason;
    _finish(PaymentVerifyState.failed);
  }

  Future<String> _report({
    required String userId,
    required String sessionId,
    required bool isSuccess,
  }) async {
    try {
      return await _service.updateCheckoutStatus(
        userId: userId,
        sessionId: sessionId,
        isSuccess: isSuccess,
      );
    } on ApiException {
      return '';
    }
  }

  Future<bool> _check(String expectedPlan) async {
    _checks++;
    try {
      final status = await _service.fetchStatus();
      if (!isPaid(status, expectedPlan: expectedPlan)) return false;
      _status = status;
      return true;
    } on ApiException {
      return false;
    }
  }

  void _finish(PaymentVerifyState next) {
    _state = next;
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
