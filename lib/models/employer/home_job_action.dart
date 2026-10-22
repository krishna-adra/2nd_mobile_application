import 'home_job_status.dart';
import 'home_post_gate.dart';

/// What the employer can do from a job post's menu.
enum HomeJobAction { view, edit, delete, assign }

/// A menu entry; a disabled one is shown greyed with the reason.
typedef HomeJobActionEntry = ({HomeJobAction action, bool isEnabled});

/// The menu of a job post, as the web's card dropdown builds it: view always;
/// delete for a closed post, edit otherwise; assign on an open post for
/// everyone but recruiters, locked below the Premium plan.
List<HomeJobActionEntry> homeJobActions({
  required HomeJobStatus status,
  required String userRole,
  required String pricingCategory,
}) {
  return [
    (action: HomeJobAction.view, isEnabled: true),
    if (status == HomeJobStatus.closed)
      (action: HomeJobAction.delete, isEnabled: true)
    else
      (action: HomeJobAction.edit, isEnabled: true),
    if (status == HomeJobStatus.opened && !isRecruiterRole(userRole))
      (action: HomeJobAction.assign, isEnabled: canAssignJobs(pricingCategory)),
  ];
}
