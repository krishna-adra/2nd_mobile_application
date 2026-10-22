import 'package:flutter/material.dart';

import '../../../models/common/picked_document.dart';
import '../../../models/professional/job.dart';
import '../../../services/professional/jobs_service.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../../validate/common/file_rules.dart';
import '../../../validate/professional/job_validators.dart';
import '../../common/buttons/file_pick_button.dart';
import '../../common/fields/field_label.dart';
import '../../common/fields/field_requirement.dart';
import 'job_action_button.dart';
import 'job_apply_resume.dart';
import 'job_sheet_header.dart';

/// What the apply sheet collected.
typedef JobApplication = ({
  List<QuestionAnswer> answers,
  String resumeName,
  PickedDocument? resumeFile,
  PickedDocument? coverLetter,
});

/// Sends the collected application; true closes the sheet, false keeps it open.
typedef JobApplicationSubmit = Future<bool> Function(
  JobApplication application,
);

/// Collects what a job asks for before applying: resume, cover letter and any
/// pre-screening answers. Like the web modal it stays open, with the button
/// loading, while [onSubmit] runs, and closes only when it succeeds.
class JobApplySheet extends StatefulWidget {
  const JobApplySheet({super.key, required this.job, required this.onSubmit});

  final Job job;
  final JobApplicationSubmit onSubmit;

  /// Resolves to true once the application was sent, or null if dismissed.
  static Future<bool?> show(
    BuildContext context,
    Job job, {
    required JobApplicationSubmit onSubmit,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      isDismissible: true,
      builder: (_) => JobApplySheet(job: job, onSubmit: onSubmit),
    );
  }

  @override
  State<JobApplySheet> createState() => _JobApplySheetState();
}

class _JobApplySheetState extends State<JobApplySheet> {
  late final List<TextEditingController> _answers = [
    for (final _ in widget.job.questions) TextEditingController(),
  ];
  Map<String, String> _errors = const {};
  PickedDocument? _resumeFile;
  PickedDocument? _coverLetter;
  late bool _useSavedResume = widget.job.userResume.isNotEmpty;
  bool _isSubmitting = false;

  @override
  void dispose() {
    for (final c in _answers) {
      c.dispose();
    }
    super.dispose();
  }

  void _handleUseSavedChanged(bool value) => setState(() {
    _useSavedResume = value;
    _errors = const {};
  });

  void _handleResumeChanged(PickedDocument? file) => setState(() {
    _resumeFile = file;
    _errors = const {};
  });

  void _handleCoverLetterChanged(PickedDocument? file) => setState(() {
    _coverLetter = file;
    _errors = const {};
  });

  Future<void> _submit() async {
    if (_isSubmitting) return;
    final job = widget.job;
    final answers = [for (final c in _answers) c.text];
    final errors = validateApplyJob(
      jobId: job.id,
      requiresResume: job.requiredResume,
      existingResume: job.userResume,
      answers: answers,
      useExistingResume: _useSavedResume,
      hasResumeFile: _resumeFile != null,
      requiresCoverLetter: job.requiredCoverLetter,
      hasCoverLetter: _coverLetter != null,
    );
    if (errors.isNotEmpty) {
      setState(() => _errors = errors);
      return;
    }
    final application = (
      answers: [
        for (var i = 0; i < answers.length; i++)
          (questionId: job.questions[i].id, answer: answers[i].trim()),
      ],
      resumeName: job.requiredResume && _useSavedResume ? job.userResume : '',
      resumeFile: job.requiredResume && !_useSavedResume ? _resumeFile : null,
      coverLetter: job.requiredCoverLetter ? _coverLetter : null,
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
              if (job.requiredResume) ...[
                const FieldLabel(
                  label: 'Resume',
                  requirement: FieldRequirement.required,
                ),
                const SizedBox(height: AppSpacing.xs),
                JobApplyResume(
                  savedName: job.userResume,
                  useSaved: _useSavedResume,
                  file: _resumeFile,
                  onUseSavedChanged: _handleUseSavedChanged,
                  onFileChanged: _handleResumeChanged,
                  errorText: _errors.containsKey('resume')
                      ? 'Please upload your resume'
                      : null,
                ),
              ],
              if (job.requiredCoverLetter) ...[
                const SizedBox(height: AppSpacing.sm),
                const FieldLabel(
                  label: 'Cover letter',
                  requirement: FieldRequirement.required,
                ),
                const SizedBox(height: AppSpacing.xs),
                FilePickButton(
                  label: 'Upload your cover letter',
                  hint: 'PDF, max ${kDocumentMaxMegabytes}MB',
                  rule: FileRules.applyDocument,
                  file: _coverLetter,
                  onChanged: _handleCoverLetterChanged,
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
                    hintText: 'Enter your text here',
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
              JobActionButton(
                label: 'Submit application',
                isLoading: _isSubmitting,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
