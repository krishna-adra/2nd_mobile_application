import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/cards/surface_card.dart';

const double _kIconTile = 44;

/// A document the applicant uploaded (resume, cover letter): a red PDF tile,
/// the file name and a View button. The whole card opens the viewer through
/// [onView]; null makes it plain.
class ApplicantFileCard extends StatelessWidget {
  const ApplicantFileCard({
    super.key,
    required this.label,
    required this.fileName,
    this.onView,
  });

  final String label;
  final String fileName;
  final VoidCallback? onView;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      onTap: onView,
      child: Row(
        children: [
          ExcludeSemantics(
            child: Container(
              width: _kIconTile,
              height: _kIconTile,
              decoration: BoxDecoration(
                color: AppColors.errorTint,
                borderRadius: BorderRadius.circular(AppRadius.control - 2),
              ),
              child: const Icon(AppIcons.pdf, color: AppColors.error),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppText.bodySmall),
                Text(
                  fileName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.bodyLarge.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          if (onView != null)
            IconButton(
              tooltip: 'View $label',
              onPressed: onView,
              constraints: const BoxConstraints.tightFor(width: 44, height: 44),
              icon: const Icon(AppIcons.visibility, color: AppColors.primary),
            ),
        ],
      ),
    );
  }
}
