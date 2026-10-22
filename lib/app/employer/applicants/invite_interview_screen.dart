import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../components/common/buttons/accent_button.dart';
import '../../../components/common/buttons/circle_icon_button.dart';
import '../../../components/common/fields/app_text_field.dart';
import '../../../components/common/fields/field_frame.dart';
import '../../../components/employer/applicants/applicants_page_header.dart';
import '../../../components/employer/applicants/applicants_text_area.dart';
import '../../../components/employer/applicants/invite_attachments.dart';
import '../../../components/employer/applicants/invite_schedule_choice.dart';
import '../../../components/professional/jobs/job_action_button.dart';
import '../../../json/employer/applicants_json.dart';
import '../../../models/common/picked_document.dart';
import '../../../models/employer/applicant_detail.dart';
import '../../../models/employer/applicant_job.dart';
import '../../../models/employer/applicant_route_args.dart';
import '../../../models/employer/interview_invite.dart';
import '../../../models/employer/interview_message.dart';
import '../../../public/app_icons.dart';
import '../../../store/employer/applicant_detail_store.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../../utils/pick_file.dart';
import '../../../utils/form_error_feedback.dart';
import '../../../utils/toast.dart';
import '../../../validate/common/validators.dart';
import '../../../validate/employer/applicants_validators.dart';
import 'employer_applicants_routes.dart';
import '../../../components/common/fields/field_requirement.dart';

const double _kButtonHeight = 60;

/// Schedule-the-interview form for the applicant open in
/// [ApplicantDetailStore]: subject, a booking link or availability, up to five
/// attachments and the message. Sending opens the "Invitation sent" page.
class InviteInterviewScreen extends StatefulWidget {
  const InviteInterviewScreen({super.key});

  @override
  State<InviteInterviewScreen> createState() => _InviteInterviewScreenState();
}

class _InviteInterviewScreenState extends State<InviteInterviewScreen> {
  final TextEditingController _subject = TextEditingController();
  final TextEditingController _link = TextEditingController();
  final TextEditingController _message = TextEditingController();
  final List<PickedDocument> _files = [];
  ApplicantsJson? _json;
  InviteSchedule _schedule = InviteSchedule.link;
  FormErrors _errors = const {};
  bool _isSending = false;

  @override
  void initState() {
    super.initState();
    _prepare();
  }

  @override
  void dispose() {
    _subject.dispose();
    _link.dispose();
    _message.dispose();
    super.dispose();
  }

  ApplicantDetail? get _detail => context.read<ApplicantDetailStore>().detail;

  Map<String, String> _values(
    ApplicantDetail detail,
    ApplicantJob? job,
    String meetingUrl,
  ) => {
    'first_name': detail.firstName,
    'last_name': detail.lastName,
    'job_title': job?.title ?? '',
    'company_name': job?.companyName ?? '',
    'employer_email': job?.employerEmail ?? '',
    'employer_name': job?.employerName ?? '',
    'designation': job?.designation ?? '',
    'meeting_url': meetingUrl,
  };

  Future<void> _prepare() async {
    final json = await ApplicantsJson.load();
    final detail = _detail;
    if (!mounted || detail == null) return;
    final job = context.read<ApplicantDetailStore>().job;
    _subject.text = InterviewMessage.fill(
      json.inviteSubject,
      _values(detail, job, ''),
    );
    setState(() => _json = json);
    _applyTemplate(InviteSchedule.link);
  }

  void _applyTemplate(InviteSchedule schedule) {
    final json = _json;
    final detail = _detail;
    if (json == null || detail == null) return;
    final placeholder = json.meetingLinkPlaceholder;
    final isLink = schedule == InviteSchedule.link;
    if (!isLink) _link.clear();
    final text = InterviewMessage.fill(
      json.inviteTemplate(schedule.value),
      _values(detail, context.read<ApplicantDetailStore>().job, placeholder),
    );
    setState(() {
      _schedule = schedule;
      _errors = const {};
      _message.text = isLink
          ? InterviewMessage.withMeetingUrl(text, _link.text, placeholder)
          : text;
    });
  }

  void _handleLinkChanged(String url) {
    final json = _json;
    if (json == null) return;
    _message.text = InterviewMessage.withMeetingUrl(
      _message.text,
      url,
      json.meetingLinkPlaceholder,
    );
    if (_errors.containsKey('meeting_url')) {
      setState(() => _errors = {..._errors}..remove('meeting_url'));
    }
  }

  Future<void> _handleAddFile() async {
    final json = _json;
    if (json == null) return;
    if (_files.length >= json.maxAttachments) {
      return showToast(
        context,
        'You can upload a maximum of ${json.maxAttachments} files',
      );
    }
    final file = await pickValidatedFile(context, json.attachmentRule);
    if (file == null || !mounted) return;
    if (_files.any((f) => f.name == file.name && f.size == file.size)) {
      return showToast(context, 'File already added');
    }
    setState(() => _files.add(file));
  }

  Future<void> _handleSend() async {
    final detail = _detail;
    if (detail == null) return;
    final errors = validateInterviewInvite(
      jobId: detail.jobId,
      professionalId: detail.professionalId,
      email: detail.email,
      subject: _subject.text,
      message: _message.text,
      schedule: _schedule,
      meetingUrl: _link.text,
    );
    if (errors.isNotEmpty) {
      setState(() => _errors = errors);
      return showToast(context, kFormErrorsMessage);
    }
    final invite = InterviewInvite(
      jobId: detail.jobId,
      professionalId: detail.professionalId,
      email: detail.email,
      subject: _subject.text.trim(),
      message: _message.text,
      schedule: _schedule,
      meetingUrl: _schedule == InviteSchedule.link ? _link.text.trim() : '',
      attachments: List.of(_files),
    );
    setState(() => _isSending = true);
    final error = await context.read<ApplicantDetailStore>().sendInvitation(
      invite,
    );
    if (!mounted) return;
    setState(() => _isSending = false);
    if (error != null) return showToast(context, error);
    final sent = InviteSentArgs(
      applicantName: detail.fullName,
      email: detail.email,
      subject: invite.subject,
      schedulingLabel: _schedule == InviteSchedule.link
          ? 'Booking link'
          : 'Availability in message',
      attachmentCount: _files.length,
    );
    await Navigator.pushReplacementNamed(
      context,
      ApplicantsRoutes.inviteSent,
      arguments: sent,
    );
  }

  @override
  Widget build(BuildContext context) {
    final json = _json;
    final detail = context.watch<ApplicantDetailStore>().detail;
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Column(
        children: [
          SafeArea(
            bottom: false,
            child: ApplicantsPageHeader(
              title: 'Schedule the interview',
              showBack: false,
              trailing: CircleIconButton(
                icon: AppIcons.close,
                label: 'Close',
                onPressed: () => Navigator.maybePop(context),
              ),
            ),
          ),
          Expanded(
            child: json == null || detail == null
                ? const Center(child: CircularProgressIndicator())
                : ListView(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.gutter,
                      AppSpacing.xs,
                      AppSpacing.gutter,
                      AppSpacing.lg,
                    ),
                    children: [..._fields(json, detail)],
                  ),
          ),
        ],
      ),
      // A bottom bar (not part of the body) keeps floating toasts above the buttons.
      bottomNavigationBar: json == null ? null : _bottomBar(),
    );
  }

  List<Widget> _fields(ApplicantsJson json, ApplicantDetail detail) {
    const gap = SizedBox(height: AppSpacing.md + 2);
    return [
      FieldFrame(
        label: 'To',
        semanticsLabel: 'To, ${detail.email}',
        child: Text(
          detail.email,
          style: AppText.bodyLarge.copyWith(
            fontWeight: FontWeight.w500,
            color: AppColors.heading,
          ),
        ),
      ),
      gap,
      AppTextField(
        controller: _subject,
        label: 'Subject',
        requirement: FieldRequirement.required,
        hint: '(Subject of the interview)',
        errorText: _errors['subject'],
      ),
      gap,
      InviteScheduleChoice(
        selected: _schedule,
        errorText: _errors['schedule_option'],
        onChanged: _applyTemplate,
      ),
      if (_schedule == InviteSchedule.link) ...[
        gap,
        AppTextField(
          controller: _link,
          label: 'Meeting link',
          requirement: FieldRequirement.required,
          hint: 'Paste your link (Calendly, Google appointment schedule, etc)',
          keyboardType: TextInputType.url,
          errorText: _errors['meeting_url'],
          onChanged: _handleLinkChanged,
        ),
      ],
      gap,
      InviteAttachments(
        files: _files,
        maxFiles: json.maxAttachments,
        extensions: json.attachmentRule.extensions,
        onAdd: _handleAddFile,
        onRemove: (file) => setState(() => _files.remove(file)),
      ),
      gap,
      ApplicantsTextArea(
        controller: _message,
        label: 'Message',
        requirement: FieldRequirement.required,
        minLines: 9,
        maxLines: 14,
        errorText: _errors['message'],
      ),
    ];
  }

  Widget _bottomBar() {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.gutter,
            AppSpacing.sm,
            AppSpacing.gutter,
            AppSpacing.sm,
          ),
          child: Row(
            children: [
              JobActionButton(
                label: 'Close',
                style: JobActionStyle.outline,
                height: _kButtonHeight,
                onPressed: _isSending
                    ? null
                    : () => Navigator.maybePop(context),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: AccentButton(
                  label: 'Send invitation',
                  isLoading: _isSending,
                  loadingLabel: 'Sending...',
                  onPressed: _handleSend,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
