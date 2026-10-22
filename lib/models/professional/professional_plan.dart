import '../common/user_summary.dart';
import 'subscription_status.dart';

final RegExp _expiredPayment = RegExp(
  'expired|unpaid|beta|trial_expired',
  caseSensitive: false,
);
final RegExp _cancelledPayment = RegExp(
  'cancelled|canceled',
  caseSensitive: false,
);

/// Where the professional's plan stands. Like the web (`pricing_card`), only
/// `payment_status` decides it: `remaining_days` never turns a plan expired.
enum ProfessionalPlanState {
  none(''),
  active('Active'),
  cancelled('Cancelled'),
  expired('Expired');

  const ProfessionalPlanState(this.label);

  /// Text of the status chip.
  final String label;
}

/// The plan the professional is on, in one place for the pricing screen, the
/// account drawer and the profile header: name, state and badge text.
class ProfessionalPlan {
  const ProfessionalPlan({required this.name, required this.state});

  /// Reads the plan from the account summary (the web's `user_details`:
  /// `pricing_category`, `payment_status`) and lets the checkout status
  /// override either one when it knows more.
  factory ProfessionalPlan.fromSources({
    UserSummary? summary,
    SubscriptionStatus? status,
  }) {
    final name = status != null && status.plan.isNotEmpty
        ? status.plan
        : summary?.pricingCategory ?? '';
    final payment = status != null && status.paymentStatus.isNotEmpty
        ? status.paymentStatus
        : summary?.paymentStatus ?? '';
    return ProfessionalPlan(
      name: name,
      state: _stateOf(
        name: name,
        payment: payment,
        isCancelled: status?.isCancelled ?? summary?.isCancelled ?? false,
      ),
    );
  }

  final String name;
  final ProfessionalPlanState state;

  bool get hasPlan => name.isNotEmpty && state != ProfessionalPlanState.none;

  /// True only for a running, paid or trialing plan (green chip).
  bool get isActive => state == ProfessionalPlanState.active;

  /// Active or cancelled but not yet ended: the plan card shows "Current plan".
  bool get isRunning => isActive || state == ProfessionalPlanState.cancelled;

  /// Whether [title] is the card of this plan (case-insensitive, like the web).
  bool isPlan(String title) =>
      hasPlan && name.toLowerCase() == title.toLowerCase();

  /// "Basic plan" for the pricing banner.
  String get planLabel => hasPlan ? '$name plan' : '';

  /// "Basic plan · Active" for the drawer and profile chip.
  String get badgeLabel => hasPlan ? '$name plan · ${state.label}' : '';

  static ProfessionalPlanState _stateOf({
    required String name,
    required String payment,
    required bool isCancelled,
  }) {
    if (name.isEmpty) return ProfessionalPlanState.none;
    if (_expiredPayment.hasMatch(payment)) return ProfessionalPlanState.expired;
    if (_cancelledPayment.hasMatch(payment) || isCancelled) {
      return ProfessionalPlanState.cancelled;
    }
    return ProfessionalPlanState.active;
  }
}
