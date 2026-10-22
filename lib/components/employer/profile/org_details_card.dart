import 'package:flutter/material.dart';

import '../../../models/employer/employer_org_profile.dart';
import '../../../public/app_icons.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../common/cards/surface_card.dart';
import 'profile_card_header.dart';
import 'profile_detail_row.dart';

/// "Organisation details": website, type, location and industry sector, with
/// an Edit button for owners and admins.
class OrgDetailsCard extends StatelessWidget {
  const OrgDetailsCard({
    super.key,
    required this.profile,
    required this.canEdit,
    required this.onEdit,
  });

  final EmployerOrgProfile profile;
  final bool canEdit;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        children: [
          ProfileCardHeader(
            icon: AppIcons.businessCenter,
            title: 'Organisation details',
            trailing: canEdit
                ? ProfileEditButton(
                    semanticLabel: 'Edit organisation details',
                    onPressed: onEdit,
                  )
                : null,
          ),
          const SizedBox(height: AppSpacing.xxs + 2),
          ProfileDetailRow(
            icon: AppIcons.globe,
            label: 'Website',
            value: profile.website,
          ),
          ProfileDetailRow(
            icon: AppIcons.corporateFare,
            label: 'Organisation type',
            value: profile.orgType,
          ),
          ProfileDetailRow(
            icon: AppIcons.location,
            label: 'Location',
            value: profile.location,
          ),
          ProfileDetailRow(
            icon: AppIcons.domain,
            label: 'Industry sector',
            value: profile.sector,
            isLast: true,
          ),
        ],
      ),
    );
  }
}
