import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../components/common/layout/app_refresh.dart';
import '../../../components/common/layout/tab_revisit.dart';
import '../../../components/employer/applicants/applicant_card.dart';
import '../../../components/employer/applicants/applicant_decisions.dart';
import '../../../components/employer/applicants/applicants_empty_view.dart';
import '../../../components/employer/applicants/applicants_error_view.dart';
import '../../../components/employer/applicants/applicants_list_header.dart';
import '../../../components/employer/applicants/applicants_result_bar.dart';
import '../../../components/employer/applicants/applicants_sheets.dart';
import '../../../components/employer/applicants/applicants_skeleton.dart';
import '../../../components/employer/free_plan/upgrade_locked_dialog.dart';
import '../../../components/employer/nav/employer_top_bar.dart';
import '../../../models/employer/applicant.dart';
import '../../../models/employer/applicant_route_args.dart';
import '../../../models/employer/applicant_status.dart';
import '../../../models/employer/free_plan_mask.dart';
import '../../../models/employer/status_action.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../../store/common/user_store.dart';
import '../../../store/employer/applicants_store.dart';
import '../../../store/employer/employer_nav_store.dart';
import '../../../utils/toast.dart';
import '../employer_routes.dart';

const double _kErrorHeight = 380;
const double _kFabClearance = 96;
const int _kInvitedSegment = 1;
const String _kNoJobMessage = 'No Job Found';

/// Applicants tab: the chosen job's applicants with role, status and category,
/// filters, name search and sort. Opens the profile, the Invited page and the
/// Best fit page. Loads the first time the tab is shown.
class ApplicantsScreen extends StatefulWidget {
  const ApplicantsScreen({super.key});

  @override
  State<ApplicantsScreen> createState() => _ApplicantsScreenState();
}

class _ApplicantsScreenState extends State<ApplicantsScreen> with TabRevisit {
  final TextEditingController _search = TextEditingController();
  bool _hasBeenShown = false;
  bool _isFocusQueued = false;

  @override
  void initState() {
    super.initState();
    _search.addListener(_handleSearchChanged);
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  /// Back on the tab: defaults again, unless "View applicants" asked for a
  /// job (that request is opened by [_syncJobFocus]).
  @override
  void onTabRevisit() {
    if (context.read<EmployerNavStore>().applicantsJob != null) return;
    _search.clear();
    context.read<ApplicantsStore>().resetAndLoad();
  }

  void _handleSearchChanged() =>
      context.read<ApplicantsStore>().search(_search.text);

  /// Opens the job a "View applicants" tap asked for, or on first show loads
  /// the default list. The request is taken once.
  void _syncJobFocus({required bool isFirstShow}) {
    if (_isFocusQueued) return;
    _isFocusQueued = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _isFocusQueued = false;
      if (!mounted) return;
      final store = context.read<ApplicantsStore>();
      final focus = context.read<EmployerNavStore>().takeApplicantsJob();
      if (focus != null) {
        store.openJob(jobId: focus.jobId, status: focus.status);
      } else if (isFirstShow) {
        store.load();
      }
    });
  }

  void _openSegment(ApplicantsStore store, int index) {
    final job = store.job;
    if (job == null) return showToast(context, _kNoJobMessage);
    final route = index == _kInvitedSegment
        ? EmployerRoutes.invitedApplicants
        : EmployerRoutes.bestFitApplicants;
    Navigator.pushNamed(
      context,
      route,
      arguments: ApplicantJobArgs(jobId: job.id, jobTitle: job.title),
    );
  }

  void _openApplicant(ApplicantsStore store, Applicant applicant) {
    Navigator.pushNamed(
      context,
      EmployerRoutes.applicantDetail,
      arguments: ApplicantDetailArgs(
        jobId: store.job?.id ?? '',
        professionalId: applicant.professionalId,
      ),
    );
  }

  void _browsePool() =>
      context.read<EmployerNavStore>().select(EmployerTab.pool);

  void _showAll(ApplicantsStore store) {
    _search.clear();
    store.applyStatusAndCategory(
      jobStatus: store.jobStatus,
      category: kAllCategories,
    );
  }

  String _emptyMessage(ApplicantsStore store) {
    if (store.searchText.trim().isNotEmpty) {
      return 'No applicants match "${store.searchText.trim()}". Try another name.';
    }
    if (store.job == null) {
      return 'You have no ${store.jobStatus.toLowerCase()} job posts yet. Try another status, or browse the Pool.';
    }
    if (store.isNarrowed) {
      return 'No applicants match Status: ${store.jobStatus} and Category: ${store.category} for this role. Try another category, or clear the filters.';
    }
    return 'Nobody has applied to this role yet. Browse the Pool to find professionals to invite.';
  }

  @override
  Widget build(BuildContext context) {
    final isShowing = context.select<EmployerNavStore, bool>(
      (nav) => nav.tab == EmployerTab.applicants,
    );
    if (!_hasBeenShown && !isShowing) return const SizedBox.shrink();
    final hasJobRequest = context.select<EmployerNavStore, bool>(
      (nav) => nav.applicantsJob != null,
    );
    if (!_hasBeenShown) {
      _hasBeenShown = true;
      _syncJobFocus(isFirstShow: true);
    } else if (hasJobRequest) {
      _syncJobFocus(isFirstShow: false);
    }
    final store = context.watch<ApplicantsStore>();
    if (store.searchText.isEmpty && _search.text.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _search.clear());
    }
    return ColoredBox(
      color: AppColors.bg,
      child: Column(
        children: [
          const EmployerTopBar(),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.gutter,
              AppSpacing.sm,
              AppSpacing.gutter,
              AppSpacing.xs,
            ),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Semantics(
                header: true,
                child: const Text('Applicants', style: AppText.titleLarge),
              ),
            ),
          ),
          Expanded(
            child: AppRefresh(
              onRefresh: store.refresh,
              failure: () => store.refreshError,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: _slivers(store),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _slivers(ApplicantsStore store) {
    final job = store.job;
    final isFirstLoad = store.isLoading && !store.hasLoaded;
    final visible = store.visible;
    final subtitle = [
      if (job != null) job.postedLabel,
      if (job != null &&
          !store.isNarrowed &&
          store.hasLoaded &&
          !store.isLoading)
        '${store.totalCount} ${store.totalCount == 1 ? 'applicant' : 'applicants'}',
    ].where((part) => part.isNotEmpty).join(' · ');
    return [
      SliverToBoxAdapter(
        child: ApplicantsListHeader(
          roleTitle:
              job?.title ?? (store.hasLoaded ? 'No job posts found' : ''),
          roleSubtitle: subtitle,
          isRoleLoading: isFirstLoad,
          jobStatus: store.jobStatus,
          category: store.category,
          isCategoryActive: store.category != kAllCategories,
          isBestFitEnabled: store.jobStatus == kDefaultJobStatus,
          search: _search,
          filterCount: store.filters.count,
          onRole: () => ApplicantsSheets.pickRole(context, store),
          onStatusAndCategory: () =>
              ApplicantsSheets.pickStatusAndCategory(context, store),
          onSegment: (index) => _openSegment(store, index),
          onFilter: () => ApplicantsSheets.pickFilters(context, store),
        ),
      ),
      if (store.isLoading)
        const SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
          sliver: SliverToBoxAdapter(child: ApplicantsSkeleton()),
        )
      else if (store.error != null)
        SliverToBoxAdapter(
          child: SizedBox(
            height: _kErrorHeight,
            child: ApplicantsErrorView(
              title: 'Could not load applicants',
              message: store.error!,
              onRetry: store.reload,
            ),
          ),
        )
      else if (visible.isEmpty)
        SliverFillRemaining(
          hasScrollBody: false,
          child: ApplicantsEmptyView(
            message: _emptyMessage(store),
            onBrowsePool: _browsePool,
            narrowLabel: store.isNarrowed ? 'Show all categories' : null,
            onNarrow: store.isNarrowed ? () => _showAll(store) : null,
          ),
        )
      else ...[
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.gutter,
              AppSpacing.sm,
              AppSpacing.gutter,
              AppSpacing.xxs,
            ),
            child: ApplicantsResultBar(
              shown: visible.length,
              total: store.totalCount,
              sortLabel:
                  store.statics?.sortOptions
                      .where((o) => o.value == store.sort)
                      .firstOrNull
                      ?.label ??
                  '',
              onSort: () => ApplicantsSheets.pickSort(context, store),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
          sliver: SliverList.separated(
            itemCount: visible.length,
            separatorBuilder: (_, _) =>
                const SizedBox(height: AppSpacing.cardGap),
            itemBuilder: (_, i) => _card(store, visible[i]),
          ),
        ),
      ],
      const SliverToBoxAdapter(child: SizedBox(height: _kFabClearance)),
    ];
  }

  Widget _card(ApplicantsStore store, Applicant applicant) {
    Future<String?> setShortlist(
      ApplicantStatus status, {
      String feedback = '',
    }) => store.setStatus(
      applicant.professionalId,
      status,
      feedback: feedback,
      action: StatusAction.shortlist,
    );
    Future<String?> setReject(ApplicantStatus status, {String feedback = ''}) =>
        store.setStatus(
          applicant.professionalId,
          status,
          feedback: feedback,
          action: StatusAction.reject,
        );
    final isLocked = isFreePricingPlan(
      context.watch<UserStore>().summary?.pricingCategory,
    );
    return ApplicantCard(
      applicant: isLocked ? applicant.masked() : applicant,
      isLocked: isLocked,
      busyAction: store.busyAction(applicant.professionalId),
      onOpen: () => _openApplicant(store, applicant),
      onShortlist: isLocked
          ? () => UpgradeLockedDialog.show(context)
          : () => ApplicantDecisions.toggleShortlist(
              context,
              current: applicant.status,
              setStatus: setShortlist,
            ),
      onReject: isLocked
          ? () => UpgradeLockedDialog.show(context)
          : () => ApplicantDecisions.toggleReject(
              context,
              current: applicant.status,
              applicantName: applicant.fullName,
              reasons: store.statics?.rejectReasons ?? const [],
              setStatus: setReject,
            ),
    );
  }
}
