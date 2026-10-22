import 'package:flutter/widgets.dart';

import '../../../components/common/nav/floating_bottom_nav.dart';
import '../../../components/professional/tour/tour_keys.dart';
import '../../../public/app_icons.dart';
import '../../../store/employer/employer_nav_store.dart';
import '../applicants/applicants_screen.dart';
import '../home/employer_home_screen.dart';
import '../pool/employer_pool_screen.dart';
import '../profile/employer_profile_screen.dart';

/// The body of each employer tab, one line per tab. Replace a tab's
/// `EmployerTabHost` with the real screen when it is built, e.g.
/// `EmployerTab.pool: PoolScreen(),`. A tab screen renders its own
/// `EmployerTopBar` and no Scaffold (the shell owns it and the drawer).
const Map<EmployerTab, Widget> employerTabs = {
  EmployerTab.home: EmployerHomeScreen(),
  EmployerTab.applicants: ApplicantsScreen(),
  EmployerTab.pool: EmployerPoolScreen(),
  EmployerTab.profile: EmployerProfileScreen(),
};

/// Bottom-bar entries, in [EmployerTab] order (board App-Emp-Home: Home,
/// Applicants, Pool, Me).
final List<NavDestination> employerDestinations = [
  (
    label: 'Home',
    icon: AppIcons.jobsOutline,
    activeIcon: AppIcons.jobs,
    key: null,
  ),
  (
    label: 'Applicants',
    icon: AppIcons.groupsOutline,
    activeIcon: AppIcons.groups,
    key: TourKeys.navApplicants,
  ),
  (
    label: 'Pool',
    icon: AppIcons.personSearchOutline,
    activeIcon: AppIcons.personSearch,
    key: TourKeys.navPool,
  ),
  (
    label: 'Me',
    icon: AppIcons.companyOutline,
    activeIcon: AppIcons.company,
    key: null,
  ),
];
