import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../components/professional/jobs/job_apply_sheet.dart';
import '../../../components/professional/jobs/job_feedback_sheet.dart';
import '../../../json/professional/jobs_json.dart';
import '../../../models/professional/job.dart';
import '../../../store/professional/job_detail_store.dart';
import '../../../store/professional/jobs_store.dart';
import '../../../store/common/user_store.dart';
import '../../../utils/external_link.dart';
import '../../../utils/share_link.dart';
import '../../../utils/toast.dart';
import 'jobs_routes.dart';

const String _notInterestedAction = 'not_interested';
const Set<String> _webSchemes = {'http', 'https'};

/// Save, apply, share and "not interested" flows shared by the job list, the
/// job detail and the Home "Latest jobs" strip. Each call shows its own toast.
abstract final class JobActions {
  static Future<JobsJson> _statics(BuildContext context) async =>
      context.read<JobsStore>().statics ?? await JobsJson.load();

  /// Saves a job (save-only, like the web). A job opened from Recommended
  /// ([fromRecommended], default: the job's own recommendation) first asks the
  /// good-match question. Toasts the backend's message.
  static Future<void> save(
    BuildContext context,
    Job job, {
    bool? fromRecommended,
  }) async {
    final store = context.read<JobDetailStore>();
    var current = store.job(job.id) ?? job;
    if (current.isSaved || store.isSaving(current.id)) return;
    if ((fromRecommended ?? current.isRecommended) &&
        current.needsFeedbackFirst) {
      if (!await _askGoodMatch(context, current, 'save')) return;
      if (!context.mounted) return;
      current = store.job(job.id) ?? current;
    }
    final result = await store.save(current);
    if (context.mounted && result.message.isNotEmpty) {
      showToast(context, result.message);
    }
  }

  /// Removes a job from the Saved tab (the only place the web allows it).
  static Future<void> removeSaved(BuildContext context, Job job) async {
    final result = await context.read<JobDetailStore>().removeSaved(job);
    if (context.mounted) showToast(context, result.message);
  }

  /// Applies, gating on profile completeness exactly as the web does:
  /// non-sponsored jobs apply on their own site, sponsored ones need the
  /// profile at [kApplyMinProfilePercent] or more.
  static Future<void> apply(
    BuildContext context,
    Job job, {
    bool? fromRecommended,
  }) async {
    final store = context.read<JobDetailStore>();
    var current = store.job(job.id) ?? job;
    if (!current.isSponsored) return _openApplyLink(context, current);
    if (current.isApplied || !current.isOpen || store.isApplying(current.id)) {
      return;
    }

    final percent =
        current.profilePercentage ??
        context.read<UserStore>().summary?.profilePercentage ??
        0;
    if (percent < kApplyMinProfilePercent) {
      await Navigator.pushNamed(
        context,
        JobsRoutes.completeProfile,
        arguments: current,
      );
      return;
    }
    if ((fromRecommended ?? current.isRecommended) &&
        current.needsFeedbackFirst) {
      if (!await _askGoodMatch(context, current, 'apply')) return;
      if (!context.mounted) return;
      current = store.job(job.id) ?? current;
    }

    if (current.hasApplyRequirements) {
      await JobApplySheet.show(
        context,
        current,
        onSubmit: (application) => _send(context, current, application),
      );
      return;
    }
    await _send(context, current, null);
  }

  /// Sends the application and toasts the outcome; true when it went through.
  static Future<bool> _send(
    BuildContext context,
    Job job,
    JobApplication? application,
  ) async {
    final result = await context.read<JobDetailStore>().apply(
      job,
      answers: application?.answers ?? const [],
      resumeName: application?.resumeName ?? '',
      resumeFile: application?.resumeFile,
      coverLetterFile: application?.coverLetter,
    );
    if (context.mounted && result.message.isNotEmpty) {
      showToast(context, result.message);
    }
    return result.ok;
  }

  /// Asks why the recommendation is a good match and records the thumbs-up.
  static Future<bool> _askGoodMatch(
    BuildContext context,
    Job job,
    String action,
  ) async {
    final statics = await _statics(context);
    if (!context.mounted) return false;
    final answer = await JobFeedbackSheet.show(
      context,
      title: 'Good match',
      subtitle: 'Tell us what works for you before you $action.',
      options: statics.goodMatchOptions,
    );
    if (answer == null || !context.mounted) return false;
    final result = await context.read<JobDetailStore>().sendFeedback(
      job,
      isThumbUp: true,
      actionType: action == 'apply' ? 'apply_now' : action,
      options: answer.options,
      text: answer.text,
    );
    if (!result.ok && context.mounted) showToast(context, result.message);
    return result.ok;
  }

  /// Collects reasons and sends thumbs-down feedback. Returns true when sent.
  static Future<bool> notInterested(BuildContext context, Job job) async {
    final statics = await _statics(context);
    if (!context.mounted) return false;
    final answer = await JobFeedbackSheet.show(
      context,
      title: 'Not interested',
      subtitle: 'Tell us why so we can improve your recommendations.',
      options: statics.notInterestedOptions,
    );
    if (answer == null || !context.mounted) return false;
    final result = await context.read<JobDetailStore>().sendFeedback(
      job,
      isThumbUp: false,
      actionType: _notInterestedAction,
      options: answer.options,
      text: answer.text,
    );
    if (context.mounted) showToast(context, result.message);
    return result.ok;
  }

  /// Opens the share sheet with the job's public link.
  static Future<void> share(BuildContext context, Job job) async {
    final result = await context.read<JobDetailStore>().shareLink(job);
    if (!context.mounted) return;
    if (!result.ok) {
      return showToast(
        context,
        result.message.isEmpty ? 'Could not get the job link' : result.message,
      );
    }
    await shareText(context, result.message, subject: job.title);
  }

  static Future<void> _openApplyLink(BuildContext context, Job job) async {
    final uri = Uri.tryParse(job.applyLink);
    if (uri == null || !_webSchemes.contains(uri.scheme)) {
      return showToast(context, 'No apply link is available for this job');
    }
    await openUrl(
      context,
      job.applyLink,
      failureMessage: 'Could not open the apply link',
    );
  }
}
