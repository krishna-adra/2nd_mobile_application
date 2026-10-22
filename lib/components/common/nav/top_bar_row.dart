import 'package:flutter/material.dart';

import '../../../models/common/avatar_source.dart';
import '../../../public/app_images.dart';
import 'initials_avatar.dart';
import 'notification_bell.dart';

/// Height of the shared header row; fits the 48dp bell hit area.
const double kTopBarRowHeight = 48;
const double kTopBarAvatarSize = 44;
const double _kWordmarkHeight = 28;
const double _kItemGap = 8;

/// The one header row of every signed-in tab (professional and employer):
/// wordmark on the left, notification bell with unread badge and the account
/// avatar on the right. The avatar shows the photo, or initials when none.
class TopBarRow extends StatelessWidget {
  const TopBarRow({
    super.key,
    required this.initials,
    required this.notificationCount,
    required this.onAvatarTap,
    required this.onBellTap,
    this.avatarKey,
    this.imagePath = '',
  });

  final String initials;
  final int notificationCount;
  final VoidCallback onAvatarTap;
  final VoidCallback onBellTap;

  /// CDN path of the photo; default picture shows when empty, initials if it fails to load.
  final String imagePath;

  /// Key for the avatar, used by the guided tour.
  final Key? avatarKey;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: kTopBarRowHeight,
      child: Row(
        children: [
          Image.asset(
            AppImages.brandWordmark,
            height: _kWordmarkHeight,
            semanticLabel: '2nd Careers',
          ),
          const Spacer(),
          NotificationBell(count: notificationCount, onTap: onBellTap),
          const SizedBox(width: _kItemGap),
          KeyedSubtree(
            key: avatarKey,
            child: InitialsAvatar(
              initials: initials,
              imagePath: AvatarSource.resolve(imagePath),
              size: kTopBarAvatarSize,
              onTap: onAvatarTap,
            ),
          ),
        ],
      ),
    );
  }
}
