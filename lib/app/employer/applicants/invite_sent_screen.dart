import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../components/common/buttons/accent_button.dart';
import '../../../components/employer/applicants/invite_summary_card.dart';
import '../../../components/employer/applicants/notes_sheet.dart';
import '../../../components/professional/jobs/job_action_button.dart';
import '../../../models/employer/applicant_route_args.dart';
import '../../../public/app_icons.dart';
import '../../../store/employer/applicant_detail_store.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../employer_routes.dart';

const double _kBadgeSize = 88;
const double _kButtonHeight = 60;

/// Confirmation after an interview invitation was emailed: what was sent, and
/// shortcuts back to the list or to the applicant's notes.
class InviteSentScreen extends StatelessWidget {
  const InviteSentScreen({super.key, required this.args});

  final InviteSentArgs args;

  void _handleBack(BuildContext context) {
    Navigator.popUntil(
      context,
      (route) => route.isFirst || route.settings.name == EmployerRoutes.home,
    );
  }

  Future<void> _handleNotes(BuildContext context) {
    final store = context.read<ApplicantDetailStore>();
    final detail = store.detail;
    if (detail == null) return Future.value();
    return NotesSheet.show(
      context,
      applicantName: detail.fullName,
      jobTitle: store.job?.title ?? '',
      initial: detail.notes,
      onSave: store.saveNotes,
    );
  }

  @override
  Widget build(BuildContext context) {
    final attachments = args.attachmentCount == 0
        ? 'No files'
        : '${args.attachmentCount} ${args.attachmentCount == 1 ? 'file' : 'files'}';
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: AppSpacing.xl + AppSpacing.lg),
                      Center(
                        child: ExcludeSemantics(
                          child: Container(
                            width: _kBadgeSize,
                            height: _kBadgeSize,
                            decoration: const BoxDecoration(
                              color: AppColors.successTint,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              AppIcons.check,
                              size: 44,
                              color: AppColors.success,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Semantics(
                        header: true,
                        child: const Text(
                          'Invitation sent',
                          textAlign: TextAlign.center,
                          style: AppText.titleLarge,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        '${args.applicantName} has been emailed your interview invitation and is now marked as Invited.',
                        textAlign: TextAlign.center,
                        style: AppText.bodyMedium.copyWith(fontSize: 14),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      InviteSummaryCard(
                        rows: [
                          ('To', args.email),
                          ('Subject', args.subject),
                          ('Scheduling', args.schedulingLabel),
                          ('Attachments', attachments),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              AccentButton(
                label: 'Back to applicants',
                onPressed: () => _handleBack(context),
              ),
              const SizedBox(height: AppSpacing.xs),
              JobActionButton(
                label: 'Take notes',
                icon: AppIcons.notes,
                style: JobActionStyle.outline,
                height: _kButtonHeight,
                onPressed: () => _handleNotes(context),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
          ),
        ),
      ),
    );
  }
}
