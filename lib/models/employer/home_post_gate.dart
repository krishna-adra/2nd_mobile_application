final RegExp _beta = RegExp('beta', caseSensitive: false);
final RegExp _blockedPayment = RegExp(
  'trialing|cancelled|canceled|incomplete|unpaid',
  caseSensitive: false,
);
final RegExp _paidPlan = RegExp(
  'free|basic|premium|platinum',
  caseSensitive: false,
);
final RegExp _freePlan = RegExp('free', caseSensitive: false);
final RegExp _highPlan = RegExp('premium|platinum', caseSensitive: false);
final RegExp _basicPlan = RegExp('basic', caseSensitive: false);
final RegExp _recruiter = RegExp('recruiter', caseSensitive: false);

/// What "Post a job" does for the signed-in employer.
enum PostJobGate {
  /// Open the post-a-job form.
  allowed,

  /// The plan cannot post (beta, unpaid, lapsed): offer the pricing page.
  upgrade,

  /// A live plan with no posts left: offer the pricing page.
  noPostsLeft,

  /// A recruiter cannot buy posts: tell them to ask the admin or owner.
  contactAdmin,
}

/// Web `post_new_job` in `app/(routes)/employer/home/page.js`. [remainingDays]
/// is null when the backend does not send it, which counts as "plan running".
PostJobGate postJobGate({
  required String pricingCategory,
  required String paymentStatus,
  required String userRole,
  required int jobsLeft,
  int? remainingDays,
}) {
  final days = remainingDays ?? 1;
  final blocked =
      _beta.hasMatch(pricingCategory) ||
      _blockedPayment.hasMatch(paymentStatus) ||
      (_freePlan.hasMatch(pricingCategory) && (days <= 0 || jobsLeft <= 0)) ||
      (days <= 0 && _highPlan.hasMatch(pricingCategory));
  if (blocked || !_paidPlan.hasMatch(pricingCategory)) {
    return PostJobGate.upgrade;
  }

  final isRecruiter = _recruiter.hasMatch(userRole);
  if ((days <= 0 || jobsLeft <= 0) && isRecruiter) {
    return PostJobGate.contactAdmin;
  }
  if (days > 0 && jobsLeft <= 0 && !isRecruiter) {
    return PostJobGate.noPostsLeft;
  }
  final canPost =
      (days > 0 && jobsLeft > 0) ||
      (jobsLeft > 0 && _basicPlan.hasMatch(pricingCategory));
  return canPost ? PostJobGate.allowed : PostJobGate.upgrade;
}

/// Web: Assign job is offered only on Premium and Platinum plans.
bool canAssignJobs(String pricingCategory) =>
    _highPlan.hasMatch(pricingCategory);

/// Web: recruiters cannot hand jobs to other users.
bool isRecruiterRole(String userRole) => _recruiter.hasMatch(userRole);
