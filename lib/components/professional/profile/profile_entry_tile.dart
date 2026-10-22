import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/buttons/busy_icon_button.dart';
import '../../common/cards/surface_card.dart';

const double _kActionSize = 44;

/// Card row for a simple profile entry (skill, language, link, note) with
/// edit and delete buttons.
class ProfileEntryTile extends StatelessWidget {
  const ProfileEntryTile({
    super.key,
    required this.title,
    required this.onEdit,
    required this.onDelete,
    this.subtitle = '',
    this.isDeleting = false,
  });

  final String title;
  final String subtitle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  /// This row's delete request is running: its delete icon shows a spinner.
  final bool isDeleting;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.xs,
        AppSpacing.sm,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppText.titleSmall),
                if (subtitle.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    subtitle,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.bodyMedium.copyWith(fontSize: 12),
                  ),
                ],
              ],
            ),
          ),
          IconButton(
            tooltip: 'Edit $title',
            onPressed: onEdit,
            style: IconButton.styleFrom(
              backgroundColor: AppColors.bg,
              fixedSize: const Size(_kActionSize, _kActionSize),
            ),
            icon: const Icon(AppIcons.edit, size: 20, color: AppColors.ink),
          ),
          const SizedBox(width: AppSpacing.xxs),
          BusyIconButton(
            icon: AppIcons.delete,
            label: 'Delete $title',
            onPressed: onDelete,
            isBusy: isDeleting,
          ),
        ],
      ),
    );
  }
}
