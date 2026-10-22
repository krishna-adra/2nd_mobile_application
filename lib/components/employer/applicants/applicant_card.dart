import 'package:flutter/material.dart';

import '../../../models/employer/applicant.dart';
import '../../../models/employer/applicant_status.dart';
import '../../../models/employer/status_action.dart';
import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/cards/surface_card.dart';
import 'applicant_avatar.dart';
import 'applicant_status_chip.dart';
import 'status_action_button.dart';

const double _kAvatarGap = 14;
const double _kActionsGap = 10;

/// One applicant in the list: initials, name, latest role, city, status, and
/// the Shortlist and Reject buttons. Tapping the card opens the profile.
class ApplicantCard extends StatelessWidget {
  const ApplicantCard({
    super.key,
    required this.applicant,
    this.busyAction,
    required this.onOpen,
    required this.onShortlist,
    required this.onReject,
  });

  final Applicant applicant;

  /// The decision running for this applicant: its button spins, the other waits.
  final StatusAction? busyAction;
  final VoidCallback onOpen;
  final VoidCallback onShortlist;
  final VoidCallback onReject;

  @override
  Widget build(BuildContext context) {
    final status = applicant.status;
    return SurfaceCard(
      onTap: onOpen,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ApplicantAvatar(
                initials: applicant.initials,
                imagePath: applicant.profileImage,
              ),
              const SizedBox(width: _kAvatarGap),
              Expanded(child: _Summary(applicant: applicant)),
              if (status != null) ...[
                const SizedBox(width: AppSpacing.xs),
                ApplicantStatusChip(status: status),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: StatusActionButton(
                  action: StatusAction.shortlist,
                  isActive: status == ApplicantStatus.shortlisted,
                  isBusy: busyAction == StatusAction.shortlist,
                  isDisabled: busyAction == StatusAction.reject,
                  semanticName: applicant.fullName,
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
                  semanticName: applicant.fullName,
                  onPressed: onReject,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.applicant});

  final Applicant applicant;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Flexible(
              child: Text(
                applicant.fullName,
                style: AppText.titleSmall.copyWith(height: 1.35),
              ),
            ),
            if (applicant.hasNotes) ...[
              const SizedBox(width: 6),
              Semantics(
                label: 'Has notes',
                child: const Icon(
                  AppIcons.notes,
                  size: 18,
                  color: AppColors.primary,
                ),
              ),
            ],
          ],
        ),
        if (applicant.jobTitle.isNotEmpty)
          _Line(
            icon: AppIcons.jobsOutline,
            text: applicant.jobTitle,
            topGap: AppSpacing.xxs,
          ),
        if (applicant.city.isNotEmpty)
          _Line(
            icon: AppIcons.location,
            text: applicant.city,
            topGap: AppSpacing.xxs,
          ),
      ],
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.icon, required this.text, required this.topGap});

  final IconData icon;
  final String text;
  final double topGap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: topGap),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(child: Icon(icon, size: 16, color: AppColors.muted)),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              style: AppText.labelLarge.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.subtle,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
