import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../components/professional/jobs/apply/apply_profile_not_ready_sheet.dart';
import '../../../components/professional/jobs/apply/tailor_apply_sheet.dart';
import '../../../components/professional/jobs/job_apply_sheet.dart';
import '../../../components/professional/jobs/job_feedback_sheet.dart';
import '../../../json/professional/jobs_json.dart';
import '../../../models/common/picked_document.dart';
import '../../../models/professional/apply_check.dart';
import '../../../models/professional/job.dart';
import '../../../models/professional/resume_builder/resume_builder_args.dart';
import '../../../services/api/api_exception.dart';
import '../../../services/professional/resume_apply_service.dart';
import '../../../services/professional/sil_service.dart';
import '../../../utils/text_pdf.dart';
import '../../../store/professional/job_detail_store.dart';
import '../../../store/professional/jobs_store.dart';
import '../../../store/common/user_store.dart';
import '../../../utils/external_link.dart';
import '../../../utils/share_link.dart';
import '../../../utils/toast.dart';
import '../agents/agents_routes.dart';

const String kJobClosedMessage = 'This job is no longer open for applications.';
const String kAlreadyAppliedMessage = 'You have already applied for this job.';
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

  /// Applies like the web: non-sponsored jobs apply on their own site; a
  /// sponsored job needs the profile at [kApplyMinProfilePercent] or more
  /// (else the "profile is not ready" sheet sends the user to Navi), then
  /// either the "Job-Customised resume" sheet (when the job asks for a resume,
  /// cover letter or answers) or a direct apply.
  static Future<void> apply(
    BuildContext context,
    Job job, {
    bool? fromRecommended,
  }) async {
    final store = context.read<JobDetailStore>();
    final sil = context.read<SilService>();
    final current = store.job(job.id) ?? job;
    final external = !current.isSponsored;
    unawaited(
      sil.sendEvent(
        silEventApplyClicked,
        current.id,
        properties: {'apply_type': external ? 'external' : 'on_site'},
        sil: sil.context(current.id),
      ),
    );
    if (external) {
      // External job: collect good-match feedback first when it is still missing.
      if ((fromRecommended ?? current.isRecommended) &&
          current.needsFeedbackFirst) {
        if (!await _askGoodMatch(context, current, 'apply')) return;
        if (!context.mounted) return;
      }
      return _openApplyLink(context, current);
    }
    if (current.isApplied || !current.isOpen || store.isApplying(current.id)) {
      return;
    }

    final percent =
        current.profilePercentage ??
        context.read<UserStore>().summary?.profilePercentage ??
        0;
    if (percent < kApplyMinProfilePercent) {
      final goToNavi = await ApplyProfileNotReadySheet.show(context);
      if (goToNavi == true && context.mounted) {
        await Navigator.pushNamed(
          context,
          AgentsRoutes.resumeBuilder,
          arguments: const ResumeBuilderArgs(),
        );
      }
      return;
    }

    if (current.hasApplyRequirements) {
      final choice = await TailorApplySheet.show(context, jobId: current.id);
      if (!context.mounted) return;
      switch (choice) {
        case TailorChoice.customise:
          await _customiseWithNavi(context, current);
        case TailorChoice.useExisting:
          await _showApplySheet(context, current);
        case TailorChoice.dismiss:
        case null:
          return;
      }
      return;
    }
    await _send(context, current, null);
  }

  /// Opens Navi to customise the resume for [job]; when it hands back the new
  /// resume's id, the apply sheet opens with that resume selected.
  static Future<void> _customiseWithNavi(BuildContext context, Job job) async {
    final result = await Navigator.pushNamed<Object?>(
      context,
      AgentsRoutes.resumeBuilder,
      arguments: ResumeBuilderArgs(applyJobId: '${job.id}'),
    );
    if (!context.mounted || result is! ResumeBuilderResult) return;
    if (result.versionId.isEmpty) return;
    await _applyWithTailored(context, job, result.versionId);
  }

  /// Back from Navi: check the job again, then apply with that resume selected
  /// (web: `?open_apply=<job id>&resume=<version id>`).
  static Future<void> _applyWithTailored(
    BuildContext context,
    Job job,
    String resumeId,
  ) async {
    try {
      final check = await context.read<ResumeApplyService>().check(
        job.id,
        resumeId: resumeId,
      );
      if (!context.mounted) return;
      if (!check.jobOpen) {
        return showToast(context, kJobClosedMessage);
      }
      if (check.alreadyApplied) {
        return showToast(context, kAlreadyAppliedMessage);
      }
    } on Object {
      // The sheet checks again and falls back to the saved resume.
    }
    if (!context.mounted) return;
    await _showApplySheet(context, job, initialTailoredId: resumeId);
  }

  static Future<void> _showApplySheet(
    BuildContext context,
    Job job, {
    String? initialTailoredId,
  }) async {
    await JobApplySheet.show(
      context,
      job,
      initialTailoredId: initialTailoredId,
      onSubmit: (application) => _send(context, job, application),
      onBackToBuilder: () => _customiseWithNavi(context, job),
    );
  }

  /// Sends the application and toasts the outcome; true when it went through.
  /// A customised or 2C resume is made ready first; an edited AI cover letter
  /// is written to a PDF.
  static Future<bool> _send(
    BuildContext context,
    Job job,
    JobApplication? application,
  ) async {
    final resumeService = context.read<ResumeApplyService>();
    var resumeName = application?.resumeName ?? '';
    var coverLetter = application?.coverLetter;
    final resume = application?.resume;
    if (application != null && resume != null && resume.needsPreparing) {
      try {
        resumeName = await resumeService.prepareResume(
          versionId: resume.tailoredId,
          generated: resume.tailoredId == null && resume.useGenerated,
        );
      } on ApiException catch (e) {
        if (context.mounted) showToast(context, e.message);
        return false;
      }
    }
    if (application != null && application.coverLetterText.isNotEmpty) {
      final bytes = textToPdf(application.coverLetterText);
      coverLetter = PickedDocument(
        name: 'cover_letter.pdf',
        size: bytes.length,
        bytes: bytes,
      );
    }
    if (!context.mounted) return false;
    final kind = resume?.kind ?? ApplyResumeKind.none;
    final result = await context.read<JobDetailStore>().apply(
      job,
      answers: application?.answers ?? const [],
      resumeName: resumeName,
      resumeFile: application?.resumeFile,
      coverLetterFile: coverLetter,
      resumeType: job.requiredResume && kind != ApplyResumeKind.none
          ? applyResumeLabel(kind)
          : '',
    );
    if (context.mounted && result.message.isNotEmpty) {
      showToast(context, result.message);
    }
    if (result.ok && application != null) {
      unawaited(
        resumeService.track('applied_with', {
          'job_id': job.id,
          'resume': applyResumeLabel(kind),
          'version_id': ?resume?.tailoredId,
        }),
      );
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
