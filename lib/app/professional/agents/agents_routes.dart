import 'package:flutter/widgets.dart';

import '../../../models/professional/scout_past_search.dart';
import '../../common/app_routes.dart';
import 'job_scout_screen.dart';
import 'navi_screen.dart';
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
    AppRoutes.navi => const NaviScreen(),
    _ => null,
  };
}
