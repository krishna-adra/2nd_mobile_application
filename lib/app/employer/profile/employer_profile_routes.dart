import 'package:flutter/widgets.dart';

import 'employer_edit_about_screen.dart';
import 'employer_edit_org_screen.dart';

/// Route names local to Employer Profile (the edit pages opened from the Me tab).
abstract final class EmployerProfileRoutes {
  static const editOrganisation = '/employer-profile-edit-organisation';
  static const editAbout = '/employer-profile-edit-about';
}

/// Routes owned by Employer Profile (organisation profile and hiring team). Add a case per screen, e.g.
/// `EmployerRoutes.postJob => const PostJobScreen(),`; the registry in
/// `employer_route_registry.dart` already calls this function.
Widget? buildEmployerProfileRoute(RouteSettings settings) =>
    switch (settings.name) {
      EmployerProfileRoutes.editOrganisation => const EmployerEditOrgScreen(),
      EmployerProfileRoutes.editAbout => const EmployerEditAboutScreen(),
      _ => null,
    };
