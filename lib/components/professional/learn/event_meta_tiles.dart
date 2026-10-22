import 'package:flutter/material.dart';

import '../../../models/professional/event_detail.dart';
import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';

const double _kTileRadius = 18;

/// Three-up summary of an event: start, duration and seats (or offering type),
/// separated by hairlines.
class EventMetaTiles extends StatelessWidget {
  const EventMetaTiles({super.key, required this.detail});

  final EventDetail detail;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.bg,
        borderRadius: BorderRadius.circular(_kTileRadius),
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            Expanded(
              child: _Tile(
                icon: AppIcons.calendarMonth,
                value: detail.startLabel,
                caption: 'Starts',
              ),
            ),
            const VerticalDivider(
              width: 1,
              thickness: 1,
              color: AppColors.border,
            ),
            Expanded(
              child: _Tile(
                icon: AppIcons.schedule,
                value: detail.durationLabel,
                caption: 'Duration',
              ),
            ),
            const VerticalDivider(
              width: 1,
              thickness: 1,
              color: AppColors.border,
            ),
            Expanded(
              child: detail.showsSpots
                  ? _Tile(
                      icon: AppIcons.eventSeat,
                      value: '${detail.spotsLeft} left',
                      caption: 'Spots',
                    )
                  : _Tile(
                      icon: AppIcons.groups,
                      value: detail.isExternal
                          ? 'External'
                          : detail.offeringLabel,
                      caption: 'Type',
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.icon, required this.value, required this.caption});

  final IconData icon;
  final String value;
  final String caption;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$caption: $value',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
        child: Column(
          children: [
            Icon(icon, size: 22, color: AppColors.primary),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              value,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: AppText.labelLarge.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: AppSpacing.xxs),
            Text(caption, style: AppText.bodySmall),
          ],
        ),
      ),
    );
  }
}
