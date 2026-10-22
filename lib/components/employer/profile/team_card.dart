import 'package:flutter/material.dart';

import '../../../models/employer/employer_org_profile.dart';
import '../../../models/employer/team_access.dart';
import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/cards/surface_card.dart';
import 'profile_card_header.dart';
import 'team_member_tile.dart';

const double _kAddHeight = 52;

/// "Employer details": the hiring team, the plan's user limit note and the
/// Add users button (disabled for recruiters and when the plan is full).
class TeamCard extends StatelessWidget {
  const TeamCard({
    super.key,
    required this.profile,
    required this.viewer,
    required this.onAdd,
    required this.onEdit,
    required this.onDelete,
    required this.onUpgrade,
  });

  final EmployerOrgProfile profile;
  final TeamViewer viewer;
  final VoidCallback onAdd;
  final ValueChanged<HiringMember> onEdit;
  final ValueChanged<HiringMember> onDelete;
  final VoidCallback onUpgrade;

  @override
  Widget build(BuildContext context) {
    final team = profile.team;
    final canAdd = viewer.canAddUsers(team.length);
    return SurfaceCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ProfileCardHeader(
            icon: AppIcons.groups,
            title: 'Employer details',
          ),
          const SizedBox(height: AppSpacing.xs),
          for (final (i, member) in team.indexed)
            TeamMemberTile(
              member: member,
              isFirst: i == 0,
              onEdit: viewer.canEdit(member) ? () => onEdit(member) : null,
              onDelete: viewer.canDelete(member)
                  ? () => onDelete(member)
                  : null,
            ),
          if (viewer.isPlanFull(team.length)) ...[
            const SizedBox(height: AppSpacing.xs),
            _PlanNote(
              plan: profile.planLabel,
              users: viewer.userLimit ?? team.length,
              onUpgrade: onUpgrade,
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          _AddUsersButton(onPressed: canAdd ? onAdd : null),
        ],
      ),
    );
  }
}

class _PlanNote extends StatelessWidget {
  const _PlanNote({
    required this.plan,
    required this.users,
    required this.onUpgrade,
  });

  final String plan;
  final int users;
  final VoidCallback onUpgrade;

  @override
  Widget build(BuildContext context) {
    final style = AppText.labelLarge.copyWith(
      fontWeight: FontWeight.w500,
      height: 1.45,
      color: AppColors.subtle,
    );
    return Semantics(
      button: true,
      hint: 'Opens the plans',
      child: Material(
        color: AppColors.surface,
        borderRadius: AppRadius.buttonRadius,
        child: InkWell(
          borderRadius: AppRadius.buttonRadius,
          onTap: onUpgrade,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  AppIcons.infoFilled,
                  size: 18,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      style: style,
                      children: [
                        TextSpan(
                          text:
                              'Your $plan plan includes $users ${users == 1 ? 'user' : 'users'}. ',
                        ),
                        TextSpan(
                          text: 'Upgrade plan',
                          style: style.copyWith(
                            fontWeight: FontWeight.w800,
                            color: AppColors.primaryDark,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                        const TextSpan(text: ' to add more.'),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AddUsersButton extends StatelessWidget {
  const _AddUsersButton({required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: _kAddHeight,
      child: OutlinedButton.icon(
        onPressed: onPressed,
        icon: const Icon(AppIcons.personAdd, size: 20),
        label: Text(
          'Add users',
          style: AppText.bodyLarge.copyWith(
            fontWeight: FontWeight.w700,
            color: onPressed == null ? AppColors.muted : AppColors.ink,
          ),
        ),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.ink,
          disabledForegroundColor: AppColors.muted,
          disabledBackgroundColor: AppColors.surface,
          backgroundColor: AppColors.white,
          side: BorderSide(
            color: onPressed == null
                ? AppColors.border
                : AppColors.borderStrong,
          ),
          shape: RoundedRectangleBorder(borderRadius: AppRadius.buttonRadius),
        ),
      ),
    );
  }
}
