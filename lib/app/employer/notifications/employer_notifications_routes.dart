import 'package:flutter/widgets.dart';

import '../employer_routes.dart';
import 'employer_notifications_screen.dart';

/// Routes owned by Employer Notifications: the notification list.
Widget? buildEmployerNotificationsRoute(RouteSettings settings) =>
    switch (settings.name) {
      EmployerRoutes.notifications => const EmployerNotificationsScreen(),
      _ => null,
    };
