import 'package:flutter/widgets.dart';

import '../employer_routes.dart';
import 'employer_signup_account_screen.dart';
import 'employer_signup_details_screen.dart';
import 'employer_signup_success_screen.dart';

/// Routes owned by Employer Auth (employer signup steps (web: employer_signup)).
/// The registry in `employer_route_registry.dart` already calls this function.
Widget? buildEmployerAuthRoute(RouteSettings settings) =>
    switch (settings.name) {
      EmployerRoutes.signupAccount => const EmployerSignupAccountScreen(),
      EmployerRoutes.signupDetails => const EmployerSignupDetailsScreen(),
      EmployerRoutes.signupSuccess => const EmployerSignupSuccessScreen(),
      _ => null,
    };
