import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/common/app_routes.dart';
import '../../../app/employer/employer_routes.dart';
import '../../../models/employer/employer_avatar.dart';
import '../../../models/employer/employer_plan.dart';
import '../../../models/employer/employer_role_label.dart';
import '../../../models/employer/employer_subscription.dart';
import '../../../models/employer/org_initials.dart';
import '../../../public/app_icons.dart';
import '../../../store/common/session_store.dart';
import '../../../store/common/user_store.dart';
import '../../../store/employer/employer_nav_store.dart';
import '../../../store/employer/employer_profile_store.dart';
import '../../../stylesheet/app_colors.dart';
import '../../common/chips/meta_pill.dart';
import '../../common/nav/account_drawer_frame.dart';
import '../../professional/nav/drawer_item.dart';
import 'employer_drawer_avatar.dart';

/// Employer account menu (board App-Emp-Drawer): My profile, Upgrade, Help,
/// Get support and Sign out. As on the web, recruiters do not see Upgrade and
/// while the payment is incomplete only Sign out is offered.
class EmployerAccountDrawer extends StatelessWidget {
  const EmployerAccountDrawer({super.key});

  void _openProfile(BuildContext context) {
    Navigator.pop(context);
    context.read<EmployerNavStore>().select(EmployerTab.profile);
  }

  void _go(BuildContext context, String route) {
    Navigator.pop(context);
    Navigator.pushNamed(context, route);
  }

  Future<void> _signOut(BuildContext context) async {
    final session = context.read<SessionStore>();
    final user = context.read<UserStore>();
    final nav = context.read<EmployerNavStore>();
    final navigator = Navigator.of(context);
    await session.logout();
    user.clear();
    nav.select(EmployerTab.home);
    await navigator.pushNamedAndRemoveUntil(AppRoutes.login, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<UserStore>();
    final summary = store.summary;
    final isBlocked =
        summary != null && isEmployerPaymentIncomplete(summary.paymentStatus);
    final canUpgrade = summary == null || !summary.isRecruiter;
    final org = context.watch<EmployerProfileStore>().profile;
    final orgName = org?.companyName ?? summary?.companyName ?? '';
    final subscription = EmployerSubscription.fromSources(summary: summary);
    final plan = subscription.hasPlan
        ? subscription.badgeLabel
        : employerPlanLabel(summary?.pricingCategory ?? '');
    final initials =
        org?.initials ??
        (orgInitials(orgName).isEmpty
            ? summary?.initials ?? '2C'
            : orgInitials(orgName));
    final imagePath = employerAvatarPath(store, org);
    final person = [
      summary?.fullName ?? '',
      employerRoleLabel(summary?.userRole ?? ''),
    ].where((p) => p.isNotEmpty).join(' · ');
    return AccountDrawerFrame(
      initials: initials,
      avatar: EmployerDrawerAvatar(initials: initials, imagePath: imagePath),
      name: orgName.isEmpty ? summary?.fullName ?? '' : orgName,
      subtitle: person,
      badge: plan.isEmpty
          ? null
          : MetaPill(
              label: plan,
              icon: AppIcons.workspace,
              background: AppColors.primaryTint,
              foreground: AppColors.primaryDark,
            ),
      items: isBlocked
          ? const []
          : [
              DrawerItem(
                icon: AppIcons.person,
                label: 'My profile',
                onTap: () => _openProfile(context),
              ),
              if (canUpgrade)
                DrawerItem(
                  icon: AppIcons.workspace,
                  label: 'Upgrade',
                  onTap: () => _go(context, EmployerRoutes.pricing),
                ),
              DrawerItem(
                icon: AppIcons.play,
                label: 'Help',
                onTap: () => _go(context, EmployerRoutes.help),
              ),
              DrawerItem(
                icon: AppIcons.support,
                label: 'Get support',
                onTap: () => _go(context, EmployerRoutes.help),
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
