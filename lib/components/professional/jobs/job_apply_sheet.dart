import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../models/common/picked_document.dart';
import '../../../models/professional/apply_check.dart';
import '../../../models/professional/job.dart';
import '../../../public/app_icons.dart';
import '../../../services/professional/jobs_service.dart';
import '../../../services/professional/resume_apply_service.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../../utils/toast.dart';
import '../../../validate/professional/job_validators.dart';
import '../../common/fields/field_label.dart';
import '../../common/fields/field_requirement.dart';
import '../../common/skeleton/skeleton.dart';
import '../../common/skeleton/skeleton_box.dart';
import 'apply/apply_cover_letter_section.dart';
import 'apply/apply_resume_file_actions.dart';
import 'apply/apply_resume_section.dart';
import 'job_action_button.dart';
import 'job_sheet_header.dart';

/// What the apply sheet collected. [resume] says which resume to send;
/// [coverLetterText] is an edited AI draft the caller turns into a PDF.
typedef JobApplication = ({
  List<QuestionAnswer> answers,
  String resumeName,
  PickedDocument? resumeFile,
  PickedDocument? coverLetter,
  String coverLetterText,
  ApplyResumeChoice resume,
});

/// Sends the collected application; true closes the sheet, false keeps it open.
typedef JobApplicationSubmit = Future<bool> Function(
  JobApplication application,
);

const String _kRebuildLabel = 'Back to Navi Resume Builder';

/// Collects what a job asks for before applying: resume (customised, 2C,
/// original or upload), cover letter (upload or AI draft) and the pre-screening
/// answers (web: `ApplyJobModalCard`). It checks the available resumes first,
/// stays open with the button loading while [onSubmit] runs, and closes only
/// when it succeeds. [onBackToBuilder] adds the "Back to Navi Resume Builder"
/// button.
class JobApplySheet extends StatefulWidget {
  const JobApplySheet({
    super.key,
    required this.job,
    required this.onSubmit,
    this.initialTailoredId,
    this.onBackToBuilder,
  });

  final Job job;
  final JobApplicationSubmit onSubmit;

  /// A customised resume to start with selected (coming back from Navi).
  final String? initialTailoredId;
  final VoidCallback? onBackToBuilder;

  /// Resolves to true once the application was sent, or null if dismissed.
  static Future<bool?> show(
    BuildContext context,
    Job job, {
    required JobApplicationSubmit onSubmit,
    String? initialTailoredId,
    VoidCallback? onBackToBuilder,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      isDismissible: true,
      builder: (_) => JobApplySheet(
        job: job,
        onSubmit: onSubmit,
        initialTailoredId: initialTailoredId,
        onBackToBuilder: onBackToBuilder,
      ),
    );
  }

  @override
  State<JobApplySheet> createState() => _JobApplySheetState();
}

class _JobApplySheetState extends State<JobApplySheet> {
  late final ResumeApplyService _service = context.read<ResumeApplyService>();
  late final List<TextEditingController> _answers = [
    for (final _ in widget.job.questions) TextEditingController(),
  ];
  final TextEditingController _draft = TextEditingController();
  ApplyCheck _check = const ApplyCheck();
  bool _loading = true;
  Map<String, String> _errors = const {};
  PickedDocument? _resumeFile;
  PickedDocument? _coverLetter;
  late ApplyResumeChoice _choice = ApplyResumeChoice(
    useExisting: widget.job.userResume.isNotEmpty,
  );
  bool _showUpload = false;
  bool _hasDraft = false;
  bool _isDrafting = false;
  String _note = '';
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    unawaited(_loadCheck());
  }

  @override
  void dispose() {
    for (final c in _answers) {
      c.dispose();
    }
    _draft.dispose();
    super.dispose();
  }

  Future<void> _loadCheck() async {
    final initial = widget.initialTailoredId;
    try {
      final check = await _service.check(widget.job.id, resumeId: initial);
      if (!mounted) return;
      setState(() {
        _check = check;
        if (initial != null && initial.isNotEmpty) {
          // A resume asked for stays selected only while it still exists.
          final selected = check.selectedTailoredId;
          _choice = selected == null
              ? _choice
              : ApplyResumeChoice(useExisting: true, tailoredId: selected);
        }
        // The user's own resume cannot stay selected when it is not usable.
        if (!check.originalReady &&
            _choice.useExisting &&
            _choice.tailoredId == null &&
            !_choice.useGenerated) {
          _choice = const ApplyResumeChoice();
        }
      });
    } on Object {
      // The sheet still works with the saved resume and the upload field.
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _choose(ApplyResumeChoice choice) => setState(() {
    _choice = choice;
    _resumeFile = null;
    _showUpload = false;
    _errors = const {};
  });

  void _handleUploadMode() => setState(() {
    _choice = const ApplyResumeChoice();
    _showUpload = true;
    _errors = const {};
  });

  void _handleResumeFile(PickedDocument? file) => setState(() {
    _resumeFile = file;
    _choice = ApplyResumeChoice(hasNewFile: file != null);
    _errors = const {};
  });

  void _handleCoverLetterFile(PickedDocument? file) => setState(() {
    _coverLetter = file;
    _errors = const {};
  });

  Future<void> _handleDraft() async {
    final job = widget.job;
    if (job.companyName.isEmpty ||
        job.title.isEmpty ||
        job.description.isEmpty) {
      showToast(context, 'Please fill in all fields');
      return;
    }
    setState(() {
      _isDrafting = true;
      _hasDraft = true;
    });
    try {
      final draft = await _service.draftCoverLetter(
        companyName: job.companyName,
        jobTitle: job.title,
        jobDesc: job.description,
      );
      if (!mounted) return;
      _draft.text = draft.text;
      setState(() => _note = draft.note);
    } on Object catch (e) {
      if (!mounted) return;
      setState(() => _hasDraft = false);
      showToast(context, e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _isDrafting = false);
    }
  }

  Future<void> _handleTailoredFile(String? versionId, {required bool save}) =>
      handleApplyResumeFile(
        context,
        service: _service,
        versionId: versionId,
        save: save,
      );

  void _handleBack() {
    final back = widget.onBackToBuilder;
    Navigator.pop(context);
    back?.call();
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;
    final job = widget.job;
    final answers = [for (final c in _answers) c.text];
    final hasTailored =
        _choice.useExisting &&
        (_choice.tailoredId != null || _choice.useGenerated);
    final errors = validateApplyJob(
      jobId: job.id,
      requiresResume: job.requiredResume,
      existingResume: job.userResume,
      answers: answers,
      useExistingResume: _choice.useExisting,
      hasResumeFile: _resumeFile != null,
      hasTailoredResume: hasTailored,
      requiresCoverLetter: job.requiredCoverLetter,
      hasCoverLetter: _hasDraft
          ? _draft.text.trim().isNotEmpty
          : _coverLetter != null,
    );
    if (errors.isNotEmpty) {
      setState(() => _errors = errors);
      showToast(context, applyErrorMessage(errors));
      return;
    }
    final useDraft = job.requiredCoverLetter && _hasDraft;
    final application = (
      answers: [
        for (var i = 0; i < answers.length; i++)
          (questionId: job.questions[i].id, answer: answers[i].trim()),
      ],
      resumeName: job.requiredResume && _choice.useExisting
          ? job.userResume
          : '',
      resumeFile: job.requiredResume && !_choice.useExisting
          ? _resumeFile
          : null,
      coverLetter: job.requiredCoverLetter && !useDraft ? _coverLetter : null,
      coverLetterText: useDraft ? _draft.text : '',
      resume: job.requiredResume ? _choice : const ApplyResumeChoice(),
    );
    setState(() => _isSubmitting = true);
    final isSent = await widget.onSubmit(application);
    if (!mounted) return;
    if (isSent) {
      Navigator.pop(context, true);
    } else {
      setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final job = widget.job;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.md + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const JobSheetHeader(title: 'Apply'),
              Text(job.title, style: AppText.titleSmall),
              const SizedBox(height: AppSpacing.md),
              if (_loading)
                const _ApplySkeleton()
              else ...[
                if (job.requiredResume)
                  ApplyResumeSection(
                    check: _check,
                    userResume: job.userResume,
                    choice: _choice,
                    file: _resumeFile,
                    showUpload: _showUpload,
                    onChoose: _choose,
                    onUploadMode: _handleUploadMode,
                    onFile: _handleResumeFile,
                    onViewTailored: (id) =>
                        _handleTailoredFile(id, save: false),
                    onDownloadTailored: (id) =>
                        _handleTailoredFile(id, save: true),
                    errorText:
                        _errors.containsKey('resume') ||
                            _errors.containsKey('user_resume')
                        ? 'Please upload your resume'
                        : null,
                  ),
                if (job.requiredCoverLetter) ...[
                  const SizedBox(height: AppSpacing.lg),
                  ApplyCoverLetterSection(
                    file: _coverLetter,
                    onFile: _handleCoverLetterFile,
                    draftController: _draft,
                    isDrafting: _isDrafting,
                    hasDraft: _hasDraft,
                    note: _note,
                    onDraft: _handleDraft,
                    errorText: _errors.containsKey('cover_letter_file')
                        ? 'Please upload your cover letter'
                        : null,
                  ),
                ],
                for (var i = 0; i < job.questions.length; i++) ...[
                  const SizedBox(height: AppSpacing.md),
                  FieldLabel(
                    label: job.questions[i].text,
                    requirement: FieldRequirement.required,
                    style: AppText.labelLarge,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  TextField(
                    controller: _answers[i],
                    minLines: 3,
                    maxLines: 5,
                    textCapitalization: TextCapitalization.sentences,
                    style: AppText.bodyLarge,
                    decoration: InputDecoration(
                      hintText: 'Enter your text here..',
                      errorText: _errors['question_$i'],
                      filled: true,
                      fillColor: AppColors.surface,
                      border: OutlineInputBorder(
                        borderRadius: AppRadius.controlRadius,
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.lg),
                if (widget.onBackToBuilder != null) ...[
                  JobActionButton(
                    label: _kRebuildLabel,
                    icon: AppIcons.autoAwesome,
                    style: JobActionStyle.outline,
                    onPressed: _handleBack,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ],
                JobActionButton(
                  label: _isSubmitting ? 'Applying' : 'Apply',
                  isLoading: _isSubmitting,
                  onPressed: _submit,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ApplySkeleton extends StatelessWidget {
  const _ApplySkeleton();

  @override
  Widget build(BuildContext context) {
    return const Skeleton(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SkeletonBox(width: 220, height: 18),
          SizedBox(height: AppSpacing.sm),
          SkeletonBox(height: 64),
          SizedBox(height: AppSpacing.xs),
          SkeletonBox(height: 64),
          SizedBox(height: AppSpacing.lg),
          SkeletonBox(width: 180, height: 18),
          SizedBox(height: AppSpacing.sm),
          SkeletonBox(height: 56),
        ],
      ),
    );
  }
}
