import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/cards/surface_card.dart';

const double _kDotSize = 14;
const double _kDotBorder = 3;
const double _kRailGap = 28;
const double _kEditSize = 36;

/// One card on a profile timeline (experience, education): a dot on the rail,
/// title, subtitle, [pills] and optional [body], with an edit button.
class TimelineEntry extends StatelessWidget {
  const TimelineEntry({
    super.key,
    required this.title,
    required this.subtitle,
    required this.pills,
    required this.onEdit,
    this.body = '',
    this.isHighlighted = false,
  });

  final String title;
  final String subtitle;
  final List<Widget> pills;
  final String body;
  final VoidCallback onEdit;

  /// Blue dot for the current entry, grey for past ones.
  final bool isHighlighted;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: _kRailGap),
          child: SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: AppText.titleSmall.copyWith(height: 1.35),
                          ),
                          if (subtitle.isNotEmpty)
                            Text(
                              subtitle,
                              style: AppText.bodyMedium.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Edit $title',
                      onPressed: onEdit,
                      style: IconButton.styleFrom(
                        backgroundColor: AppColors.bg,
                        fixedSize: const Size(_kEditSize, _kEditSize),
                      ),
                      icon: const Icon(
                        AppIcons.edit,
                        size: 22,
                        color: AppColors.ink,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Wrap(spacing: 6, runSpacing: 6, children: pills),
                if (body.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    body,
                    style: AppText.bodyMedium.copyWith(
                      fontSize: 12,
                      height: 1.55,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        Positioned(
          left: 0,
          top: AppSpacing.lg - 2,
          child: Container(
            width: _kDotSize + _kDotBorder * 2,
            height: _kDotSize + _kDotBorder * 2,
            decoration: BoxDecoration(
              color: isHighlighted ? AppColors.primary : AppColors.borderStrong,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.bg, width: _kDotBorder),
            ),
          ),
        ),
      ],
    );
  }
}
