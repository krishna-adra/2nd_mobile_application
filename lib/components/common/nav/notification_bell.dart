import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_text.dart';

const int _kMaxBadge = 9;
const double _kCircle = 44;

/// Tap target of the bell (48dp), larger than the 44dp circle it draws.
const double kBellHitSize = 48;

/// Bell button with an unread count badge ("9+" above nine).
class NotificationBell extends StatelessWidget {
  const NotificationBell({
    super.key,
    required this.count,
    required this.onTap,
    this.onDark = false,
  });

  final int count;
  final VoidCallback onTap;

  /// True on the blue home header (translucent white), false on plain screens.
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final fg = onDark ? AppColors.white : AppColors.ink;
    return Semantics(
      button: true,
      label: count > 0 ? 'Notifications, $count unread' : 'Notifications',
      child: SizedBox(
        width: kBellHitSize,
        height: kBellHitSize,
        child: Stack(
          alignment: Alignment.center,
          children: [
            ExcludeSemantics(
              child: Container(
                width: _kCircle,
                height: _kCircle,
                decoration: BoxDecoration(
                  color: onDark ? const Color(0x29FFFFFF) : AppColors.white,
                  shape: BoxShape.circle,
                  border: onDark ? null : Border.all(color: AppColors.border),
                ),
                child: Icon(AppIcons.notifications, size: 22, color: fg),
              ),
            ),
            if (count > 0)
              Positioned(
                top: 8,
                right: 8,
                child: IgnorePointer(child: _Badge(count: count)),
              ),
            Positioned.fill(
              child: Material(
                type: MaterialType.transparency,
                child: InkResponse(
                  onTap: onTap,
                  containedInkWell: true,
                  highlightShape: BoxShape.circle,
                  radius: kBellHitSize / 2,
                  child: const SizedBox.expand(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 16),
      height: 16,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.error,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.white, width: 2),
      ),
      child: Text(
        count > _kMaxBadge ? '$_kMaxBadge+' : '$count',
        style: AppText.eyebrow.copyWith(
          fontSize: 10,
          letterSpacing: 0,
          color: AppColors.white,
        ),
      ),
    );
  }
}
