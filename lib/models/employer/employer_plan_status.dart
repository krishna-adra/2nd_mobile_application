import 'package:intl/intl.dart';

import '../common/json_read.dart';
import '../common/user_summary.dart';
import 'employer_currency.dart';

final RegExp _livePayment = RegExp(
  'active|trialing|cancelled|canceled',
  caseSensitive: false,
);
final RegExp _expiredPayment = RegExp(
  'expired|unpaid|beta|trial_expired',
  caseSensitive: false,
);
final RegExp _freePlan = RegExp('free', caseSensitive: false);
const String _yes = 'Y';
const Set<String> _stripeFlags = {'yes', 'y'};

String _firstText(Map<String, dynamic> json, List<String> keys) {
  for (final key in keys) {
    final text = readString(json, key);
    if (text.isNotEmpty) return text;
  }
  return '';
}

/// The employer's plan state from `/get_checkout_status` (web: the plan
/// fields kept in `project_log`).
class EmployerPlanStatus {
  const EmployerPlanStatus({
    this.country = '',
    this.email = '',
    this.plan = '',
    this.paymentStatus = '',
    this.remainingDays = 0,
    this.isCancelled = false,
    this.isTrialStarted = false,
    this.assistedJobsLeft = 0,
    this.jobsLeft = 0,
    this.paidWithStripe = false,
    this.hasRemainingDays = true,
  });

  factory EmployerPlanStatus.fromJson(Map<String, dynamic> json) =>
      EmployerPlanStatus(
        country: readString(json, 'country'),
        email: readString(json, 'email_id'),
        plan: _firstText(json, const ['product_plan', 'pricing_category']),
        paymentStatus: readString(json, 'payment_status'),
        remainingDays: readInt(json, 'remaining_days'),
        isCancelled: readString(json, 'is_cancelled').toUpperCase() == _yes,
        isTrialStarted:
            readString(json, 'is_trial_started').toUpperCase() == _yes,
        assistedJobsLeft: readInt(json, 'assisted_jobs_left'),
        jobsLeft: readInt(json, 'no_of_jobs'),
        paidWithStripe: _stripeFlags.contains(
          readString(json, 'from_stripe').toLowerCase(),
        ),
        hasRemainingDays: json.containsKey('remaining_days'),
      );

  final String country;
  final String email;

  /// Plan name as the backend stores it; the web shows "Basic" as "Express".
  final String plan;
  final String paymentStatus;
  final int remainingDays;
  final bool isCancelled;
  final bool isTrialStarted;
  final int assistedJobsLeft;
  final int jobsLeft;

  /// Accounts that first paid through Stripe keep using it, even in India.
  final bool paidWithStripe;

  /// False when the backend left `remaining_days` out of the answer.
  final bool hasRemainingDays;

  EmployerCurrency get currency => EmployerCurrency.forCountry(country);

  bool get isIndian => currency == EmployerCurrency.inr;

  String get gateway => paidWithStripe || !isIndian ? 'stripe' : 'razorpay';

  /// Whether the employer is on the Free plan (web: `/free/i.test(pricing_category)`).
  bool get isFreePlan => _freePlan.hasMatch(plan);

  bool get isExpired => _expiredPayment.hasMatch(paymentStatus);

  bool get isLive => _livePayment.hasMatch(paymentStatus) && remainingDays > 0;

  /// Whether a plan change should warn that unused posts and assisted
  /// searches do not carry over (web: `change_subscription_warning`).
  bool get hasUnusedAllowance =>
      remainingDays > 0 && (assistedJobsLeft > 0 || jobsLeft > 0);

  /// The plan name shown to the user ("Basic" is sold as "Express").
  String get displayPlan => plan == 'Basic'
      ? 'Express'
      : isFreePlan
      ? 'Free'
      : plan;

  /// The notice at the top of the pricing page, or null without a plan.
  String? bannerText({DateTime? now}) {
    if (plan.isEmpty) return null;
    if (isLive) {
      final until = DateFormat('d MMM yyyy')
          .format((now ?? DateTime.now()).add(Duration(days: remainingDays)));
      return isCancelled
          ? 'Your $displayPlan plan is cancelled and ends on $until'
          : 'You’re on $displayPlan, active until $until';
    }
    return isExpired ? 'Your $displayPlan plan has expired' : null;
  }

  /// Fills what the answer left out from the account summary, as the web
  /// does when it merges both into `project_log`.
  EmployerPlanStatus withFallback(UserSummary? summary) {
    if (summary == null) return this;
    return EmployerPlanStatus(
      country: summary.country.isNotEmpty ? summary.country : country,
      email: email.isEmpty ? summary.email : email,
      plan: plan.isEmpty ? summary.pricingCategory : plan,
      paymentStatus: paymentStatus.isEmpty
          ? summary.paymentStatus
          : paymentStatus,
      remainingDays: hasRemainingDays
          ? remainingDays
          : summary.remainingDays ?? 0,
      isCancelled: isCancelled,
      isTrialStarted: isTrialStarted,
      assistedJobsLeft: assistedJobsLeft,
      jobsLeft: jobsLeft,
      paidWithStripe: paidWithStripe,
    );
  }

  EmployerPlanStatus copyWith({bool? isCancelled}) => EmployerPlanStatus(
    country: country,
    email: email,
    plan: plan,
    paymentStatus: paymentStatus,
    remainingDays: remainingDays,
    isCancelled: isCancelled ?? this.isCancelled,
    isTrialStarted: isTrialStarted,
    assistedJobsLeft: assistedJobsLeft,
    jobsLeft: jobsLeft,
    paidWithStripe: paidWithStripe,
  );
}
