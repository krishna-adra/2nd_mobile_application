import 'package:flutter/widgets.dart';

import '../../../models/professional/help_video.dart';
import '../../professional/help/help_screen.dart';
import '../../professional/help/help_video_screen.dart';
import '../employer_routes.dart';

/// Routes owned by Employer Help (help videos). The web shares one help page
/// across roles, so these reuse the professional screens with the employer's
/// Navi route and without the support card (board App-Emp-Help). The video
/// page takes a [HelpVideo] as its argument. The registry in
/// `employer_route_registry.dart` already calls this function.
Widget? buildEmployerHelpRoute(RouteSettings settings) =>
    switch (settings.name) {
      EmployerRoutes.help => const HelpScreen(
        naviRoute: EmployerRoutes.navi,
        isSupportShown: false,
      ),
      EmployerRoutes.helpVideo => HelpVideoScreen(
        video: settings.arguments as HelpVideo,
        naviRoute: EmployerRoutes.navi,
      ),
      _ => null,
    };
