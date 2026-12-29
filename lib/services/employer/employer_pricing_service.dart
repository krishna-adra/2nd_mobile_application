import '../../models/employer/employer_checkout_details.dart';
import '../../models/employer/employer_checkout_handoff.dart';
import '../../models/employer/employer_plan_status.dart';
import '../api/api_client.dart';
import '../api/employer_endpoints.dart';
import '../professional/learning_response.dart';

/// Plan status, billing details, checkout and cancellation for employers
/// (web: `services/employer` and `services/auth`). These endpoints answer
/// `200` on success where the rest of the API uses `0`.
class EmployerPricingService {
  EmployerPricingService(this._api);

  final ApiClient _api;

  Future<EmployerPlanStatus> fetchStatus() async {
    final res = await _api.post(
      EmployerEndpoints.checkoutStatus,
      body: const {},
    );
    return EmployerPlanStatus.fromJson(_asMap(res.requireData()));
  }

  /// `/create_free_session`: starts the Free plan. Throws [ApiException]
  /// with the server message when it is refused.
  Future<void> createFreeSession() async {
    final res = await _api.get(EmployerEndpoints.createFreeSession);
    res.requireData();
  }

  Future<EmployerCheckoutDetails> fetchCheckoutUser() async {
    final res = await _api.get(EmployerEndpoints.checkoutUser);
    return EmployerCheckoutDetails.fromJson(_asMap(res.requireData()));
  }

  /// `/create_new_checkout_session`. [usesRazorpayCheckout] picks which part
  /// of the answer continues the payment.
  Future<EmployerCheckoutHandoff> createCheckoutSession(
    Map<String, dynamic> payload, {
    required bool usesRazorpayCheckout,
  }) async {
    final res = await _api.post(
      EmployerEndpoints.createCheckoutSession,
      body: payload,
    );
    return EmployerCheckoutHandoff.fromJson(
      _asMap(res.requireData()),
      usesRazorpayCheckout: usesRazorpayCheckout,
    );
  }

  /// `/update_checkout_status`: tells the backend how the payment ended and
  /// returns its message (the web shows it on the failure page). Like the
  /// web, the body is `user_id`, `session_id` and `flag` only.
  Future<String> updateCheckoutStatus({
    required String userId,
    required String sessionId,
    required bool isSuccess,
  }) async {
    final res = await _api.post(
      EmployerEndpoints.updateCheckoutStatus,
      body: {
        'user_id': userId,
        'session_id': sessionId,
        'flag': isSuccess ? 'success' : 'failure',
      },
    );
    final data = _asMap(res.requireData());
    return (data['message'] ?? '').toString();
  }

  /// `/new_cancel_subscription`: Indian users POST their email, others GET.
  Future<void> cancelSubscription({
    required bool isIndian,
    required String email,
  }) async {
    final res = isIndian
        ? await _api.post(
            EmployerEndpoints.cancelSubscription,
            body: {'email_id': email},
          )
        : await _api.get(EmployerEndpoints.cancelSubscription);
    res.requireData();
  }

  Map<String, dynamic> _asMap(Object? data) =>
      data is Map<String, dynamic> ? data : const <String, dynamic>{};
}
