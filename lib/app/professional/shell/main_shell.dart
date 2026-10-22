import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../components/common/layout/lazy_tab_stack.dart';
import '../../../components/common/nav/floating_bottom_nav.dart';
import '../../../components/professional/agents/navi_fab.dart';
import '../../../components/professional/nav/account_drawer.dart';
import '../../../components/professional/tour/tour_keys.dart';
import '../../../public/app_icons.dart';
import '../../../store/common/nav_store.dart';
import '../../../store/common/user_store.dart';
import '../../../stylesheet/app_spacing.dart';
import '../agents/agents_screen.dart';
import '../home/home_screen.dart';
import '../jobs/jobs_screen.dart';
import '../learn/learn_screen.dart';
import '../profile/profile_screen.dart';

const List<MainTab> _order = [
  MainTab.home,
  MainTab.jobs,
  MainTab.learn,
  MainTab.agents,
  MainTab.profile,
];

const List<NavDestination> _destinations = [
  (label: 'Home', icon: AppIcons.home, activeIcon: AppIcons.home, key: null),
  (
    label: 'Jobs',
    icon: AppIcons.jobsOutline,
    activeIcon: AppIcons.jobs,
    key: null,
  ),
  (
    label: 'Learn',
    icon: AppIcons.learnOutline,
    activeIcon: AppIcons.learn,
    key: null,
  ),
  (
    label: 'Agents',
    icon: AppIcons.agentsOutline,
    activeIcon: AppIcons.agents,
    key: null,
  ),
  (
    label: 'Me',
    icon: AppIcons.profileOutline,
    activeIcon: AppIcons.profile,
    key: null,
  ),
];

const Map<MainTab, Widget> _screens = {
  MainTab.home: HomeScreen(),
  MainTab.jobs: JobsScreen(),
  MainTab.learn: LearnScreen(),
  MainTab.agents: AgentsScreen(),
  MainTab.profile: ProfileScreen(),
};

final Map<MainTab, GlobalKey> _tourKeys = {
  MainTab.learn: TourKeys.navLearn,
  MainTab.jobs: TourKeys.navJobs,
};

/// Built once: stable destinations keep the bar's items from re-diffing.
final List<NavDestination> _navDestinations = [
  for (var i = 0; i < _destinations.length; i++)
    (
      label: _destinations[i].label,
      icon: _destinations[i].icon,
      activeIcon: _destinations[i].activeIcon,
      key: _tourKeys[_order[i]],
    ),
];

/// Signed-in frame: five tabs kept alive, the floating bottom navigation, the
/// Navi button and the account drawer. Tab screens render only their body (no
/// Scaffold of their own) and open the drawer with `Scaffold.of(context).openDrawer()`.
/// The shell itself never rebuilds on a tab change: the stack and the bar each
/// listen to [NavStore] on their own.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  final LazyTabsController _tabs = LazyTabsController(_order.length);
  late final NavStore _nav = context.read<NavStore>();

  @override
  void initState() {
    super.initState();
    // Loading notifies listeners; doing it during the first build throws.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<UserStore>().load();
    });
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  void _handleSelected(int i) {
    if (_order[i] == _nav.tab) {
      _tabs.retap(i);
    } else {
      _nav.select(_order[i]);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AccountDrawer(),
      body: LazyTabStack(
        controller: _tabs,
        listenable: _nav,
        currentIndex: () => _nav.tab.index,
        tabs: [for (final tab in _order) _screens[tab]!],
      ),
      floatingActionButton: const Padding(
        padding: EdgeInsets.only(right: AppSpacing.xxs),
        child: NaviFab(),
      ),
      bottomNavigationBar: ListenableBuilder(
        listenable: _nav,
        builder: (_, _) => FloatingBottomNav(
          selectedIndex: _nav.tab.index,
          onSelected: _handleSelected,
          destinations: _navDestinations,
        ),
      ),
    );
  }
}
