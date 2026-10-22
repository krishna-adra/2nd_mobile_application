import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/cards/surface_card.dart';

const double _kIconBox = 48;
const double _kIconSize = 24;
const double _kIconRadius = 14;
const double _kCountHeight = 28;

/// "Browse by format" row: tinted icon, name with item caption, count pill
/// and a chevron.
class FormatCard extends StatelessWidget {
  const FormatCard({
    super.key,
    required this.icon,
    required this.label,
    required this.caption,
    required this.count,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String caption;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '$label, $count $caption',
      excludeSemantics: true,
      child: SurfaceCard(
        onTap: onTap,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: _kIconBox,
              height: _kIconBox,
              decoration: BoxDecoration(
                color: AppColors.primaryTint,
                borderRadius: BorderRadius.circular(_kIconRadius),
              ),
              child: Icon(icon, size: _kIconSize, color: AppColors.primary),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.titleSmall.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$count $caption',
                    style: AppText.labelLarge.copyWith(
                      color: AppColors.muted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              height: _kCountHeight,
              constraints: const BoxConstraints(minWidth: _kCountHeight),
              padding: const EdgeInsets.symmetric(horizontal: 10),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(_kCountHeight / 2),
              ),
              child: Text(
                '$count',
                style: AppText.labelLarge.copyWith(fontWeight: FontWeight.w800),
              ),
            ),
            const SizedBox(width: 14),
            const Icon(AppIcons.chevronRight, size: 24, color: AppColors.muted),
          ],
        ),
      ),
    );
  }
}
