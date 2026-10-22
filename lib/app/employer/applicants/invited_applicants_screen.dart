import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../components/common/layout/app_refresh.dart';
import '../../../components/common/layout/refreshable_state.dart';
import '../../../components/employer/applicants/applicants_empty_view.dart';
import '../../../components/employer/applicants/applicants_error_view.dart';
import '../../../components/employer/applicants/applicants_page_header.dart';
import '../../../components/employer/applicants/invited_applicant_card.dart';
import '../../../components/employer/applicants/outreach_job_title.dart';
import '../../../components/employer/applicants/outreach_list_skeleton.dart';
import '../../../components/professional/jobs/job_filter_chip.dart';
import '../../../components/professional/jobs/job_search_bar.dart';
import '../../../json/employer/applicants_json.dart';
import '../../../models/employer/applicant_route_args.dart';
import '../../../models/employer/invited_applicant.dart';
import '../../../public/app_icons.dart';
import '../../../store/employer/employer_nav_store.dart';
import '../../../store/employer/invited_applicants_store.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../employer_routes.dart';

/// Professionals the employer invited to apply for one job, filtered by how
/// they were invited. Arguments: [ApplicantJobArgs].
class InvitedApplicantsScreen extends StatefulWidget {
  const InvitedApplicantsScreen({super.key, required this.args});

  final ApplicantJobArgs args;

  @override
  State<InvitedApplicantsScreen> createState() =>
      _InvitedApplicantsScreenState();
}

class _InvitedApplicantsScreenState extends State<InvitedApplicantsScreen> {
  final TextEditingController _search = TextEditingController();
  List<ApplicantChoice> _filters = const [];
  bool _hasStarted = false;

  @override
  void initState() {
    super.initState();
    ApplicantsJson.load().then((json) {
      if (mounted) setState(() => _filters = json.invitedFilters);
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

  Future<void> _load() => context.read<InvitedApplicantsStore>().load(
    jobId: widget.args.jobId,
    jobTitle: widget.args.jobTitle,
  );

  void _handleSearch(String text) =>
      context.read<InvitedApplicantsStore>().search(text);

  void _handleClearSearch() {
    _search.clear();
    _handleSearch('');
  }

  void _handleBrowsePool() {
    context.read<EmployerNavStore>().select(EmployerTab.pool);
    Navigator.popUntil(
      context,
      (route) => route.isFirst || route.settings.name == EmployerRoutes.home,
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<InvitedApplicantsStore>();
    final visible = store.visible;
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const ApplicantsPageHeader(title: 'Invited applicants'),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.gutter,
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: OutreachJobTitle(title: store.jobTitle),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.gutter,
                AppSpacing.xxs,
                AppSpacing.gutter,
                0,
              ),
              child: Wrap(
                spacing: AppSpacing.xs,
                children: [
                  for (final filter in _filters)
                    JobFilterChip(
                      label: filter.label,
                      isSelected: filter.value == store.mode,
                      leadingIcon: AppIcons.check,
                      onTap: () => store.setMode(filter.value),
                    ),
                ],
              ),
            ),
            JobSearchBar(
              controller: _search,
              hint: 'Search by user id, skill, experience, education',
              onSubmitted: _handleSearch,
              onClear: _handleClearSearch,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.gutter,
                AppSpacing.sm,
                AppSpacing.gutter,
                AppSpacing.xxs,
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
                    'Latest first',
                    style: AppText.labelLarge.copyWith(color: AppColors.subtle),
                  ),
                ],
              ),
            ),
            Expanded(child: _body(store, visible)),
          ],
        ),
      ),
    );
  }

  Widget _body(InvitedApplicantsStore store, List<InvitedApplicant> visible) {
    if (!_hasStarted || store.isLoading) {
      return const SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.gutter,
          AppSpacing.xs,
          AppSpacing.gutter,
          0,
        ),
        child: OutreachListSkeleton(label: 'Loading invited applicants'),
      );
    }
    if (store.error != null) {
      return RefreshableState(
        onRefresh: store.refresh,
        child: ApplicantsErrorView(
          title: 'Could not load invited applicants',
          message: store.error!,
          onRetry: _load,
        ),
      );
    }
    if (visible.isEmpty) {
      return RefreshableState(
        onRefresh: store.refresh,
        failure: () => store.refreshError,
        child: ApplicantsEmptyView(
          isScrollable: true,
          message: store.mode.isEmpty && store.searchText.isEmpty
              ? 'You have not invited anyone to apply for this job yet. Invite professionals from Best fit or the Pool.'
              : 'No invited applicants match your filter. Try another one.',
          onBrowsePool: _handleBrowsePool,
        ),
      );
    }
    return AppRefresh(
      onRefresh: store.refresh,
      failure: () => store.refreshError,
      child: _list(visible),
    );
  }

  Widget _list(List<InvitedApplicant> visible) {
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.gutter,
        AppSpacing.xs,
        AppSpacing.gutter,
        AppSpacing.lg,
      ),
      itemCount: visible.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.cardGap),
      itemBuilder: (_, i) => InvitedApplicantCard(
        applicant: visible[i],
        onOpen: () => Navigator.pushNamed(
          context,
          EmployerRoutes.poolProfile,
          arguments: visible[i].professionalId,
        ),
      ),
    );
  }
}
