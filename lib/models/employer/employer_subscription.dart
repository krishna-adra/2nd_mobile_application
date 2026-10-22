import 'package:intl/intl.dart';

import '../common/user_summary.dart';
import 'employer_plan_status.dart';

final RegExp _expiredPayment = RegExp(
  'expired|unpaid|beta|trial_expired',
  caseSensitive: false,
);
final RegExp _cancelledPayment = RegExp(
  'cancelled|canceled',
  caseSensitive: false,
);
final RegExp _trialPayment = RegExp('trialing', caseSensitive: false);
const String _kDateFormat = 'd MMM yyyy';

/// Where the employer's plan stands. Like the web, only `payment_status`
/// (and `is_cancelled`) decide it; `remaining_days` never turns an active
/// plan into an expired one.
enum EmployerPlanState {
  none('', ''),
  active('Active', 'Active until'),
  trial('Trial', 'Trial ends on'),
  cancelled('Cancelled', 'Ends on'),
  expired('Expired', 'Expired on');

  const EmployerPlanState(this.label, this.datePrefix);

  /// Text of the status chip.
  final String label;

  /// Words before the date in the status line.
  final String datePrefix;
}

/// The plan the employer is on, in one place for the pricing banner, the
/// drawer and the profile: plan name, state, end date and what is left.
class EmployerSubscription {
  const EmployerSubscription({
    required this.plan,
    required this.state,
    this.remainingDays = 0,
    this.jobsLeft,
    this.assistedLeft,
  });

  /// Reads the plan from the account summary (what the web keeps in
  /// `project_log`) and lets the checkout status override it when it knows more.
  factory EmployerSubscription.fromSources({
    UserSummary? summary,
    EmployerPlanStatus? status,
  }) {
    final category = status != null && status.plan.isNotEmpty
        ? status.plan
        : summary?.pricingCategory ?? '';
    final payment = status != null && status.paymentStatus.isNotEmpty
        ? status.paymentStatus
        : summary?.paymentStatus ?? '';
    final days = status?.remainingDays ?? summary?.remainingDays;
    return EmployerSubscription(
      plan: category == 'Basic' ? 'Express' : category,
      state: _stateOf(
        plan: category,
        payment: payment,
        days: days,
        isCancelled: status?.isCancelled ?? summary?.isCancelled ?? false,
      ),
      remainingDays: days ?? 0,
      jobsLeft: status?.jobsLeft,
      assistedLeft: status?.assistedJobsLeft,
    );
  }

  final String plan;
  final EmployerPlanState state;
  final int remainingDays;

  /// Job posts left; null when the checkout status was not loaded.
  final int? jobsLeft;

  /// Assisted searches left; null when the checkout status was not loaded.
  final int? assistedLeft;

  bool get hasPlan => plan.isNotEmpty && state != EmployerPlanState.none;

  /// True while the plan can still be used (active, trial or cancelled but not ended).
  bool get isRunning =>
      state == EmployerPlanState.active ||
      state == EmployerPlanState.trial ||
      state == EmployerPlanState.cancelled;

  DateTime endsOn({DateTime? now}) =>
      (now ?? DateTime.now()).add(Duration(days: remainingDays));

  /// "Active until 11 Oct 2027", "Ends on ...", or just "Expired".
  String statusLine({DateTime? now}) {
    if (state == EmployerPlanState.none) return '';
    if (state == EmployerPlanState.expired) return 'Expired';
    if (remainingDays <= 0) return state.label;
    return '${state.datePrefix} ${DateFormat(_kDateFormat).format(endsOn(now: now))}';
  }

  /// "Premium plan · Active" for the drawer and profile badge.
  String get badgeLabel => hasPlan ? '$plan plan · ${state.label}' : '';

  static EmployerPlanState _stateOf({
    required String plan,
    required String payment,
    required int? days,
    required bool isCancelled,
  }) {
    final lower = payment.toLowerCase();
    if (plan.isEmpty) return EmployerPlanState.none;
    if (_expiredPayment.hasMatch(lower)) return EmployerPlanState.expired;
    if (lower.isEmpty) {
      return (days ?? 0) > 0
          ? EmployerPlanState.active
          : EmployerPlanState.none;
    }
    if (_cancelledPayment.hasMatch(lower) || isCancelled) {
      return EmployerPlanState.cancelled;
    }
    if (_trialPayment.hasMatch(lower)) return EmployerPlanState.trial;
    return EmployerPlanState.active;
  }
}
