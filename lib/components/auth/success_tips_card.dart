import 'package:flutter/material.dart';

import '../../public/app_icons.dart';
import '../../stylesheet/app_colors.dart';
import '../../stylesheet/app_radius.dart';
import '../../stylesheet/app_shadows.dart';
import '../../stylesheet/app_spacing.dart';
import '../../stylesheet/app_text.dart';

const List<IconData> _tipIcons = [
  AppIcons.person,
  AppIcons.video,
  AppIcons.workspace,
];
const double _kTileSize = 44;
const double _kTileRadius = 14;
const double _kTileIcon = 24;
const double _kRowPadding = 14;

/// "Get the most out of it" list from the signup success board: a section
/// title with progress, then one row per tip inside a single white card.
class SuccessTipsCard extends StatelessWidget {
  const SuccessTipsCard({super.key, required this.tips});

  final List<({String title, String content})> tips;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Get the most out of it',
                style: AppText.titleMedium.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppColors.heading,
                ),
              ),
            ),
            Text(
              '0 of ${tips.length} done',
              style: AppText.bodySmall.copyWith(fontWeight: FontWeight.w800),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: AppRadius.cardRadius,
            boxShadow: AppShadows.card,
          ),
          child: Column(
            children: [
              for (final (i, tip) in tips.indexed)
                _TipRow(
                  icon: _tipIcons[i % _tipIcons.length],
                  title: tip.title,
                  content: tip.content,
                  hasDivider: i > 0,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TipRow extends StatelessWidget {
  const _TipRow({
    required this.icon,
    required this.title,
    required this.content,
    required this.hasDivider,
  });

  final IconData icon;
  final String title;
  final String content;
  final bool hasDivider;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: _kRowPadding,
      ),
      decoration: BoxDecoration(
        border: hasDivider
            ? const Border(top: BorderSide(color: AppColors.border))
            : null,
      ),
      child: Row(
        children: [
          Container(
            width: _kTileSize,
            height: _kTileSize,
            decoration: BoxDecoration(
              color: AppColors.primaryTint,
              borderRadius: BorderRadius.circular(_kTileRadius),
            ),
            child: Icon(icon, size: _kTileIcon, color: AppColors.primary),
          ),
          const SizedBox(width: _kRowPadding),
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
                  content,
                  style: AppText.bodyMedium.copyWith(
                    fontSize: 12,
                    color: AppColors.muted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
