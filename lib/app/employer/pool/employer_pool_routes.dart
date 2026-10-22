import 'package:flutter/widgets.dart';

import '../../../models/employer/pool_professional.dart';
import '../employer_routes.dart';
import 'employer_pool_profile_screen.dart';

/// Routes owned by Employer Pool (pool search, filters, profile, invite to apply). Add a case per screen, e.g.
/// `EmployerRoutes.postJob => const PostJobScreen(),`; the registry in
/// `employer_route_registry.dart` already calls this function.
///
/// The full-profile route takes the [PoolProfessional] from the list as its
/// argument, so the header shows at once while the rest loads. Best fit and
/// Invited only know the display id, so a `String` id opens it with an empty
/// summary that the profile call fills in.
Widget? buildEmployerPoolRoute(RouteSettings settings) {
  final args = settings.arguments;
  return switch (settings.name) {
    EmployerRoutes.poolProfile when args is PoolProfessional =>
      EmployerPoolProfileScreen(summary: args),
    EmployerRoutes.poolProfile when args is String && args.isNotEmpty =>
      EmployerPoolProfileScreen(
        summary: PoolProfessional(professionalId: args),
      ),
    _ => null,
  };
}
