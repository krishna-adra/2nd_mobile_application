import 'package:flutter/material.dart';

import '../../../models/employer/employer_org_profile.dart';
import '../../../public/app_icons.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/cards/surface_card.dart';
import 'profile_card_header.dart';

const String _kEmptyAbout =
    'Provide a brief description about your organisation';

/// "About the organisation": the description text, with an Edit button for
/// owners and admins.
class OrgAboutCard extends StatelessWidget {
  const OrgAboutCard({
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ProfileCardHeader(
            icon: AppIcons.person,
            title: 'About the organisation',
            trailing: canEdit
                ? ProfileEditButton(
                    semanticLabel: 'Edit about the organisation',
                    onPressed: onEdit,
                  )
                : null,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            profile.description.isEmpty ? _kEmptyAbout : profile.description,
            style: AppText.bodyMedium.copyWith(height: 1.6),
          ),
        ],
      ),
    );
  }
}
