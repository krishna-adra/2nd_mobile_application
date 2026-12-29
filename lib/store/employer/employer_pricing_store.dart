import 'package:flutter/foundation.dart';

import '../../models/common/user_summary.dart';
import '../../models/employer/employer_plan_status.dart';
import '../../services/api/api_exception.dart';
import '../../services/employer/employer_pricing_service.dart';

const String _kFallbackError = 'Something went wrong. Please try again.';

/// The employer's plan state (current plan, days left, country, free
/// allowance) and the cancellation of the subscription.
class EmployerPricingStore extends ChangeNotifier {
  EmployerPricingStore(this._service);

  final EmployerPricingService _service;

  EmployerPlanStatus? _status;
  bool _loading = false;
  bool _cancelling = false;
  bool _subscribingFree = false;
  String? _error;
  int _request = 0;

  EmployerPlanStatus? get status => _status;
  bool get isLoading => _loading;
  bool get isCancelling => _cancelling;

  /// True while the Free plan is being started (the button reads Processing).
  bool get isSubscribingFree => _subscribingFree;
  String? get error => _error;

  Future<void> load({UserSummary? summary}) async {
    if (_status != null || _loading) return;
    await refresh(summary: summary);
  }

  /// A fresh visit: forgets the loaded plan state and loads it again with
  /// the skeleton. A reply to an earlier request is ignored.
  Future<void> resetAndLoad({UserSummary? summary}) {
    _status = null;
    return refresh(summary: summary);
  }

  /// Fetches the plan state; [summary] fills what the answer leaves out.
  Future<void> refresh({UserSummary? summary}) async {
    final token = ++_request;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final status = (await _service.fetchStatus()).withFallback(summary);
      if (token == _request) _status = status;
    } on ApiException catch (e) {
      if (token == _request) _error = e.message;
    } finally {
      if (token == _request) {
        _loading = false;
        notifyListeners();
      }
    }
  }

  /// Starts the Free plan (web `handle_free_plan_subscribe`); true when it
  /// went through, else [error] holds the message.
  Future<bool> subscribeFree() async {
    if (_subscribingFree) return false;
    _subscribingFree = true;
    _error = null;
    notifyListeners();
    try {
      await _service.createFreeSession();
      return true;
    } on ApiException catch (e) {
      _error = e.message.isEmpty ? _kFallbackError : e.message;
      return false;
    } finally {
      _subscribingFree = false;
      notifyListeners();
    }
  }

  /// Cancels the running subscription; true when it went through. The plan
  /// stays active until the period ends, so only the cancelled flag changes.
  /// On success the plan status is read again ([summary] fills what it leaves
  /// out); like the web, which flags `is_cancelled` locally, the flag stays
  /// set if the answer is still behind.
  Future<bool> cancel({
    required String fallbackEmail,
    UserSummary? summary,
  }) async {
    final current = _status;
    if (current == null || _cancelling) return false;
    _cancelling = true;
    _error = null;
    notifyListeners();
    try {
      await _service.cancelSubscription(
        isIndian: current.isIndian,
        email: current.email.isEmpty ? fallbackEmail : current.email,
      );
      _status = current.copyWith(isCancelled: true);
      notifyListeners();
      await refresh(summary: summary);
      final fresh = _status;
      if (fresh != null && !fresh.isCancelled) {
        _status = fresh.copyWith(isCancelled: true);
      }
      _error = null;
      return true;
    } on ApiException catch (e) {
      _error = e.message;
      return false;
    } finally {
      _cancelling = false;
      notifyListeners();
    }
  }
}
