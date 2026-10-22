import '../../models/professional/subscription_status.dart';
import '../api/api_client.dart';
import '../api/api_endpoints.dart';
import 'learning_response.dart';

/// Plan status, checkout and cancellation (web: `services/auth/index.js`).
class PricingService {
  PricingService(this._api);

  final ApiClient _api;

  Future<SubscriptionStatus> fetchStatus() async {
    final res = await _api.post(ApiEndpoints.getCheckoutStatus, body: const {});
    return SubscriptionStatus.fromJson(
      res.requireData() as Map<String, dynamic>,
    );
  }

  /// `/create_new_checkout_session`. Returns the hosted checkout URL (Stripe)
  /// or the Razorpay subscription id, whichever the gateway needs.
  Future<String> createCheckoutSession(Map<String, dynamic> params) async {
    final res = await _api.post(
      ApiEndpoints.createCheckoutSession,
      body: params,
    );
    final data = res.requireData();
    final map = data is Map<String, dynamic> ? data : const <String, dynamic>{};
    return (map['url'] ?? map['id'] ?? '') as String;
  }

  /// `/new_cancel_subscription`: Indian users POST their email, others GET.
  Future<void> cancelSubscription({
    required bool isIndian,
    required String email,
  }) async {
    final res = isIndian
        ? await _api.post(
            ApiEndpoints.cancelSubscription,
            body: {'email_id': email},
          )
        : await _api.get(ApiEndpoints.cancelSubscription);
    res.requireData();
  }
}
