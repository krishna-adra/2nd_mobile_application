import 'package:flutter/material.dart';

import '../../../app/professional/jobs/jobs_routes.dart';
import '../../../json/professional/agents_json.dart';
import '../../../models/professional/scout_job.dart';
import '../../../utils/external_link.dart';
import '../../../utils/toast.dart';
import 'scout_feedback_sheet.dart';

/// Sends a thumbs up/down for a job and returns an error message or null.
typedef ScoutFeedbackSender = Future<String?> Function(
  ScoutJob job, {
  required String thumb,
  List<String> reasons,
});

const String _kNoLink = 'This job has no link.';
const String _kJobGone = 'This job is no longer available.';
const String _kLinkFailed = 'Could not open the job link.';

/// The 2nd Careers job id a result points to (web: `parseInt(official_apply_link)`);
/// null when it is missing or not a positive number.
int? scoutJobId(ScoutJob job) {
  final id = int.tryParse(job.applyLink.trim());
  return id != null && id > 0 ? id : null;
}

/// Opens a job like the web's "View Job": a 2nd Careers job opens its detail
/// screen (which shows its own message if the job has expired), a partner job
/// opens its link in the browser.
Future<void> openScoutJob(BuildContext context, ScoutJob job) async {
  if (job.isSecondCareers) {
    final id = scoutJobId(job);
    if (id == null) {
      showToast(context, _kJobGone);
      return;
    }
    await Navigator.pushNamed(context, JobsRoutes.detail, arguments: id);
    return;
  }
  if (job.applyLink.trim().isEmpty) {
    showToast(context, _kNoLink);
    return;
  }
  await openUrl(context, job.applyLink, failureMessage: _kLinkFailed);
}

/// Thumbs-up sends straight away; thumbs-down first asks why (web: the "Why?" modal).
Future<void> sendScoutThumb(
  BuildContext context,
  ScoutJob job, {
  required bool isUp,
  required ScoutFeedbackSender send,
}) async {
  var reasons = <String>[];
  if (!isUp) {
    final options = (await AgentsJson.load()).thumbsDownReasons;
    if (!context.mounted) return;
    final chosen = await ScoutFeedbackSheet.show(
      context,
      reasons: options,
      initial: job.thumbReasons,
    );
    if (chosen == null) return;
    reasons = chosen;
  }
  final error = await send(
    job,
    thumb: isUp ? thumbUpValue : thumbDownValue,
    reasons: reasons,
  );
  if (error != null && context.mounted) showToast(context, error);
}
