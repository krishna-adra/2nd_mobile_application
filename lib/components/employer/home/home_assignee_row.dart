import 'package:flutter/material.dart';

import '../../../models/employer/home_job_assignee.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/chips/meta_pill.dart';
import '../../professional/jobs/job_choice_mark.dart';

const double _kRowMinHeight = 64;
const double _kAvatarSize = 40;

/// One person a job can be assigned to: radio, initials, name and role. The
/// current manager carries a "Current manager" tag and cannot be picked again.
class HomeAssigneeRow extends StatelessWidget {
  const HomeAssigneeRow({
    super.key,
    required this.assignee,
    required this.isSelected,
    required this.isCurrent,
    required this.onTap,
  });

  final HomeJobAssignee assignee;
  final bool isSelected;
  final bool isCurrent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final border = BorderSide(
      color: isSelected ? AppColors.primary : AppColors.border,
      width: isSelected ? 1.5 : 1,
    );
    return Semantics(
      button: true,
      checked: isSelected,
      enabled: !isCurrent,
      inMutuallyExclusiveGroup: true,
      label: [
        assignee.name,
        assignee.roleLabel,
        if (isCurrent) 'Current manager',
      ].where((s) => s.isNotEmpty).join(', '),
      excludeSemantics: true,
      child: Material(
        color: isSelected ? AppColors.primaryTint : AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.controlRadius,
          side: border,
        ),
        child: InkWell(
          customBorder: RoundedRectangleBorder(
            borderRadius: AppRadius.controlRadius,
          ),
          onTap: isCurrent ? null : onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: _kRowMinHeight),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                JobChoiceMark(isRadio: true, isSelected: isSelected),
                const SizedBox(width: 12),
                Container(
                  width: _kAvatarSize,
                  height: _kAvatarSize,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.primaryTint,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    assignee.initials,
                    style: AppText.labelLarge.copyWith(
                      fontWeight: FontWeight.w800,
                      color: isSelected ? AppColors.white : AppColors.primary,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        assignee.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.bodyLarge.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (assignee.roleLabel.isNotEmpty)
                        Text(
                          assignee.roleLabel,
                          style: AppText.labelLarge.copyWith(
                            fontWeight: FontWeight.w500,
                            color: AppColors.subtle,
                            height: 1.4,
                          ),
                        ),
                    ],
                  ),
                ),
                if (isCurrent) ...[
                  const SizedBox(width: 8),
                  const MetaPill(
                    label: 'Current manager',
                    background: AppColors.successTint,
                    foreground: AppColors.success,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
