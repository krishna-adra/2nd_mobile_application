import 'package:flutter/material.dart';

import '../../../models/employer/applicant_detail.dart';
import '../../../models/employer/applicant_status.dart';
import '../../../models/employer/status_action.dart';
import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/cards/surface_card.dart';
import '../../professional/jobs/job_action_button.dart';
import '../../../models/employer/free_plan_mask.dart';
import '../free_plan/locked_value.dart';
import 'applicant_avatar.dart';
import 'applicant_status_chip.dart';
import 'status_action_button.dart';

const double _kAvatarSize = 64;
const double _kButtonHeight = 44;
const double _kActionsGap = 8;

/// Top card of the applicant page: name, latest role, status, contact lines
/// and the Shortlist, Reject and Notes buttons. After an interview invitation
/// only Notes remains (web).
class ApplicantProfileCard extends StatelessWidget {
  const ApplicantProfileCard({
    super.key,
    required this.detail,
    this.busyAction,
    required this.onShortlist,
    required this.onReject,
    required this.onNotes,
    this.isLocked = false,
  });

  final ApplicantDetail detail;

  /// Free plan: [detail] holds placeholders, shown as locked values.
  final bool isLocked;
  final StatusAction? busyAction;
  final VoidCallback onShortlist;
  final VoidCallback onReject;
  final VoidCallback onNotes;

  @override
  Widget build(BuildContext context) {
    final status = detail.status;
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ApplicantAvatar(
                initials: detail.initials,
                imagePath: detail.profileImage,
                size: _kAvatarSize,
              ),
              const SizedBox(width: AppSpacing.md - 2),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: isLocked
                          ? Align(
                              alignment: Alignment.centerLeft,
                              child: LockedValue(
                                masked: detail.fullName,
                                style: AppText.titleLarge,
                              ),
                            )
                          : Text(detail.fullName, style: AppText.titleLarge),
                    ),
                    if (isLocked)
                      const Padding(
                        padding: EdgeInsets.only(top: AppSpacing.xxs),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: LockedValue(masked: kMaskedJobTitle),
                        ),
                      )
                    else if (detail.headline.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.xxs),
                        child: Text(
                          detail.headline,
                          style: AppText.bodyLarge.copyWith(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.subtle,
                          ),
                        ),
                      ),
                    if (status != null)
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.xs),
                        child: ApplicantStatusChip(status: status),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: AppSpacing.md),
          if (detail.email.isNotEmpty)
            _ContactRow(
              icon: AppIcons.mailOutline,
              text: detail.email,
              isLocked: isLocked,
            ),
          if (detail.city.isNotEmpty)
            _ContactRow(
              icon: AppIcons.location,
              text: detail.city,
              isLocked: isLocked,
            ),
          if (detail.phone.isNotEmpty)
            _ContactRow(
              icon: AppIcons.phone,
              text: detail.phone,
              isLocked: isLocked,
            ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              if (!detail.isInvited) ...[
                Expanded(
                  child: StatusActionButton(
                    action: StatusAction.shortlist,
                    isActive: status == ApplicantStatus.shortlisted,
                    isBusy: busyAction == StatusAction.shortlist,
                    isDisabled: busyAction == StatusAction.reject,
                    semanticName: detail.fullName,
                    onPressed: onShortlist,
                  ),
                ),
                const SizedBox(width: _kActionsGap),
                Expanded(
                  child: StatusActionButton(
                    action: StatusAction.reject,
                    isActive: status == ApplicantStatus.rejected,
                    isBusy: busyAction == StatusAction.reject,
                    isDisabled: busyAction == StatusAction.shortlist,
                    semanticName: detail.fullName,
                    onPressed: onReject,
                  ),
                ),
                const SizedBox(width: _kActionsGap),
              ],
              Expanded(
                child: JobActionButton(
                  label: detail.hasNotes ? 'Noted' : 'Notes',
                  icon: AppIcons.notes,
                  style: JobActionStyle.outline,
                  height: _kButtonHeight,
                  horizontalPadding: AppSpacing.xs,
                  onPressed: onNotes,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ContactRow extends StatelessWidget {
  const _ContactRow({
    required this.icon,
    required this.text,
    this.isLocked = false,
  });

  final bool isLocked;

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          ExcludeSemantics(child: Icon(icon, size: 20, color: AppColors.muted)),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: isLocked
                ? Align(
                    alignment: Alignment.centerLeft,
                    child: LockedValue(masked: text),
                  )
                : Text(
                    text,
                    style: AppText.bodyLarge.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
