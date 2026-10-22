import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../components/professional/jobs/jobs_tab_bar.dart';
import '../../../components/professional/jobs/jobs_header.dart';
import '../../../store/professional/jobs_store.dart';
import '../../../store/common/nav_store.dart';
import '../../../models/common/user_summary.dart';
import '../../../store/common/user_store.dart';
import '../../../stylesheet/app_colors.dart';
import '../../common/app_routes.dart';
import '../../../components/common/layout/keep_alive_page.dart';
import '../../../components/common/layout/tab_host.dart';
import '../../../components/common/layout/tab_revisit.dart';
import 'jobs_tab_view.dart';

const Duration _kPageDuration = Duration(milliseconds: 250);

/// Jobs tab: All jobs, Recommended, Applied and Saved lists. Opens on the
/// sub-tab in [NavStore.jobsSubTab] and loads a list the first time it shows.
class JobsScreen extends StatefulWidget {
  const JobsScreen({super.key});

  @override
  State<JobsScreen> createState() => _JobsScreenState();
}

class _JobsScreenState extends State<JobsScreen> with TabRevisit {
  late int _index = context.read<NavStore>().jobsSubTab;
  late int _seenNavSubTab = _index;
  late final PageController _pages = PageController(initialPage: _index);

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  /// Back on the tab: every list starts from its defaults; the build that
  /// follows the tab change loads the visible one (All jobs, or the sub-tab a
  /// handoff asked for) again.
  @override
  void onTabRevisit() => context.read<JobsStore>().resetAll();

  /// Tab tap: slide to the page; [_syncIndex] then runs from the page change.
  void _select(int index) => _pages.animateToPage(
    index,
    duration: _kPageDuration,
    curve: Curves.easeOut,
  );

  void _syncIndex(int index) {
    final nav = context.read<NavStore>();
    setState(() => _index = index);
    _seenNavSubTab = index;
    nav.setJobsSubTab(index);
    TabHostScope.maybeOf(context)?.scrollToTop();
  }

  /// Built once so a nav change never rebuilds the four list views.
  final List<Widget> _pageViews = [
    for (final tab in JobsTab.values)
      KeepAlivePage(
        child: JobsTabView(key: ValueKey(tab), tab: tab),
      ),
  ];

  void _loadVisibleList(NavStore nav, UserSummary? summary) {
    final tab = JobsTab.values[_index];
    if (nav.tab != MainTab.jobs ||
        (tab == JobsTab.recommended && summary == null)) {
      return;
    }
    final store = context.read<JobsStore>();
    store.defaultCountry = summary?.country ?? store.defaultCountry;
    final users = context.read<UserStore>();
    final mustWait =
        tab == JobsTab.all && summary == null && users.error == null;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (mustWait) {
        // The web sends the user's country, so All jobs waits for the summary.
        unawaited(users.load());
      } else {
        store.load(tab, profilePercentage: summary?.profilePercentage ?? 0);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final nav = context.watch<NavStore>();
    final summary = context.select<UserStore, UserSummary?>((u) => u.summary);
    // A failed summary call must not keep All jobs waiting forever.
    context.select<UserStore, String?>((u) => u.error);
    if (nav.jobsSubTab != _seenNavSubTab) {
      _seenNavSubTab = nav.jobsSubTab;
      _index = nav.jobsSubTab;
      final target = _index;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_pages.hasClients) _pages.jumpToPage(target);
      });
    }
    _loadVisibleList(nav, summary);
    return ColoredBox(
      color: AppColors.bg,
      child: SafeArea(
        child: Column(
          children: [
            JobsHeader(
              notificationCount: summary?.notificationCount ?? 0,
              initials: summary?.initials ?? '2C',
              imagePath: context.read<UserStore>().photoPath,
              onBell: () =>
                  Navigator.pushNamed(context, AppRoutes.notifications),
              onAvatar: () => Scaffold.of(context).openDrawer(),
            ),
            JobsTabBar(selectedIndex: _index, onSelected: _select),
            Expanded(
              child: PageView(
                controller: _pages,
                onPageChanged: _syncIndex,
                children: _pageViews,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
