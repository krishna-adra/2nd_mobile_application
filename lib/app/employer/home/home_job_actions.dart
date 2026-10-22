import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../components/employer/home/home_assign_sheet.dart';
import '../../../components/employer/home/home_close_sheet.dart';
import '../../../components/employer/home/home_delete_dialog.dart';
import '../../../components/employer/home/home_job_menu_sheet.dart';
import '../../../components/employer/home/home_radio_sheet.dart';
import '../../../components/employer/home/home_upgrade_dialog.dart';
import '../../../models/employer/home_job.dart';
import '../../../models/employer/home_job_action.dart';
import '../../../models/employer/home_job_status.dart';
import '../../../models/employer/home_post_gate.dart';
import '../../../store/common/user_store.dart';
import '../../../store/employer/employer_home_store.dart';
import '../../../store/employer/employer_nav_store.dart';
import '../../../utils/toast.dart';
import '../employer_routes.dart';

const String _kPausedNotice =
    'Candidates will not be able to apply while this post is paused.';

/// The flows behind the Home tab and the job details page: post a job, the
/// job menu, status changes, closing, assigning and deleting. Each call shows
/// its own toast when something goes wrong.
abstract final class HomeJobActions {
  /// "Post a job": opens the form, or the upgrade prompt when the plan cannot post.
  static Future<void> postJob(BuildContext context) async {
    final summary = context.read<UserStore>().summary;
    final dashboard = context.read<EmployerHomeStore>().dashboard;
    final gate = postJobGate(
      pricingCategory: summary?.pricingCategory ?? '',
      paymentStatus: summary?.paymentStatus ?? '',
      userRole: summary?.userRole ?? '',
      remainingDays: summary?.remainingDays,
      jobsLeft: dashboard?.jobsLeft ?? 0,
      isUnlimited:
          (dashboard?.isUnlimitedJobs ?? false) ||
          (summary?.isUnlimitedJobs ?? false),
    );
    if (gate == PostJobGate.allowed) {
      await Navigator.pushNamed(context, EmployerRoutes.postJob);
      if (context.mounted) await context.read<EmployerHomeStore>().refresh();
      return;
    }
    final wantsUpgrade = await HomeUpgradeDialog.show(context, gate);
    if (wantsUpgrade == true && context.mounted) {
      await Navigator.pushNamed(context, EmployerRoutes.pricing);
    }
  }

  /// Opens the job's menu and runs the chosen action. Returns true when the
  /// job no longer exists (deleted), so a details page can close itself.
  static Future<bool> openMenu(
    BuildContext context,
    HomeJob job, {
    bool includeView = true,
  }) async {
    final summary = context.read<UserStore>().summary;
    final entries =
        homeJobActions(
              status: job.status,
              userRole: summary?.userRole ?? '',
              pricingCategory: summary?.pricingCategory ?? '',
            )
            .where((entry) => includeView || entry.action != HomeJobAction.view)
            .toList();
    final action = await HomeJobMenuSheet.show(
      context,
      job: job,
      entries: entries,
    );
    if (action == null || !context.mounted) return false;
    switch (action) {
      case HomeJobAction.view:
        await Navigator.pushNamed(
          context,
          EmployerRoutes.jobDetails,
          arguments: job,
        );
      case HomeJobAction.edit:
        await editJob(context, job);
      case HomeJobAction.assign:
        await _assign(context, job);
      case HomeJobAction.delete:
        return deleteJob(context, job);
    }
    return false;
  }

  /// Opens the post-a-job form on [job] in edit mode, then refreshes the list.
  static Future<void> editJob(BuildContext context, HomeJob job) async {
    await Navigator.pushNamed(
      context,
      EmployerRoutes.postJob,
      arguments: job.id,
    );
    if (context.mounted) await context.read<EmployerHomeStore>().refresh();
  }

  /// Opens the Applicants tab on this job (web: `/employer/candidates?job=...`).
  static void viewApplicants(BuildContext context, HomeJob job) {
    // The web passes the status chip the Home list is filtered by (not a per-job field).
    final status = context.read<EmployerHomeStore>().status;
    context.read<EmployerNavStore>().openApplicantsFor(
      jobId: job.id,
      status: status.label,
    );
    Navigator.popUntil(context, (route) => route.isFirst);
  }

  /// The status sheet; Closed goes on to the close questions. Returns true
  /// when the job left the current list.
  static Future<bool> changeStatus(BuildContext context, HomeJob job) async {
    final store = context.read<EmployerHomeStore>();
    final json = store.json;
    if (json == null || !job.status.canChange) return false;
    final picked = await HomeRadioSheet.show(
      context,
      title: 'Change job status',
      subtitle: job.title,
      options: json.statusOptions,
      selected: job.status.apiValue,
      confirmLabel: 'Confirm change',
      hasCancel: true,
      noticeFor: (value) =>
          value == HomeJobStatus.paused.apiValue ? _kPausedNotice : null,
    );
    if (picked == null || picked == job.status.apiValue || !context.mounted) {
      return false;
    }
    final next = HomeJobStatus.fromApi(picked);
    if (next == HomeJobStatus.closed) return closeJob(context, job);
    final error = await store.changeStatus(job, next);
    if (error != null && context.mounted) showToast(context, error);
    return error == null;
  }

  /// The close questions; true once the job is closed.
  static Future<bool> closeJob(BuildContext context, HomeJob job) async {
    final store = context.read<EmployerHomeStore>();
    final closed = await HomeCloseSheet.show(
      context,
      job: job,
      loadCandidates: () => store.closeCandidates(job),
      onSubmit: (answer) => store.closeJob(
        job,
        isRoleFilled: answer.isRoleFilled,
        candidateIds: answer.candidateIds,
        feedback: answer.feedback,
      ),
    );
    return closed == true;
  }

  static Future<void> _assign(BuildContext context, HomeJob job) {
    final store = context.read<EmployerHomeStore>();
    return HomeAssignSheet.show(
      context,
      job: job,
      onSubmit: (assignee, confirmed) =>
          store.assignJob(job, assignee, isConfirmed: confirmed),
    );
  }

  /// Asks, then deletes a closed job; true once it is gone.
  static Future<bool> deleteJob(BuildContext context, HomeJob job) async {
    if (await HomeDeleteDialog.show(context) != true || !context.mounted) {
      return false;
    }
    final error = await context.read<EmployerHomeStore>().deleteJob(job);
    if (error != null && context.mounted) showToast(context, error);
    return error == null;
  }
}
