import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/common/app_routes.dart';
import '../../../models/professional/professional_plan.dart';
import '../../../public/app_icons.dart';
import '../../../store/common/nav_store.dart';
import '../../../store/common/session_store.dart';
import '../../../store/common/user_store.dart';
import '../../../store/professional/tour_store.dart';
import '../../../stylesheet/app_colors.dart';
import '../../common/nav/account_drawer_frame.dart';
import '../pricing/plan_status_chip.dart';
import 'drawer_item.dart';

/// Account menu (312px sheet): community, upgrade plan, help videos, support
/// and sign out.
class AccountDrawer extends StatelessWidget {
  const AccountDrawer({super.key});

  void _go(BuildContext context, String route) {
    Navigator.pop(context);
    Navigator.pushNamed(context, route);
  }

  Future<void> _signOut(BuildContext context) async {
    final session = context.read<SessionStore>();
    final user = context.read<UserStore>();
    final nav = context.read<NavStore>();
    final tour = context.read<TourStore>();
    final navigator = Navigator.of(context);
    tour.reset();
    await session.logout();
    user.clear();
    nav.select(MainTab.home);
    await navigator.pushNamedAndRemoveUntil(AppRoutes.login, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<UserStore>();
    final summary = store.summary;
    final plan = ProfessionalPlan.fromSources(summary: summary);
    return AccountDrawerFrame(
      initials: summary?.initials ?? '2C',
      imagePath: store.photoPath,
      name: summary?.fullName ?? '',
      subtitle: '',
      badge: plan.hasPlan ? PlanStatusChip(plan: plan) : null,
      items: [
        DrawerItem(
          icon: AppIcons.groups,
          label: 'Community',
          onTap: () => _go(context, AppRoutes.community),
        ),
        DrawerItem(
          icon: AppIcons.workspace,
          label: 'Upgrade plan',
          onTap: () => _go(context, AppRoutes.pricing),
        ),
        DrawerItem(
          icon: AppIcons.play,
          label: 'Help videos',
          onTap: () => _go(context, AppRoutes.help),
        ),
        DrawerItem(
          icon: AppIcons.support,
          label: 'Get support',
          onTap: () => _go(context, AppRoutes.help),
        ),
      ],
      footer: DrawerItem(
        icon: AppIcons.logout,
        label: 'Sign out',
        color: AppColors.error,
        onTap: () => _signOut(context),
      ),
    );
  }
}
