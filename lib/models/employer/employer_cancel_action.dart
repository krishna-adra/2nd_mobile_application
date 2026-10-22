import 'package:intl/intl.dart';

import 'employer_plan_status.dart';

const String _kDateFormat = 'd MMM yyyy';
const String _kExpress = 'express';

/// How the "Cancel subscription" button of a plan looks.
enum EmployerCancelState {
  /// Not shown (another plan, no days left, lapsed plan).
  hidden,

  /// Shown and tappable.
  available,

  /// Cancel request in flight: shown with a spinner, not tappable.
  cancelling,

  /// Already cancelled: disabled, the plan runs on until the period ends.
  cancelled,

  /// Express is a one-time fee, so there is nothing to cancel.
  oneTime,
}

/// What the cancel button of a plan shows (web: `PricingCard`, the
/// `show_subscription_cancellation_button` block). The web shows it on the
/// plan the employer is on, while days are left and the plan has not lapsed,
/// never on Express; it reads "Subscription Cancelled" and ignores taps once
/// `is_cancelled` is `Y`. The one-time state is app only: the web hides the
/// button on Express, the app explains why it is missing.
class EmployerCancelAction {
  const EmployerCancelAction({
    required this.state,
    required this.label,
    this.note = '',
  });

  final EmployerCancelState state;
  final String label;

  /// Explanation under a disabled button; empty for none.
  final String note;

  bool get isVisible => state != EmployerCancelState.hidden;

  bool get isEnabled => state == EmployerCancelState.available;

  bool get isLoading => state == EmployerCancelState.cancelling;

  static const EmployerCancelAction hidden = EmployerCancelAction(
    state: EmployerCancelState.hidden,
    label: '',
  );

  factory EmployerCancelAction.forPlan({
    required EmployerPlanStatus status,
    required String planTitle,
    required String currentPlan,
    bool isCancelling = false,
    DateTime? now,
  }) {
    final isActivePlan =
        currentPlan.isNotEmpty &&
        planTitle.toLowerCase() == currentPlan.toLowerCase();
    if (!isActivePlan || status.remainingDays <= 0 || status.isExpired) {
      return hidden;
    }
    if (planTitle.toLowerCase() == _kExpress) {
      return const EmployerCancelAction(
        state: EmployerCancelState.oneTime,
        label: 'Cancel subscription',
        note: 'Cancel not available for one-time plans.',
      );
    }
    if (status.isCancelled) {
      final until = DateFormat(_kDateFormat).format(
        (now ?? DateTime.now()).add(Duration(days: status.remainingDays)),
      );
      return EmployerCancelAction(
        state: EmployerCancelState.cancelled,
        label: 'Subscription cancelled',
        note: 'Your plan stays active until $until and will not renew.',
      );
    }
    if (isCancelling) {
      return const EmployerCancelAction(
        state: EmployerCancelState.cancelling,
        label: 'Cancelling…',
      );
    }
    return const EmployerCancelAction(
      state: EmployerCancelState.available,
      label: 'Cancel subscription',
    );
  }
}
