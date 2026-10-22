import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../components/common/layout/refreshable_state.dart';
import '../../../components/common/layout/tab_revisit.dart';
import '../../../components/employer/home/home_header.dart';
import '../../../components/employer/home/home_job_list.dart';
import '../../../components/employer/nav/employer_top_bar.dart';
import '../../../components/employer/tour/employer_home_tour.dart';
import '../../../components/professional/tour/tour_keys.dart';
import '../../../components/professional/profile/load_error_view.dart';
import '../../../store/common/user_store.dart';
import '../../../store/employer/employer_home_store.dart';
import '../../../stylesheet/app_colors.dart';
import '../../common/offline/offline_view.dart';
import 'home_job_actions.dart';

/// The employer Home tab (boards App-Emp-Home, -HomeLoading, -HomeEmpty,
/// -HomeSort, -HomeStatus): the organisation header, plan allowances, search,
/// sort and status filters, "Post a job" and the job post cards. Tab bodies
/// have no Scaffold; the shell owns it and the drawer.
class EmployerHomeScreen extends StatefulWidget {
  const EmployerHomeScreen({super.key});

  @override
  State<EmployerHomeScreen> createState() => _EmployerHomeScreenState();
}

class _EmployerHomeScreenState extends State<EmployerHomeScreen>
    with TabRevisit {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<EmployerHomeStore>().load();
      context.read<UserStore>().load();
    });
  }

  @override
  void onTabRevisit() {
    context.read<EmployerHomeStore>().resetAndLoad();
    context.read<UserStore>().refresh();
  }

  Widget _body(EmployerHomeStore store) {
    if (store.isOffline && store.dashboard == null) {
      return RefreshableState(
        onRefresh: store.refresh,
        child: OfflineView(onRetry: store.load),
      );
    }
    final error = store.error;
    if (error != null && store.dashboard == null) {
      return RefreshableState(
        onRefresh: store.refresh,
        child: LoadErrorView(message: error, onRetry: store.load),
      );
    }
    return HomeJobList(
      onPostJob: () => HomeJobActions.postJob(context),
      onMenu: (job) => HomeJobActions.openMenu(context, job),
      onStatus: (job) => HomeJobActions.changeStatus(context, job),
      onViewApplicants: (job) => HomeJobActions.viewApplicants(context, job),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<EmployerHomeStore>();
    final orgName = context.select<UserStore, String>(
      (user) => user.summary?.companyName ?? '',
    );
    return ColoredBox(
      color: AppColors.bg,
      child: Column(
        children: [
          EmployerTopBar(avatarKey: TourKeys.accountMenu),
          const EmployerHomeTour(),
          HomeHeader(orgName: orgName),
          Expanded(child: _body(store)),
        ],
      ),
    );
  }
}
