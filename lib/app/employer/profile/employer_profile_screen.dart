import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../components/common/layout/app_refresh.dart';
import '../../../components/common/layout/refreshable_state.dart';
import '../../../components/common/layout/tab_revisit.dart';
import '../../../models/common/user_summary.dart';

import '../../../components/employer/nav/employer_top_bar.dart';
import '../../../components/employer/pool/pool_error_view.dart';
import '../../../components/employer/profile/employer_profile_skeleton.dart';
import '../../../components/employer/profile/org_about_card.dart';
import '../../../components/employer/profile/org_details_card.dart';
import '../../../components/employer/profile/org_logo_card.dart';
import '../../../components/employer/profile/team_card.dart';
import '../../../models/employer/employer_org_profile.dart';
import '../../../models/employer/team_access.dart';
import '../../../store/common/user_store.dart';
import '../../../store/employer/employer_profile_store.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/offline/network_error.dart';
import '../employer_routes.dart';
import 'employer_profile_routes.dart';
import 'profile_actions.dart';

/// Space under the last card so the floating bottom bar and the Navi button
/// never cover it.
const double _kBottomClearance = 112;

/// Me tab (boards App-Emp-Profile and its sheets): the organisation logo,
/// details, about text and the hiring team. Owners and admins edit; recruiters
/// only look. Renders its own `EmployerTopBar` and no Scaffold.
class EmployerProfileScreen extends StatefulWidget {
  const EmployerProfileScreen({super.key});

  @override
  State<EmployerProfileScreen> createState() => _EmployerProfileScreenState();
}

class _EmployerProfileScreenState extends State<EmployerProfileScreen>
    with TabRevisit {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(context.read<EmployerProfileStore>().load());
    });
  }

  @override
  void onTabRevisit() =>
      unawaited(context.read<EmployerProfileStore>().resetAndLoad());

  Widget _body(EmployerProfileStore store, TeamViewer viewer) {
    final profile = store.profile;
    if (profile == null) {
      if (store.error != null || store.isOffline) {
        return RefreshableState(
          onRefresh: store.refresh,
          child: PoolErrorView(
            title: 'Could not load your organisation',
            message: store.error ?? kOfflineMessage,
            onRetry: store.refresh,
          ),
        );
      }
      return const EmployerProfileSkeleton();
    }
    final canEditOrg = !viewer.isRecruiter;
    return AppRefresh(
      onRefresh: store.refresh,
      failure: () => store.error ?? (store.isOffline ? kOfflineMessage : null),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.gutter,
          AppSpacing.xxs,
          AppSpacing.gutter,
          _kBottomClearance,
        ),
        children: [
          OrgLogoCard(
            profile: profile,
            canEditLogo: canEditOrg,
            onChangeLogo: () => ProfileActions.changeLogo(context, profile),
          ),
          const SizedBox(height: AppSpacing.md),
          OrgDetailsCard(
            profile: profile,
            canEdit: canEditOrg,
            onEdit: () => Navigator.pushNamed(
              context,
              EmployerProfileRoutes.editOrganisation,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          OrgAboutCard(
            profile: profile,
            canEdit: canEditOrg,
            onEdit: () =>
                Navigator.pushNamed(context, EmployerProfileRoutes.editAbout),
          ),
          const SizedBox(height: AppSpacing.md),
          _team(profile, viewer),
        ],
      ),
    );
  }

  Widget _team(EmployerOrgProfile profile, TeamViewer viewer) {
    return TeamCard(
      profile: profile,
      viewer: viewer,
      onAdd: () => ProfileActions.editMember(context),
      onEdit: (member) => ProfileActions.editMember(context, member: member),
      onDelete: (member) => ProfileActions.deleteMember(
        context,
        member: member,
        organisation: profile.companyName,
      ),
      onUpgrade: () => Navigator.pushNamed(context, EmployerRoutes.pricing),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<EmployerProfileStore>();
    final summary = context.select<UserStore, UserSummary?>((u) => u.summary);
    final viewer = TeamViewer(
      userRole: summary?.userRole ?? '',
      email: summary?.email ?? '',
      pricingCategory: summary?.pricingCategory ?? '',
    );
    return ColoredBox(
      color: AppColors.bg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const EmployerTopBar(),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.gutter,
              AppSpacing.md,
              AppSpacing.gutter,
              AppSpacing.xs,
            ),
            child: Semantics(
              header: true,
              child: Text(
                'Organisation',
                style: AppText.titleLarge.copyWith(letterSpacing: -0.3),
              ),
            ),
          ),
          Expanded(child: _body(store, viewer)),
        ],
      ),
    );
  }
}
