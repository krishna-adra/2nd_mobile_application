import 'package:flutter/foundation.dart';

/// The employer bottom-bar destinations, in display order (web header: Home,
/// Applicants, Pool; Me is the organisation profile).
enum EmployerTab { home, applicants, pool, profile }

/// A job post the Applicants tab should open on: the web's
/// `/employer/candidates?job={job_id, status}`. [status] is the backend
/// value (`opened`, `closed`, `paused`) or its label.
typedef ApplicantsJobFocus = ({String jobId, String status});

/// Which employer tab is showing. Screens call [select] to jump between tabs.
class EmployerNavStore extends ChangeNotifier {
  EmployerTab _tab = EmployerTab.home;
  ApplicantsJobFocus? _applicantsJob;

  EmployerTab get tab => _tab;

  /// The job a "View applicants" tap asked for, until the Applicants tab
  /// takes it with [takeApplicantsJob].
  ApplicantsJobFocus? get applicantsJob => _applicantsJob;

  /// Opens the Applicants tab filtered to one job (Home card button).
  void openApplicantsFor({required String jobId, required String status}) {
    _applicantsJob = (jobId: jobId, status: status);
    _tab = EmployerTab.applicants;
    notifyListeners();
  }

  /// Returns the requested job once and forgets it.
  ApplicantsJobFocus? takeApplicantsJob() {
    final job = _applicantsJob;
    _applicantsJob = null;
    return job;
  }

  void select(EmployerTab tab) {
    if (tab == _tab) return;
    _tab = tab;
    notifyListeners();
  }
}
