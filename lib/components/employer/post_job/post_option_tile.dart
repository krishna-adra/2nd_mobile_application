import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_shadows.dart';
import '../../../stylesheet/app_text.dart';

const double _kIconBox = 48;
const double _kRadioSize = 24;

/// Icon for a start option key from `post_job.json`.
IconData postOptionIcon(String key) => switch (key) {
  'new' => AppIcons.postNewJob,
  'template' => AppIcons.copy,
  _ => AppIcons.postDraft,
};

/// One radio card of the start page and the draft sheet: icon, title,
/// subtitle and a radio mark. Selected cards get a blue border.
class PostOptionTile extends StatelessWidget {
  const PostOptionTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: isSelected,
      label: '$title. $subtitle',
      excludeSemantics: true,
      onTap: onTap,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: AppRadius.cardRadius,
          boxShadow: AppShadows.card,
        ),
        child: Material(
          color: AppColors.white,
          shape: RoundedRectangleBorder(
            borderRadius: AppRadius.cardRadius,
            side: BorderSide(
              color: isSelected ? AppColors.primary : AppColors.white,
              width: 1.5,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: _kIconBox,
                    height: _kIconBox,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primaryTint
                          : AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      icon,
                      size: 24,
                      color: isSelected
                          ? AppColors.primaryDark
                          : AppColors.heading,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: AppText.bodyLarge.copyWith(
                            fontWeight: FontWeight.w800,
                            color: AppColors.heading,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          style: AppText.bodySmall.copyWith(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            height: 1.4,
                            color: AppColors.subtle,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  _RadioMark(isSelected: isSelected),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RadioMark extends StatelessWidget {
  const _RadioMark({required this.isSelected});

  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: _kRadioSize,
      height: _kRadioSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.white,
        border: Border.all(
          color: isSelected ? AppColors.primary : AppColors.borderStrong,
          width: isSelected ? 7 : 1.5,
        ),
      ),
    );
  }
}
