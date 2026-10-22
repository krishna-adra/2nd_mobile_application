import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../common/buttons/accent_button.dart';

/// Bar pinned to the bottom of the applicant page with the interview action:
/// "Invite to interview", or a disabled "Invited" once the invitation is sent.
class ApplicantDetailBar extends StatelessWidget {
  const ApplicantDetailBar({
    super.key,
    required this.isInvited,
    required this.onInvite,
  });

  final bool isInvited;
  final VoidCallback onInvite;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.gutter,
            AppSpacing.sm,
            AppSpacing.gutter,
            AppSpacing.sm,
          ),
          child: AccentButton(
            label: isInvited ? 'Invited' : 'Invite to interview',
            icon: isInvited ? AppIcons.check : AppIcons.eventAvailable,
            onPressed: isInvited ? null : onInvite,
          ),
        ),
      ),
    );
  }
}
