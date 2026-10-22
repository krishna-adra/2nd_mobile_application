import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';

/// One experience or education entry of an applicant: title, organisation,
/// period and place, and an optional description.
class DetailTimelineEntry extends StatelessWidget {
  const DetailTimelineEntry({
    super.key,
    required this.title,
    required this.organisation,
    this.period = '',
    this.place = '',
    this.description = '',
  });

  final String title;
  final String organisation;
  final String period;
  final String place;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppText.bodyLarge.copyWith(fontWeight: FontWeight.w800),
        ),
        if (organisation.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              organisation,
              style: AppText.bodyLarge.copyWith(
                fontSize: 13,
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
              runSpacing: 2,
              children: [
                if (period.isNotEmpty)
                  _Meta(icon: AppIcons.calendarMonth, text: period),
                if (place.isNotEmpty)
                  _Meta(icon: AppIcons.location, text: place),
              ],
            ),
          ),
        if (description.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xs),
            child: Text(
              description,
              style: AppText.bodyMedium.copyWith(color: AppColors.ink),
            ),
          ),
      ],
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(child: Icon(icon, size: 14, color: AppColors.muted)),
        const SizedBox(width: 4),
        Flexible(child: Text(text, style: AppText.bodySmall)),
      ],
    );
  }
}
