import '../../models/common/session.dart';
import '../../models/common/user_role.dart';
import '../employer/employer_routes.dart';
import 'app_routes.dart';

/// The signed-in landing page of [role].
String homeRouteFor(UserRole role) =>
    role == UserRole.employer ? EmployerRoutes.home : AppRoutes.home;

/// The role a route belongs to, or null for routes both roles may open
/// (auth pages, shared pages).
UserRole? roleOfRoute(String name) {
  if (name.startsWith(EmployerRoutes.prefix)) return UserRole.employer;
  if (name == AppRoutes.home) return UserRole.professional;
  return null;
}

/// Where to go once [session] is signed in and any unfinished signup is out of
/// the way: employers without a plan go to pricing (web `requiresUpgrade`),
/// then the page the user [wanted] before login when it suits their role,
/// else the role's home.
String landingRoute(Session session, {String? wanted}) {
  final role = session.userRole;
  if (session.needsEmployerUpgrade) return EmployerRoutes.pricing;
  final wantedRole = wanted == null ? null : roleOfRoute(wanted);
  if (wanted != null && (wantedRole == null || wantedRole == role)) {
    return wanted;
  }
  return homeRouteFor(role);
}
