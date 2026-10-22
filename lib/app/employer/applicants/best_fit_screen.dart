import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../components/common/layout/app_refresh.dart';
import '../../../components/common/layout/refreshable_state.dart';
import '../../../components/employer/applicants/applicants_error_view.dart';
import '../../../components/employer/applicants/applicants_page_header.dart';
import '../../../components/employer/applicants/best_fit_card.dart';
import '../../../components/employer/applicants/best_fit_empty_view.dart';
import '../../../components/employer/applicants/best_fit_feedback_sheet.dart';
import '../../../components/employer/applicants/best_fit_info_banner.dart';
import '../../../components/employer/applicants/best_fit_invite_sheet.dart';
import '../../../components/employer/applicants/outreach_job_title.dart';
import '../../../components/employer/applicants/outreach_list_skeleton.dart';
import '../../../components/professional/jobs/job_search_bar.dart';
import '../../../json/employer/applicants_json.dart';
import '../../../models/employer/applicant_route_args.dart';
import '../../../models/employer/best_fit_candidate.dart';
import '../../../public/app_icons.dart';
import '../../../store/employer/applicants_store.dart';
import '../../../store/employer/best_fit_store.dart';
import '../../../store/employer/employer_nav_store.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../../utils/toast.dart';
import '../employer_routes.dart';

const String _kFeedbackSent = 'Feedback submitted.';

/// The AI's best-fit candidates for one job, with strong-match and
/// not-a-match feedback, full profile and invite to apply.
/// Arguments: [ApplicantJobArgs].
class BestFitScreen extends StatefulWidget {
  const BestFitScreen({super.key, required this.args});

  final ApplicantJobArgs args;

  @override
  State<BestFitScreen> createState() => _BestFitScreenState();
}

class _BestFitScreenState extends State<BestFitScreen> {
  final TextEditingController _search = TextEditingController();
  ApplicantsJson? _json;
  bool _hasStarted = false;
  bool _isBannerShown = true;

  @override
  void initState() {
    super.initState();
    ApplicantsJson.load().then((json) {
      if (mounted) setState(() => _json = json);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _hasStarted = true;
      _load();
    });
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() {
    final prefetched = context.read<ApplicantsStore>().bestFitPrefetch;
    return context.read<BestFitStore>().load(
      jobId: widget.args.jobId,
      jobTitle: widget.args.jobTitle,
      prefetched: prefetched,
    );
  }

  void _handleClearSearch() {
    _search.clear();
    context.read<BestFitStore>().search('');
  }

  void _openProfile(BestFitCandidate c) => Navigator.pushNamed(
    context,
    EmployerRoutes.poolProfile,
    arguments: c.professionalId,
  );

  void _handleEditJob() => Navigator.pushNamed(
    context,
    EmployerRoutes.postJob,
    arguments: widget.args.jobId,
  );

  void _handleBrowsePool() {
    context.read<EmployerNavStore>().select(EmployerTab.pool);
    Navigator.popUntil(
      context,
      (route) => route.isFirst || route.settings.name == EmployerRoutes.home,
    );
  }

  Future<void> _openFeedback(
    BestFitStore store,
    BestFitCandidate c, {
    required bool isStrongMatch,
  }) async {
    final json = _json;
    if (json == null) return;
    final sent = await BestFitFeedbackSheet.show(
      context,
      isStrongMatch: isStrongMatch,
      professionalId: c.professionalId,
      reasons: isStrongMatch ? json.strongMatchReasons : json.notAMatchReasons,
      onSubmit: (reasons, note) => store.sendFeedback(
        c,
        isStrongMatch: isStrongMatch,
        options: reasons,
        text: note,
      ),
    );
    if (sent == true && mounted) showToast(context, _kFeedbackSent);
  }

  Future<void> _openInvite(BestFitStore store, BestFitCandidate c) {
    return BestFitInviteSheet.show(
      context,
      jobTitle: store.jobTitle,
      onSubmit: (message) => store.inviteToApply(c, message: message),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<BestFitStore>();
    final isLoading = !_hasStarted || store.isLoading;
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const ApplicantsPageHeader(title: 'Best fit candidates'),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.gutter,
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: OutreachJobTitle(title: store.jobTitle),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Expanded(child: _body(store, isLoading)),
          ],
        ),
      ),
    );
  }

  Widget _body(BestFitStore store, bool isLoading) {
    if (isLoading) {
      return const SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
        child: OutreachListSkeleton(label: 'Loading best fit candidates'),
      );
    }
    if (store.error != null) {
      return RefreshableState(
        onRefresh: store.refresh,
        child: ApplicantsErrorView(
          title: 'Could not load candidates',
          message: store.error!,
          onRetry: _load,
        ),
      );
    }
    if (!store.hasAny) {
      return RefreshableState(
        onRefresh: store.refresh,
        failure: () => store.refreshError,
        child: BestFitEmptyView(
          onBrowsePool: _handleBrowsePool,
          onEditJob: _handleEditJob,
        ),
      );
    }
    return AppRefresh(
      onRefresh: store.refresh,
      failure: () => store.refreshError,
      child: _list(store),
    );
  }

  Widget _list(BestFitStore store) {
    final visible = store.visible;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      children: [
        if (_isBannerShown)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
            child: BestFitInfoBanner(
              onClose: () => setState(() => _isBannerShown = false),
            ),
          ),
        JobSearchBar(
          controller: _search,
          hint: 'Search by user id, skill, experience, education',
          onSubmitted: store.search,
          onClear: _handleClearSearch,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.gutter,
            AppSpacing.md,
            AppSpacing.gutter,
            AppSpacing.xs,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Showing ${visible.length} ${visible.length == 1 ? 'result' : 'results'}',
                  style: AppText.labelLarge.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const Icon(AppIcons.sort, size: 18, color: AppColors.subtle),
              const SizedBox(width: 6),
              Text(
                'Best fit first',
                style: AppText.labelLarge.copyWith(color: AppColors.subtle),
              ),
            ],
          ),
        ),
        for (var i = 0; i < visible.length; i++)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.gutter,
              0,
              AppSpacing.gutter,
              AppSpacing.cardGap,
            ),
            child: BestFitCard(
              candidate: visible[i],
              rank: i + 1,
              onStrongMatch: () =>
                  _openFeedback(store, visible[i], isStrongMatch: true),
              onNotAMatch: () =>
                  _openFeedback(store, visible[i], isStrongMatch: false),
              onViewProfile: () => _openProfile(visible[i]),
              onInvite: () => _openInvite(store, visible[i]),
            ),
          ),
      ],
    );
  }
}
