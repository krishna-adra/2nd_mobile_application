import 'package:flutter/widgets.dart';

import 'applicants/employer_applicants_routes.dart';
import 'auth/employer_auth_routes.dart';
import 'employer_routes.dart';
import 'help/employer_help_routes.dart';
import 'home/employer_home_routes.dart';
import 'notifications/employer_notifications_routes.dart';
import 'pool/employer_pool_routes.dart';
import 'post_job/employer_post_job_routes.dart';
import 'pricing/employer_pricing_routes.dart';
import 'profile/employer_profile_routes.dart';
import 'shell/employer_shell.dart';

/// One route builder per employer area. Each agent edits only its own file in
/// `app/employer/<area>/`; this list is complete and rarely changes.
const List<Widget? Function(RouteSettings)> employerRouteBuilders = [
  buildEmployerAuthRoute,
  buildEmployerHomeRoute,
  buildEmployerPostJobRoute,
  buildEmployerApplicantsRoute,
  buildEmployerPoolRoute,
  buildEmployerProfileRoute,
  buildEmployerPricingRoute,
  buildEmployerHelpRoute,
  buildEmployerNotificationsRoute,
];

/// Resolves an employer route name to its screen, or null when it is not an
/// employer route or has no screen yet.
Widget? buildEmployerRoute(RouteSettings settings) {
  if (settings.name == EmployerRoutes.home) return const EmployerShell();
  for (final build in employerRouteBuilders) {
    final page = build(settings);
    if (page != null) return page;
  }
  return null;
}
