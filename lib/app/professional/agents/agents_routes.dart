import 'package:flutter/widgets.dart';

import '../../../models/professional/resume_builder/resume_builder_args.dart';
import '../../../models/professional/scout_past_search.dart';
import '../../common/app_routes.dart';
import 'job_scout_screen.dart';
import 'navi_screen.dart';
import 'resume_builder_screen.dart';
import 'resume_history_screen.dart';
import 'resume_private_details_screen.dart';
import 'resume_templates_screen.dart';
import 'scout_past_searches_screen.dart';
import 'scout_saved_screen.dart';
import 'scout_search_results_screen.dart';

/// Route names owned by Agents (Job Scout) and Navi.
abstract final class AgentsRoutes {
  static const jobScout = '/agents/job-scout';
  static const pastSearches = '/agents/job-scout/past-searches';
  static const savedJobs = '/agents/job-scout/saved';

  /// Takes a [ScoutPastSearch] as its argument.
  static const searchResults = '/agents/job-scout/results';

  /// 2C Resume Builder (Navi). Optional [ResumeBuilderArgs]: the Apply Job
  /// flow passes the job to customise a resume for; the screen pops with a
  /// [ResumeBuilderResult] when the user taps "Apply with this Customised
  /// Resume". Without arguments it opens as from the Agents tab.
  static const resumeBuilder = '/agents/resume-builder';

  /// Previous conversations with Navi; pops `true` after one was reopened.
  static const resumeHistory = '/agents/resume-builder/history';

  /// Resume looks (templates); takes [ResumeTemplatesArgs], pops the chosen key.
  static const resumeTemplates = '/agents/resume-builder/templates';

  /// Notice period and expected pay range.
  static const resumePrivateDetails = '/agents/resume-builder/private-details';
}

/// Routes owned by Agents (Job Scout) and Navi.
/// Returns null when [settings] is not one of them.
Widget? buildAgentsRoute(RouteSettings settings) {
  final args = settings.arguments;
  return switch (settings.name) {
    AgentsRoutes.jobScout => const JobScoutScreen(),
    AgentsRoutes.pastSearches => const ScoutPastSearchesScreen(),
    AgentsRoutes.savedJobs => const ScoutSavedScreen(),
    AgentsRoutes.searchResults when args is ScoutPastSearch =>
      ScoutSearchResultsScreen(search: args),
    AgentsRoutes.resumeBuilder => ResumeBuilderScreen(
      args: args is ResumeBuilderArgs ? args : const ResumeBuilderArgs(),
    ),
    AgentsRoutes.resumeHistory => const ResumeHistoryScreen(),
    AgentsRoutes.resumeTemplates when args is ResumeTemplatesArgs =>
      ResumeTemplatesScreen(args: args),
    AgentsRoutes.resumePrivateDetails => const ResumePrivateDetailsScreen(),
    AppRoutes.navi => const NaviScreen(),
    _ => null,
  };
}
