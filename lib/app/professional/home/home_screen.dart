import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../components/common/layout/app_refresh.dart';
import '../../../components/common/layout/refreshable_state.dart';
import '../../../components/common/layout/tab_revisit.dart';
import '../../../components/professional/home/home_content.dart';
import '../../../components/professional/home/home_header.dart';
import '../../../components/professional/home/profile_overlay_sheet.dart';
import '../../../components/professional/profile/load_error_view.dart';
import '../../../components/professional/tour/tour_gate.dart';
import '../../../components/professional/tour/tour_tab_visibility.dart';
import '../../../json/professional/tour_json.dart';
import '../../../models/common/user_summary.dart';
import '../../../models/professional/home_data.dart';
import '../../../store/common/nav_store.dart';
import '../../../store/common/user_store.dart';
import '../../../store/professional/home_store.dart';
import '../../../store/common/session_store.dart';
import '../../../store/professional/profile_overlay_store.dart';
import '../../../store/professional/tour_store.dart';
import '../../../stylesheet/app_colors.dart';
import '../../common/app_routes.dart';
import '../../common/offline/offline_view.dart';
import '../agents/agents_routes.dart';
import '../jobs/jobs_routes.dart';
import '../notifications/notification_prompt.dart';

bool _hasHomeData(HomeStore store) => store.data != null;

const int _kJobsSubTabAll = 0;
const int _kJobsSubTabRecommended = 1;

/// Home tab: greeting, profile completion, events, jobs, shortcuts and the
/// founders' message. Which jobs block shows follows the profile percentage.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TabRevisit {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  /// Back on the tab: Home and the account summary load again with the skeleton.
  @override
  void onTabRevisit() {
    context.read<UserStore>().refresh();
    context.read<HomeStore>().resetAndLoad();
  }

  /// Loads Home, then runs the first-visit prompts in the web's order: the
  /// profile overlay, then the tour, then (once, after the tour) notification
  /// permission.
  Future<void> _load() async {
    final overlay = context.read<ProfileOverlayStore>();
    final loginFlag = context.read<SessionStore>().session?.showProfileOverlay;
    await context.read<HomeStore>().load();
    await overlay.ensureLoaded(loginFlag: loginFlag);
    if (!mounted) return;
    if (overlay.isActive) await _showProfileOverlay();
    if (!mounted) return;
    final tour = context.read<TourStore>();
    await tour.whenReady();
    if (!mounted || tour.showHome) return;
    await NotificationPrompt.maybeShow(context);
  }

  Future<void> _showProfileOverlay() async {
    final user = context.read<UserStore>().summary;
    final result = await ProfileOverlaySheet.show(
      context,
      name: user?.fullName ?? '',
      email: user?.email ?? context.read<SessionStore>().session?.email ?? '',
    );
    if (mounted && result == ProfileOverlayResult.edit) {
      _openTab(MainTab.profile);
    }
  }

  Future<void> _handleTourFinished() async {
    await context.read<TourStore>().clearHome();
    if (mounted) await NotificationPrompt.maybeShow(context);
  }

  void _openTab(MainTab tab, {int? jobsSubTab}) =>
      context.read<NavStore>().select(tab, jobsSubTab: jobsSubTab);

  Future<void> _reload(HomeStore store) async {
    await context.read<UserStore>().refresh();
    await store.refresh();
  }

  /// Web: the "Take a tour of our platform" button pushes `/professional/help`.
  void _handleTakeTour() => Navigator.pushNamed(context, AppRoutes.help);

  void _handleExploreJobs({required bool isFeatured}) => _openTab(
    MainTab.jobs,
    jobsSubTab: isFeatured ? _kJobsSubTabRecommended : _kJobsSubTabAll,
  );

  /// "Build My Resume" and the 2C Resume Builder link open Navi's resume
  /// builder directly (web: `/professional/2c_agent/resume_builder`).
  void _openResumeBuilder() =>
      Navigator.pushNamed(context, AgentsRoutes.resumeBuilder);

  Widget _header(UserSummary? user, HomeData? data) {
    final fallbackName = data?.userName.split(' ').first ?? '';
    return HomeHeader(
      initials: user?.initials ?? '2C',
      imagePath: context.read<UserStore>().photoPath,
      firstName: user == null || user.firstName.isEmpty
          ? fallbackName
          : user.firstName,
      notificationCount: user?.notificationCount ?? 0,
      onAvatarTap: () => Scaffold.of(context).openDrawer(),
      onBellTap: () => Navigator.pushNamed(context, AppRoutes.notifications),
    );
  }

  Widget _content(HomeStore store, UserSummary? user) {
    final data = store.data;
    return AppRefresh(
      onRefresh: () => _reload(store),
      failure: () => store.error,
      child: HomeContent(
        header: _header(user, data),
        data: data,
        percent: user?.profilePercentage ?? data?.profilePercentage ?? 0,
        isLoading: store.isLoading,
        onCompleteProfile: () => _openTab(MainTab.profile),
        onExploreLearning: () => _openTab(MainTab.learn),
        onSeeEvents: () => _openTab(MainTab.learn),
        onOpenEvent: (_) => _openTab(MainTab.learn),
        onExploreJobs: _handleExploreJobs,
        onOpenJob: (job) =>
            Navigator.pushNamed(context, JobsRoutes.detail, arguments: job),
        onJobs: () => _openTab(MainTab.jobs),
        onCommunity: () => Navigator.pushNamed(context, AppRoutes.community),
        onAgents: () => _openTab(MainTab.agents),
        onTakeTour: _handleTakeTour,
        onBuildResume: _openResumeBuilder,
        onResumeBuilder: _openResumeBuilder,
        onJobScout: () => Navigator.pushNamed(context, AgentsRoutes.jobScout),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<HomeStore>();
    final user = context.select<UserStore, UserSummary?>((u) => u.summary);
    if (store.isOffline && store.data == null) {
      return RefreshableState(
        onRefresh: () => _reload(store),
        failure: () => store.error,
        child: OfflineView(onRetry: store.refresh),
      );
    }
    final overlayActive = context.select<ProfileOverlayStore, bool>(
      (o) => o.isActive,
    );
    final failed = store.error != null && store.data == null;
    return Stack(
      fit: StackFit.expand,
      children: [
        ColoredBox(
          color: AppColors.bg,
          child: failed
              ? RefreshableState(
                  onRefresh: () => _reload(store),
                  child: LoadErrorView(
                    message: store.error!,
                    onRetry: store.refresh,
                  ),
                )
              : _content(store, user),
        ),
        TourGate<HomeStore>(
          flag: kShowHomeTourKey,
          isShowing: professionalTabShowing(MainTab.home),
          isBlocked: overlayActive,
          hasData: _hasHomeData,
          steps: context.read<TourJson>().home,
          onFinish: _handleTourFinished,
        ),
      ],
    );
  }
}
