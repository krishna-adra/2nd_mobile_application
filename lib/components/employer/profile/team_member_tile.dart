import 'package:flutter/material.dart';

import '../../../models/employer/employer_org_profile.dart';
import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_text.dart';

const double _kActionSize = 44;
const double _kBadgeHeight = 24;

/// One person of the hiring team: name and designation, managed posts, phone,
/// email and access level, with Edit and Delete buttons when allowed.
class TeamMemberTile extends StatelessWidget {
  const TeamMemberTile({
    super.key,
    required this.member,
    required this.isFirst,
    required this.onEdit,
    required this.onDelete,
  });

  final HiringMember member;
  final bool isFirst;

  /// Null hides the Edit button.
  final VoidCallback? onEdit;

  /// Null hides the Delete button.
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final infoStyle = AppText.labelLarge.copyWith(
      fontWeight: FontWeight.w600,
      color: AppColors.subtle,
    );
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: isFirst
          ? null
          : const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: member.fullName,
                            style: AppText.bodyLarge.copyWith(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          if (member.designation.isNotEmpty)
                            TextSpan(
                              text: ' | ${member.designation}',
                              style: AppText.bodyLarge.copyWith(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.muted,
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                    _PostsBadge(count: member.managedPosts),
                  ],
                ),
              ),
              if (onEdit != null)
                _ActionButton(
                  icon: AppIcons.edit,
                  label: 'Edit ${member.fullName}',
                  onPressed: onEdit!,
                ),
              if (onDelete != null) ...[
                const SizedBox(width: 8),
                _ActionButton(
                  icon: AppIcons.delete,
                  label: 'Delete ${member.fullName}',
                  color: AppColors.error,
                  onPressed: onDelete!,
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),
          if (member.phoneLabel.isNotEmpty)
            _InfoLine(
              icon: AppIcons.phone,
              text: member.phoneLabel,
              style: infoStyle,
            ),
          if (member.email.isNotEmpty)
            _InfoLine(
              icon: AppIcons.mail,
              text: member.email,
              style: infoStyle,
            ),
          if (member.accessLabel.isNotEmpty)
            _InfoLine(
              icon: AppIcons.verifiedUser,
              text: member.accessLabel,
              style: infoStyle,
            ),
        ],
      ),
    );
  }
}

class _PostsBadge extends StatelessWidget {
  const _PostsBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: _kBadgeHeight,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: AppColors.errorTint,
        borderRadius: BorderRadius.circular(_kBadgeHeight / 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(AppIcons.jobs, size: 14, color: AppColors.actionDark),
          const SizedBox(width: 4),
          Text(
            'Managed posts: $count',
            style: AppText.bodySmall.copyWith(
              fontWeight: FontWeight.w800,
              color: AppColors.actionDark,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({
    required this.icon,
    required this.text,
    required this.style,
  });

  final IconData icon;
  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.muted),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: style)),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.color = AppColors.ink,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: label,
      onPressed: onPressed,
      constraints: const BoxConstraints.tightFor(
        width: _kActionSize,
        height: _kActionSize,
      ),
      padding: EdgeInsets.zero,
      style: IconButton.styleFrom(
        backgroundColor: AppColors.white,
        side: const BorderSide(color: AppColors.borderStrong),
        shape: RoundedRectangleBorder(borderRadius: AppRadius.buttonRadius),
      ),
      icon: Icon(icon, size: 20, color: color),
    );
  }
}
