import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../components/common/layout/app_refresh.dart';
import '../../../components/employer/home/home_detail_action_bar.dart';
import '../../../components/employer/home/home_detail_header_card.dart';
import '../../../components/employer/home/home_detail_sections.dart';
import '../../../components/employer/home/home_detail_skeleton.dart';
import '../../../components/professional/agents/navi_fab.dart';
import '../../../components/professional/profile/load_error_view.dart';
import '../../../components/professional/profile/page_header.dart';
import '../../../models/employer/home_job.dart';
import '../../../models/employer/org_initials.dart';
import '../../../public/app_icons.dart';
import '../../../store/common/user_store.dart';
import '../../../store/employer/employer_home_store.dart';
import '../../../store/employer/home_job_detail_store.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../common/offline/offline_view.dart';
import '../employer_routes.dart';
import 'home_job_actions.dart';

const double _kBodyBottomPadding = 96;

/// A job post in full (board App-Emp-JobDetails). It opens with the card's
/// numbers and loads the rest; the header menu and the bottom bar run the
/// same flows as the Home card.
class EmployerJobDetailsScreen extends StatefulWidget {
  const EmployerJobDetailsScreen({super.key, required this.job});

  final HomeJob job;

  @override
  State<EmployerJobDetailsScreen> createState() =>
      _EmployerJobDetailsScreenState();
}

class _EmployerJobDetailsScreenState extends State<EmployerJobDetailsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<HomeJobDetailStore>().load(widget.job);
    });
  }

  /// The card as the list holds it now (assigning changes its manager).
  HomeJob _current(EmployerHomeStore home) {
    final jobs = home.dashboard?.jobs ?? const <HomeJob>[];
    return jobs.firstWhere(
      (j) => j.id == widget.job.id,
      orElse: () => widget.job,
    );
  }

  Future<void> _refresh() async {
    final store = context.read<HomeJobDetailStore>();
    await Future.wait([
      store.refresh(widget.job),
      context.read<EmployerHomeStore>().refresh(),
    ]);
  }

  void _leave(bool didLeave) {
    if (didLeave && mounted) Navigator.pop(context);
  }

  Future<void> _openMenu(HomeJob job) async =>
      _leave(await HomeJobActions.openMenu(context, job, includeView: false));

  Future<void> _close(HomeJob job) async =>
      _leave(await HomeJobActions.closeJob(context, job));

  Future<void> _delete(HomeJob job) async =>
      _leave(await HomeJobActions.deleteJob(context, job));

  Widget _sections(HomeJobDetailStore store) {
    final detail = store.detail;
    if (store.isOffline) {
      return OfflineView(onRetry: () => store.load(widget.job));
    }
    if (store.isLoading || store.jobId != widget.job.id) {
      return const HomeDetailSkeleton();
    }
    if (store.error != null || detail == null) {
      return LoadErrorView(
        message: store.error ?? '',
        onRetry: () => store.load(widget.job),
      );
    }
    return HomeDetailSections(detail: detail);
  }

  @override
  Widget build(BuildContext context) {
    final job = _current(context.watch<EmployerHomeStore>());
    final detailStore = context.watch<HomeJobDetailStore>();
    final orgName = context.select<UserStore, String>(
      (user) => user.summary?.companyName ?? '',
    );
    return Scaffold(
      backgroundColor: AppColors.bg,
      floatingActionButton: const NaviFab(route: EmployerRoutes.navi),
      bottomNavigationBar: HomeDetailActionBar(
        status: job.status,
        onViewApplicants: () => HomeJobActions.viewApplicants(context, job),
        onEdit: () => HomeJobActions.editJob(context, job),
        onClose: () => _close(job),
        onDelete: () => _delete(job),
      ),
      body: Column(
        children: [
          PageHeader(
            title: 'Job details',
            actions: [
              IconButton(
                tooltip: 'More actions',
                onPressed: () => _openMenu(job),
                icon: const Icon(AppIcons.moreVertical, color: AppColors.ink),
              ),
            ],
          ),
          Expanded(
            child: AppRefresh(
              onRefresh: _refresh,
              failure: () => detailStore.refreshError ?? detailStore.error,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.gutter,
                  AppSpacing.md,
                  AppSpacing.gutter,
                  _kBodyBottomPadding,
                ),
                children: [
                  HomeDetailHeaderCard(
                    job: job,
                    orgName: orgName,
                    orgInitials: orgInitials(orgName),
                  ),
                  const SizedBox(height: 14),
                  _sections(detailStore),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
