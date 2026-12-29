/// Route names of the employer side, the counterpart of the web's
/// `/employer/...` and `/role_selection/employer_signup/...` paths. Every name
/// is prefixed `/employer-` so the guard can tell the roles apart. Feature
/// agents add their own extra detail routes next to their screens; the names
/// below are the shared ones. A name without a screen yet shows the not-found
/// page.
abstract final class EmployerRoutes {
  /// Prefix shared by every employer route.
  static const prefix = '/employer-';

  // Signup (web: /role_selection/employer_signup/...)
  static const signupAccount = '/employer-signup-new-user';
  static const signupDetails = '/employer-signup-account-details';
  static const signupSuccess = '/employer-signup-success';

  // Signed-in shell (bottom tabs: Home, Applicants, Pool, Me)
  static const home = '/employer-home';

  // Home and job posts
  static const postJob = '/employer-post-job';
  static const jobDetails = '/employer-job-details';

  // Applicants
  static const applicantDetail = '/employer-applicant-detail';
  static const bestFitApplicants = '/employer-applicants-best-fit';
  static const invitedApplicants = '/employer-applicants-invited';

  // Pool
  static const poolProfile = '/employer-pool-profile';

  // Pages reachable from the drawer and header
  static const notifications = '/employer-notifications';
  static const pricing = '/employer-pricing';
  static const checkout = '/employer-pricing-checkout';
  static const help = '/employer-help';
  static const helpVideo = '/employer-help-video';
  static const navi = '/employer-navi';

  // Payment (web: /checkout_success and /checkout_failure)
  static const paymentWebView = '/employer-payment';
  static const paymentSuccess = '/employer-payment-success';
  static const paymentFailure = '/employer-payment-failure';

  /// Free plan started (web: `/checkout_success?employer_free_plan=true`).
  static const freePlanSuccess = '/employer-free-plan-success';

  /// Routes reachable without a token.
  static const public = {signupAccount, signupDetails, signupSuccess};

  /// Route for a backend `Registration_status` step that is still to be done
  /// after [completedStep] (web: `employer_registration_steps`).
  static String? signupRouteAfter(String completedStep) =>
      switch (completedStep) {
        'new_user_signup' => signupDetails,
        _ => null,
      };
}
