import 'package:flutter/material.dart';

import '../../../models/professional/notification_item.dart';
import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';

const double _kIconBox = 44;
const double _kUnreadDot = 8;
const double _kRowPadding = 14;
const double _kGap = 14;
const double _kDotTop = 8;
const double _kDismissWidth = 88;

typedef _Tone = ({IconData icon, Color color, Color background});

const _Tone _jobTone = (
  icon: AppIcons.jobs,
  color: AppColors.success,
  background: AppColors.successTint,
);
const _Tone _learnTone = (
  icon: AppIcons.learn,
  color: AppColors.error,
  background: AppColors.errorTint,
);
const _Tone _eventTone = (
  icon: AppIcons.event,
  color: AppColors.navy,
  background: AppColors.surface,
);
const _Tone _newsTone = (
  icon: AppIcons.campaign,
  color: AppColors.primary,
  background: AppColors.primaryTint,
);

/// One notification row. Swiping it away asks the store to delete it.
class NotificationTile extends StatelessWidget {
  const NotificationTile({
    super.key,
    required this.item,
    required this.onDelete,
  });

  final NotificationItem item;
  final VoidCallback onDelete;

  /// The backend sends no type, so the icon follows keywords in the text.
  _Tone get _tone {
    final text = item.message.toLowerCase();
    if (text.contains('application') || text.contains('job')) return _jobTone;
    if (text.contains('learn') ||
        text.contains('register') ||
        text.contains('program')) {
      return _learnTone;
    }
    if (text.contains('starts') ||
        text.contains('event') ||
        text.contains('session')) {
      return _eventTone;
    }
    return _newsTone;
  }

  @override
  Widget build(BuildContext context) {
    final tone = _tone;
    return Dismissible(
      key: ValueKey(item.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: const _DismissBackground(),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: _kRowPadding,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: _kIconBox,
              height: _kIconBox,
              decoration: BoxDecoration(
                color: tone.background,
                borderRadius: BorderRadius.circular(14),
              ),
              child: ExcludeSemantics(
                child: Icon(tone.icon, size: 22, color: tone.color),
              ),
            ),
            const SizedBox(width: _kGap),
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
                          : FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(item.relativeTime, style: AppText.bodySmall),
                ],
              ),
            ),
            const SizedBox(width: _kGap),
            if (item.isUnread)
              Semantics(
                label: 'Unread',
                child: Container(
                  width: _kUnreadDot,
                  height: _kUnreadDot,
                  margin: const EdgeInsets.only(top: _kDotTop),
                  decoration: const BoxDecoration(
                    color: AppColors.action,
                    shape: BoxShape.circle,
                  ),
                ),
              )
            else
              const SizedBox(width: _kUnreadDot),
          ],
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
