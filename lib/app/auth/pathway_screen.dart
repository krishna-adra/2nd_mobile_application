import 'package:flutter/material.dart';

import '../../components/auth/role_card.dart';
import '../../components/common/buttons/accent_button.dart';
import '../../components/common/layout/auth_scaffold.dart';
import '../../components/common/layout/screen_heading.dart';
import '../../public/app_icons.dart';
import '../../stylesheet/app_spacing.dart';
import '../../utils/toast.dart';
import '../common/app_routes.dart';
import '../employer/employer_routes.dart';

/// A role card; [route] is where signup starts, or null while the role is web-only.
typedef _Role = ({String title, String blurb, IconData icon, String? route});

const List<_Role> _roles = [
  (
    title: 'Professional',
    blurb: 'Full-time roles, advisory work and board seats.',
    icon: AppIcons.roleProfessional,
    route: AppRoutes.signupAccount,
  ),
  (
    title: 'Employer',
    blurb: 'Hire experienced leaders, CXOs and advisors.',
    icon: AppIcons.roleEmployer,
    route: EmployerRoutes.signupAccount,
  ),
  (
    title: 'Partner',
    blurb: 'Offer programmes and services to members.',
    icon: AppIcons.rolePartner,
    route: null,
  ),
];

/// Role selection. The app serves professionals and employers; partners stay on the web.
class PathwayScreen extends StatefulWidget {
  const PathwayScreen({super.key});

  @override
  State<PathwayScreen> createState() => _PathwayScreenState();
}

class _PathwayScreenState extends State<PathwayScreen> {
  int _selected = 0;

  void _continue() {
    final role = _roles[_selected];
    final route = role.route;
    if (route == null) {
      showToast(context, '${role.title} accounts are available on the website');
      return;
    }
    Navigator.pushNamed(context, route);
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      topSpacing: AppSpacing.section,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ScreenHeading(
            title: 'Choose your\npathway',
            subtitle: 'You can switch later from your profile.',
          ),
          const SizedBox(height: AppSpacing.lg),
          for (final (index, role) in _roles.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: RoleCard(
                title: role.title,
                blurb: role.blurb,
                icon: role.icon,
                isSelected: index == _selected,
                onTap: () => setState(() => _selected = index),
              ),
            ),
        ],
      ),
      bottom: AccentButton(label: 'Continue', onPressed: _continue),
    );
  }
}
