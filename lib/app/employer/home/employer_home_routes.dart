import 'package:flutter/material.dart';

import '../../../models/employer/home_job.dart';
import '../../../stylesheet/app_colors.dart';
import '../../professional/agents/navi_screen.dart';
import '../employer_routes.dart';
import 'employer_job_details_screen.dart';

/// Routes owned by Employer Home: the job details page (argument: the
/// [HomeJob] of the tapped card) and Navi, the assistant shared with the
/// professional side but styled for employers (blue messages, stacked replies).
Widget? buildEmployerHomeRoute(RouteSettings settings) {
  final args = settings.arguments;
  return switch (settings.name) {
    EmployerRoutes.jobDetails when args is HomeJob => EmployerJobDetailsScreen(
      job: args,
    ),
    EmployerRoutes.navi => const NaviScreen(
      userBubbleColor: AppColors.primary,
      isStackedReplies: true,
      isSquareInput: false,
    ),
    _ => null,
  };
}
