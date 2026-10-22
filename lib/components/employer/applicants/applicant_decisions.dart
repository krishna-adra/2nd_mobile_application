import 'package:flutter/material.dart';

import '../../../models/employer/applicant_status.dart';
import '../../../utils/toast.dart';
import 'reject_sheet.dart';
import 'undo_reject_sheet.dart';

/// Sets an applicant's status; returns an error message, or null on success.
typedef StatusSetter = Future<String?> Function(
  ApplicantStatus status, {
  String feedback,
});

/// The Shortlist and Reject flows shared by the list card and the profile
/// page. They follow the web: shortlisting twice undoes it, and a rejected
/// applicant asks for confirmation before the rejection is reverted.
abstract final class ApplicantDecisions {
  static Future<void> toggleShortlist(
    BuildContext context, {
    required ApplicantStatus? current,
    required StatusSetter setStatus,
  }) async {
    if (current == ApplicantStatus.rejected) {
      await UndoRejectSheet.show(
        context,
        onConfirm: () => setStatus(ApplicantStatus.notReviewed),
      );
      return;
    }
    final next = current == ApplicantStatus.shortlisted
        ? ApplicantStatus.notReviewed
        : ApplicantStatus.shortlisted;
    final error = await setStatus(next);
    if (error != null && context.mounted) showToast(context, error);
  }

  static Future<void> toggleReject(
    BuildContext context, {
    required ApplicantStatus? current,
    required String applicantName,
    required List<String> reasons,
    required StatusSetter setStatus,
  }) async {
    if (current == ApplicantStatus.rejected) {
      await UndoRejectSheet.show(
        context,
        onConfirm: () => setStatus(ApplicantStatus.notReviewed),
      );
      return;
    }
    await RejectSheet.show(
      context,
      applicantName: applicantName,
      reasons: reasons,
      onSubmit: (feedback) =>
          setStatus(ApplicantStatus.rejected, feedback: feedback),
    );
  }
}
