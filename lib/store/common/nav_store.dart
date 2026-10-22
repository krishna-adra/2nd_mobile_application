import 'package:flutter/foundation.dart';

/// The five bottom-bar destinations, in display order.
enum MainTab { home, jobs, learn, agents, profile }

/// Which bottom tab is showing. Screens call [select] to jump between tabs
/// (e.g. the home quick action "Jobs"); [jobsSubTab] lets a caller open the
/// Jobs tab on a specific list (0 all, 1 recommended, 2 applied, 3 saved).
class NavStore extends ChangeNotifier {
  MainTab _tab = MainTab.home;
  int _jobsSubTab = 0;

  MainTab get tab => _tab;
  int get jobsSubTab => _jobsSubTab;

  /// Switches tab. Changing tab always resets the Jobs sub-tab to All (web:
  /// `/jobs` redirects to `all_jobs`), unless [jobsSubTab] asks for another.
  void select(MainTab tab, {int? jobsSubTab}) {
    if (tab != _tab) _jobsSubTab = 0;
    _tab = tab;
    if (jobsSubTab != null) _jobsSubTab = jobsSubTab;
    notifyListeners();
  }

  /// Records the Jobs sub-tab the user swiped or tapped to, without touching [tab].
  void setJobsSubTab(int index) {
    if (index == _jobsSubTab) return;
    _jobsSubTab = index;
    notifyListeners();
  }
}
