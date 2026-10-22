import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';

/// One experience or education entry of the full profile: a bold title, the
/// organisation, a period and place line, and an optional description.
/// Entries after the first get a hairline above them.
class PoolEntryTile extends StatelessWidget {
  const PoolEntryTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.period,
    this.place = '',
    this.description = '',
    this.isFirst = false,
  });

  final String title;
  final String subtitle;
  final String period;
  final String place;
  final String description;
  final bool isFirst;

  @override
  Widget build(BuildContext context) {
    final metaStyle = AppText.bodySmall.copyWith(height: 1.3);
    return Container(
      padding: EdgeInsets.only(
        top: isFirst ? 0 : AppSpacing.sm,
        bottom: AppSpacing.sm,
      ),
      decoration: isFirst
          ? null
          : const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppText.bodyLarge.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
          if (subtitle.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 1),
              child: Text(
                subtitle,
                style: AppText.labelLarge.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.subtle,
                ),
              ),
            ),
          if (period.isNotEmpty || place.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xxs),
              child: Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xxs,
                children: [
                  if (period.isNotEmpty)
                    _Meta(
                      icon: AppIcons.calendarMonth,
                      text: period,
                      style: metaStyle,
                    ),
                  if (place.isNotEmpty)
                    _Meta(
                      icon: AppIcons.location,
                      text: place,
                      style: metaStyle,
                    ),
                ],
              ),
            ),
          if (description.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: Text(
                description,
                style: AppText.bodyMedium.copyWith(height: 1.55),
              ),
            ),
        ],
      ),
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta({required this.icon, required this.text, required this.style});

  final IconData icon;
  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: AppColors.muted),
        const SizedBox(width: 4),
        Flexible(child: Text(text, style: style)),
      ],
    );
  }
}
