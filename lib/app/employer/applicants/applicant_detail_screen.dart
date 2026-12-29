import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../components/common/layout/app_refresh.dart';
import '../../../components/common/layout/refreshable_state.dart';
import '../../../components/employer/applicants/applicant_decisions.dart';
import '../../../components/employer/applicants/applicant_detail_bar.dart';
import '../../../components/employer/applicants/applicant_detail_sections.dart';
import '../../../components/employer/applicants/applicant_detail_skeleton.dart';
import '../../../components/employer/applicants/applicant_profile_card.dart';
import '../../../components/employer/applicants/applicants_error_view.dart';
import '../../../components/employer/applicants/applicants_page_header.dart';
import '../../../components/employer/applicants/document_viewer_screen.dart';
import '../../../components/employer/applicants/notes_sheet.dart';
import '../../../components/employer/free_plan/upgrade_locked_dialog.dart';
import '../../../models/employer/applicant_detail.dart';
import '../../../models/employer/applicant_media.dart';
import '../../../models/employer/applicant_route_args.dart';
import '../../../models/employer/applicant_status.dart';
import '../../../models/employer/free_plan_mask.dart';
import '../../../models/employer/status_action.dart';
import '../../../store/common/user_store.dart';
import '../../../store/employer/applicant_detail_store.dart';
import '../../../store/employer/applicants_store.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import 'employer_applicants_routes.dart';

/// One applicant's profile for the chosen job, with Shortlist, Reject, Notes
/// and the interview invitation. Arguments: [ApplicantDetailArgs].
class ApplicantDetailScreen extends StatefulWidget {
  const ApplicantDetailScreen({super.key, required this.args});

  final ApplicantDetailArgs args;

  @override
  State<ApplicantDetailScreen> createState() => _ApplicantDetailScreenState();
}

class _ApplicantDetailScreenState extends State<ApplicantDetailScreen> {
  bool _hasStarted = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _hasStarted = true;
      _load();
    });
  }

  Future<void> _load() => context.read<ApplicantDetailStore>().load(
    jobId: widget.args.jobId,
    professionalId: widget.args.professionalId,
  );

  Future<void> _refresh() => context.read<ApplicantDetailStore>().refresh(
    jobId: widget.args.jobId,
    professionalId: widget.args.professionalId,
  );

  void _handleView(String label, String path) => DocumentViewerScreen.open(
    context,
    title: label,
    url: applicantDocumentUrl(path),
  );

  void _handleInvite() =>
      Navigator.pushNamed(context, ApplicantsRoutes.inviteInterview);

  Future<void> _handleNotes(
    ApplicantDetailStore store,
    ApplicantDetail detail,
  ) {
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
    final store = context.watch<ApplicantDetailStore>();
    final detail = store.detail;
    final isLoading = !_hasStarted || store.isLoading;
    final isLocked = isFreePricingPlan(
      context.watch<UserStore>().summary?.pricingCategory,
    );
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Column(
        children: [
          const SafeArea(
            bottom: false,
            child: ApplicantsPageHeader(title: 'Applicant'),
          ),
          Expanded(child: _content(store, detail, isLoading, isLocked)),
        ],
      ),
      // A bottom bar (not part of the body) keeps floating toasts above the Invite button.
      bottomNavigationBar: !isLoading && detail != null
          ? ApplicantDetailBar(
              isInvited: detail.isInvited,
              onInvite: isLocked
                  ? () => UpgradeLockedDialog.show(context)
                  : _handleInvite,
            )
          : null,
    );
  }

  Widget _content(
    ApplicantDetailStore store,
    ApplicantDetail? detail,
    bool isLoading,
    bool isLocked,
  ) {
    const padding = EdgeInsets.fromLTRB(
      AppSpacing.gutter,
      AppSpacing.xs,
      AppSpacing.gutter,
      AppSpacing.lg,
    );
    if (isLoading) {
      return const SingleChildScrollView(
        padding: padding,
        child: ApplicantDetailSkeleton(),
      );
    }
    if (detail == null) {
      return RefreshableState(
        onRefresh: _refresh,
        child: ApplicantsErrorView(
          title: 'Could not load applicant',
          message: store.error ?? 'Please try again.',
          onRetry: _load,
        ),
      );
    }
    final listStore = context.read<ApplicantsStore>();
    Future<String?> setShortlist(
      ApplicantStatus status, {
      String feedback = '',
    }) => store.setStatus(
      status,
      feedback: feedback,
      action: StatusAction.shortlist,
    );
    Future<String?> setReject(ApplicantStatus status, {String feedback = ''}) =>
        store.setStatus(
          status,
          feedback: feedback,
          action: StatusAction.reject,
        );
    return AppRefresh(
      onRefresh: _refresh,
      failure: () => store.refreshError,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: padding,
        children: [
          ApplicantProfileCard(
            detail: isLocked ? detail.masked() : detail,
            isLocked: isLocked,
            busyAction: store.busyAction,
            onShortlist: isLocked
                ? () => UpgradeLockedDialog.show(context)
                : () => ApplicantDecisions.toggleShortlist(
                    context,
                    current: detail.status,
                    setStatus: setShortlist,
                  ),
            onReject: isLocked
                ? () => UpgradeLockedDialog.show(context)
                : () => ApplicantDecisions.toggleReject(
                    context,
                    current: detail.status,
                    applicantName: detail.fullName,
                    reasons: listStore.statics?.rejectReasons ?? const [],
                    setStatus: setReject,
                  ),
            onNotes: isLocked
                ? () => UpgradeLockedDialog.show(context)
                : () => _handleNotes(store, detail),
          ),
          const SizedBox(height: AppSpacing.cardGap),
          ApplicantDetailSections(
            detail: isLocked ? detail.masked() : detail,
            onView: _handleView,
            isLocked: isLocked,
            onUpgrade: () => UpgradeLockedDialog.show(context),
          ),
        ],
      ),
    );
  }
}
