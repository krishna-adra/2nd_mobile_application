import 'package:flutter/material.dart';

import '../../public/app_icons.dart';
import '../../stylesheet/app_colors.dart';
import '../../stylesheet/app_radius.dart';
import '../../stylesheet/app_spacing.dart';
import '../../stylesheet/app_text.dart';

const double _kCardPadding = 20;
const double _kIconTile = 56;
const double _kIconTileRadius = 18;
const double _kIconSize = 28;
const double _kIndicatorSize = 24;
const double _kSelectedAlpha = 0.06;
const double _kSelectedBorder = 2;
const double _kIdleBorder = 1;

/// Selectable role card from the pathway board: icon tile, title, blurb and a
/// radio-style indicator. Selected cards get an orange outline and a check.
class RoleCard extends StatelessWidget {
  const RoleCard({
    super.key,
    required this.title,
    required this.blurb,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  final String title;
  final String blurb;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadius.card);
    return Semantics(
      button: true,
      selected: isSelected,
      label: title,
      child: Material(
        color: isSelected
            ? AppColors.action.withValues(alpha: _kSelectedAlpha)
            : AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
            color: isSelected ? AppColors.action : AppColors.borderStrong,
            width: isSelected ? _kSelectedBorder : _kIdleBorder,
          ),
        ),
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(_kCardPadding),
            child: Row(
              children: [
                Container(
                  width: _kIconTile,
                  height: _kIconTile,
                  decoration: BoxDecoration(
                    color: AppColors.primaryTint,
                    borderRadius: BorderRadius.circular(_kIconTileRadius),
                  ),
                  child: Icon(icon, size: _kIconSize, color: AppColors.primary),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppText.titleMedium.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                          color: AppColors.heading,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        blurb,
                        style: AppText.bodyMedium.copyWith(
                          fontSize: 12,
                          height: 1.45,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                if (isSelected)
                  const Icon(
                    AppIcons.checkCircle,
                    size: 26,
                    color: AppColors.action,
                  )
                else
                  Container(
                    width: _kIndicatorSize,
                    height: _kIndicatorSize,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.borderStrong,
                        width: 2,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
