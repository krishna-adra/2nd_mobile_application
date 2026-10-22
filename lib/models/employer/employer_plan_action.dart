import 'employer_plan_status.dart';

const int _kLastDays = 7;
final RegExp _subscribedStatus = RegExp(
  'active|trialing',
  caseSensitive: false,
);
final RegExp _keptStatus = RegExp(
  'active|cancelled|canceled',
  caseSensitive: false,
);
final RegExp _cancelledStatus = RegExp(
  'cancelled|canceled',
  caseSensitive: false,
);

/// What a plan's call to action shows (web: `PricingCard` button logic).
class EmployerPlanAction {
  const EmployerPlanAction({
    required this.label,
    required this.isEnabled,
    required this.isCurrent,
  });

  final String label;
  final bool isEnabled;

  /// True for the plan the employer is on right now.
  final bool isCurrent;

  /// Port of the web rules. [planTitles] is the display order of the plans
  /// (Express, Premium, Platinum); [currentPlan] the plan the employer is on.
  factory EmployerPlanAction.forPlan({
    required EmployerPlanStatus status,
    required String planTitle,
    required List<String> planTitles,
    required String currentPlan,
  }) {
    final isActivePlan = planTitle.toLowerCase() == currentPlan.toLowerCase();
    final payment = status.paymentStatus;
    final isSubscribed = _subscribedStatus.hasMatch(payment) && isActivePlan;
    const subscribe = EmployerPlanAction(
      label: 'Subscribe',
      isEnabled: true,
      isCurrent: false,
    );
    const subscribed = EmployerPlanAction(
      label: 'Subscribed',
      isEnabled: false,
      isCurrent: true,
    );

    if (status.remainingDays <= _kLastDays || status.isExpired) {
      final keeps =
          _keptStatus.hasMatch(payment) &&
          isActivePlan &&
          status.remainingDays > 0;
      return keeps ? subscribed : subscribe;
    }
    if (_cancelledStatus.hasMatch(payment) && isActivePlan) return subscribed;
    if (isSubscribed) return subscribed;
    final upgrade =
        planTitles.indexOf(planTitle) - planTitles.indexOf(currentPlan);
    final blocked = !status.isCancelled && upgrade <= 0;
    return EmployerPlanAction(
      label: 'Subscribe',
      isEnabled: !blocked,
      isCurrent: false,
    );
  }
}

/// Whether buying [planTitle] moves a running plan up (Express < Premium <
/// Platinum). The web keeps the label "Subscribe"; the app words it "Upgrade".
bool isEmployerUpgrade({
  required EmployerPlanStatus status,
  required String planTitle,
  required List<String> planTitles,
  required String currentPlan,
}) {
  final from = planTitles.indexOf(currentPlan);
  return currentPlan.isNotEmpty &&
      !status.isExpired &&
      status.remainingDays > 0 &&
      from >= 0 &&
      planTitles.indexOf(planTitle) > from;
}
