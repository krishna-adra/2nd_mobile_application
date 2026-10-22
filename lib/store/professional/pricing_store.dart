import 'package:flutter/foundation.dart';

import '../../models/professional/subscription_status.dart';
import '../../services/api/api_exception.dart';
import '../../services/professional/pricing_service.dart';

const String _professionalRole = 'professional';

/// The user's plan state: current plan, remaining days, country (which also
/// decides INR vs USD pricing across Learn), checkout and cancellation.
class PricingStore extends ChangeNotifier {
  PricingStore(this._service);

  final PricingService _service;

  SubscriptionStatus? _status;
  bool _loading = false;
  bool _working = false;
  String? _error;
  int _request = 0;

  SubscriptionStatus? get status => _status;
  bool get isLoading => _loading;

  /// True while a checkout or cancellation request is in flight.
  bool get isWorking => _working;
  String? get error => _error;

  /// Prices show in INR for Indian users and USD for everyone else.
  bool get isIndianUser => _status?.isIndian ?? false;

  Future<void> load({String country = ''}) async {
    if (_status != null || _loading) return;
    await refresh(country: country);
  }

  /// A fresh visit: forgets the loaded plan state and loads it again with
  /// the skeleton. A reply to an earlier request is ignored.
  Future<void> resetAndLoad({String country = ''}) {
    _status = null;
    return refresh(country: country);
  }

  /// Reads the status; [country] (from the account summary) decides INR vs USD.
  Future<void> refresh({String country = ''}) async {
    final token = ++_request;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final status = (await _service.fetchStatus()).withCountry(country);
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

  /// Starts a checkout for [planTitle]. Returns the hosted payment address,
  /// or null with [error] set when the request failed.
  Future<String?> subscribe(String planTitle) async {
    final status = _status;
    if (status == null) return null;
    return _run(
      () => _service.createCheckoutSession({
        'plan': planTitle,
        'gateway': status.gateway,
        'email_id': status.email,
        'user_role': _professionalRole,
      }),
    );
  }

  /// Cancels the running subscription; true when it went through.
  Future<bool> cancel() async {
    final status = _status;
    if (status == null) return false;
    final done = await _run(() async {
      await _service.cancelSubscription(
        isIndian: status.isIndian,
        email: status.email,
      );
      return '';
    });
    if (done != null) await refresh();
    return done != null;
  }

  Future<String?> _run(Future<String> Function() action) async {
    _working = true;
    _error = null;
    notifyListeners();
    try {
      return await action();
    } on ApiException catch (e) {
      _error = e.message;
      return null;
    } finally {
      _working = false;
      notifyListeners();
    }
  }
}
