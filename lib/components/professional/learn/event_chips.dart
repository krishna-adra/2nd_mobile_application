import 'package:flutter/material.dart';

import '../../../models/professional/event_detail.dart';
import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../common/chips/dot_pill.dart';
import '../../common/chips/meta_pill.dart';

const String _formatOnline = 'online';

/// Category (green, with dot) and format (blue) pills above an event title.
class EventChips extends StatelessWidget {
  const EventChips({super.key, required this.detail});

  final EventDetail detail;

  @override
  Widget build(BuildContext context) {
    final format = detail.format;
    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: [
        if (detail.category.isNotEmpty) DotPill(label: detail.category),
        if (format.isNotEmpty)
          MetaPill(
            label: '${format[0].toUpperCase()}${format.substring(1)}',
            icon: format.toLowerCase() == _formatOnline
                ? AppIcons.video
                : AppIcons.location,
            background: AppColors.primaryTint,
            foreground: AppColors.primaryDark,
          ),
      ],
    );
  }
}
