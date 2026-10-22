import 'package:flutter/material.dart';

import '../../../models/professional/notification_item.dart';
import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import 'employer_notification_tone.dart';

const double _kIconBox = 44;
const double _kDismissWidth = 88;
const double _kCloseSize = 44;

/// One notification: a tinted icon tile, the message, when it arrived and a
/// dismiss button. Swiping left dismisses it too.
class EmployerNotificationTile extends StatelessWidget {
  const EmployerNotificationTile({
    super.key,
    required this.item,
    required this.onDismiss,
  });

  final NotificationItem item;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final tone = employerNotificationTone(item.message);
    return Dismissible(
      key: ValueKey(item.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDismiss(),
      background: const _DismissBackground(),
      child: ColoredBox(
        color: AppColors.white,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            14,
            AppSpacing.xs,
            14,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: _kIconBox,
                height: _kIconBox,
                decoration: BoxDecoration(
                  color: tone.background,
                  borderRadius: AppRadius.controlRadius,
                ),
                child: ExcludeSemantics(
                  child: Icon(tone.icon, size: 22, color: tone.color),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.message,
                      style: AppText.bodyMedium.copyWith(
                        height: 1.45,
                        color: AppColors.ink,
                        fontWeight: item.isUnread
                            ? FontWeight.w700
                            : FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      item.relativeTime,
                      style: AppText.bodySmall.copyWith(height: 1.4),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Dismiss notification',
                onPressed: onDismiss,
                constraints: const BoxConstraints.tightFor(
                  width: _kCloseSize,
                  height: _kCloseSize,
                ),
                icon: const Icon(
                  AppIcons.close,
                  size: 20,
                  color: AppColors.muted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DismissBackground extends StatelessWidget {
  const _DismissBackground();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.error,
      alignment: Alignment.centerRight,
      child: SizedBox(
        width: _kDismissWidth,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(AppIcons.delete, size: 22, color: AppColors.white),
            Text(
              'Dismiss',
              style: AppText.bodySmall.copyWith(
                fontWeight: FontWeight.w800,
                color: AppColors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
