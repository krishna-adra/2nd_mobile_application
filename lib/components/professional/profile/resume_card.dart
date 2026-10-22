import 'package:flutter/material.dart';

import '../../../models/professional/profile_data.dart';
import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/buttons/busy_icon_button.dart';
import '../../common/cards/surface_card.dart';

const double _kIconBox = 44;
const double _kActionSize = 40;

/// Resume row on the Me tab with upload and delete buttons. While [isBusy] the
/// buttons are replaced by a spinner.
class ResumeCard extends StatelessWidget {
  const ResumeCard({
    super.key,
    required this.profile,
    required this.onUpload,
    required this.onDelete,
    this.onView,
    this.isBusy = false,
    this.isDeleting = false,
  });

  final ProfileData profile;
  final VoidCallback onUpload;
  final VoidCallback onDelete;

  /// Opens the resume in the in-app viewer; the button shows only when given.
  final VoidCallback? onView;
  final bool isBusy;

  /// The resume delete is running: its icon shows a spinner, upload stays usable.
  final bool isDeleting;

  @override
  Widget build(BuildContext context) {
    final hasResume = profile.resumeName.isNotEmpty;
    final uploaded = profile.resumeUploadDate.isEmpty
        ? 'Resume'
        : 'Resume · uploaded ${profile.resumeUploadDate}';
    return SurfaceCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm + 2,
      ),
      child: Row(
        children: [
          Container(
            width: _kIconBox,
            height: _kIconBox,
            decoration: BoxDecoration(
              color: AppColors.primaryTint,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const ExcludeSemantics(
              child: Icon(
                AppIcons.description,
                size: 24,
                color: AppColors.primary,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hasResume ? profile.resumeName : 'Add your resume',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.bodyMedium.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
                Text(
                  hasResume ? uploaded : 'Upload a PDF file',
                  style: AppText.bodySmall,
                ),
              ],
            ),
          ),
          if (isBusy)
            const SizedBox(
              width: _kActionSize,
              height: _kActionSize,
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.sm),
                child: CircularProgressIndicator(strokeWidth: 2.5),
              ),
            )
          else ...[
            if (hasResume && onView != null) ...[
              _RoundAction(
                icon: AppIcons.visibility,
                label: 'View resume',
                color: AppColors.ink,
                onPressed: onView!,
              ),
              const SizedBox(width: AppSpacing.xs),
            ],
            _RoundAction(
              icon: AppIcons.upload,
              label: hasResume ? 'Replace resume' : 'Upload resume',
              color: AppColors.ink,
              onPressed: onUpload,
            ),
          ],
          if (hasResume && !isBusy) ...[
            const SizedBox(width: AppSpacing.xs),
            BusyIconButton(
              icon: AppIcons.delete,
              label: 'Delete resume',
              onPressed: onDelete,
              isBusy: isDeleting,
              iconSize: 22,
              background: AppColors.white,
              borderColor: AppColors.border,
            ),
          ],
        ],
      ),
    );
  }
}

class _RoundAction extends StatelessWidget {
  const _RoundAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: label,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        backgroundColor: AppColors.white,
        side: const BorderSide(color: AppColors.border),
        fixedSize: const Size(_kActionSize, _kActionSize),
      ),
      icon: Icon(icon, size: 22, color: color),
    );
  }
}
