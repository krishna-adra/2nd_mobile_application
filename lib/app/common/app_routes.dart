/// Route names, the Flutter counterpart of the web app's URL paths.
/// Shared routes live here; each feature declares its own detail routes next
/// to its screens (e.g. `JobsRoutes`).
abstract final class AppRoutes {
  // Auth
  static const splash = '/';
  static const onboarding = '/onboarding';
  static const login = '/login';
  static const forgotPassword = '/forgot-password';
  static const checkEmail = '/check-email';
  static const resetPassword = '/reset-password';
  static const pathway = '/role-selection';
  static const signupAccount = '/signup-new-user';
  static const signupAbout = '/signup-about-you';
  static const signupStory = '/signup-career-story';
  static const signupSuccess = '/signup-success';

  // Signed-in shell (bottom tabs)
  static const home = '/professional-home';

  // Pages reachable from the drawer and header
  static const notifications = '/notifications';
  static const community = '/community';
  static const pricing = '/pricing';
  static const help = '/help';
  static const navi = '/navi';

  /// Routes reachable without a token. Everything else is guarded (web: `ProfAuth`).
  /// The signup steps after the first are public too: the user has no token
  /// until the email is verified.
  static const public = {
    splash,
    onboarding,
    login,
    forgotPassword,
    checkEmail,
    resetPassword,
    pathway,
    signupAccount,
    signupAbout,
    signupStory,
    signupSuccess,
  };

  /// Route for a backend `Registration_status` step that is still to be done
  /// after [completedStep] (web: `/role_selection/professional_signup/<next>`).
  static String? signupRouteAfter(String completedStep) =>
      switch (completedStep) {
        'new_user_signup' => signupAbout,
        'about_you' => signupStory,
        'your_career_story' => signupSuccess,
        _ => null,
      };
}
