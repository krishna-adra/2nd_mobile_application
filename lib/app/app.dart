import 'package:flutter/material.dart';

import '../json/common/auth_json.dart';
import '../services/common/deep_link_service.dart';
import '../stylesheet/app_theme.dart';
import 'employer/employer_route_registry.dart';
import 'employer/employer_routes.dart';
import 'professional/agents/agents_routes.dart';
import 'common/app_routes.dart';
import 'common/app_scroll_behavior.dart';
import 'auth/check_email_screen.dart';
import 'auth/forgot_password_screen.dart';
import 'auth/login_screen.dart';
import 'auth/onboarding_screen.dart';
import 'auth/pathway_screen.dart';
import 'auth/reset_password_screen.dart';
import 'auth/signup_about_screen.dart';
import 'auth/signup_account_screen.dart';
import 'auth/signup_story_screen.dart';
import 'auth/signup_success_screen.dart';
import 'auth/splash_screen.dart';
import 'common/auth_guard.dart';
import 'professional/jobs/jobs_routes.dart';
import 'professional/learn/learn_routes.dart';
import 'common/not_found_screen.dart';
import 'professional/profile/profile_routes.dart';
import 'professional/shell/main_shell.dart';

/// Root widget: theme plus the named-route table with the auth guard.
class SecondCareersApp extends StatelessWidget {
  const SecondCareersApp({super.key, required this.authData, this.deepLinks, this.navigatorKey});

  final AuthJson authData;

  /// Opens shared web links inside the app; it observes the navigator.
  final DeepLinkService? deepLinks;
  final GlobalKey<NavigatorState>? navigatorKey;

  Widget? _authRoute(RouteSettings settings) => switch (settings.name) {
    AppRoutes.splash => const SplashScreen(),
    AppRoutes.onboarding => const OnboardingScreen(),
    AppRoutes.login => const LoginScreen(),
    AppRoutes.forgotPassword => const ForgotPasswordScreen(),
    AppRoutes.checkEmail => CheckEmailScreen(
      email: settings.arguments as String? ?? '',
    ),
    AppRoutes.resetPassword => ResetPasswordScreen(
      email: settings.arguments as String? ?? '',
    ),
    AppRoutes.pathway => const PathwayScreen(),
    AppRoutes.signupAccount => const SignupAccountScreen(),
    AppRoutes.signupAbout => SignupAboutScreen(genders: authData.genders),
    AppRoutes.signupStory => SignupStoryScreen(data: authData),
    AppRoutes.signupSuccess => SignupSuccessScreen(tips: authData.successTips),
    AppRoutes.home => const MainShell(),
    _ => null,
  };

  Route<dynamic> _onGenerateRoute(RouteSettings settings) {
    final name = settings.name ?? AppRoutes.splash;
    final builders = [
      _authRoute,
      buildProfileRoute,
      buildJobsRoute,
      buildLearnRoute,
      buildAgentsRoute,
      buildEmployerRoute,
    ];

    Widget page = const NotFoundScreen();
    for (final build in builders) {
      final built = build(settings);
      if (built != null) {
        page = built;
        break;
      }
    }
    if (!AppRoutes.public.contains(name) &&
        !EmployerRoutes.public.contains(name) &&
        page is! NotFoundScreen) {
      page = AuthGuard(routeName: name, child: page);
    }
    return MaterialPageRoute<void>(builder: (_) => page, settings: settings);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '2nd Careers',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      scrollBehavior: const AppScrollBehavior(),
      navigatorKey: navigatorKey,
      navigatorObservers: [?deepLinks],
      onGenerateRoute: _onGenerateRoute,
    );
  }
}
