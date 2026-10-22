import 'package:flutter/material.dart';

import '../../../stylesheet/app_spacing.dart';
import 'top_bar_row.dart';

const double _kTopInset = 48;

/// Top of the signed-in tabs: safe-area padding around the shared
/// [TopBarRow] (wordmark, bell, avatar). Used by Home and, through
/// `EmployerTopBar`, by every employer tab.
class AppTopBar extends StatelessWidget {
  const AppTopBar({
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

  /// CDN path of the user's photo; initials show when empty.
  final String imagePath;

  /// Key for the avatar, used by the guided tour.
  final Key? avatarKey;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.gutter,
        top > 0 ? top + AppSpacing.xs : _kTopInset,
        AppSpacing.gutter,
        0,
      ),
      child: TopBarRow(
        initials: initials,
        notificationCount: notificationCount,
        onAvatarTap: onAvatarTap,
        onBellTap: onBellTap,
        avatarKey: avatarKey,
        imagePath: imagePath,
      ),
    );
  }
}
