import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/employer/employer_routes.dart';
import '../../../models/employer/employer_avatar.dart';
import '../../../store/common/user_store.dart';
import '../../../store/employer/employer_profile_store.dart';
import '../../common/nav/app_top_bar.dart';

/// Top row of every employer tab: wordmark, notification bell with its unread
/// badge and the account avatar that opens the shell's drawer. Place it at the
/// top of a tab body (the shell owns the Scaffold and drawer).
class EmployerTopBar extends StatelessWidget {
  const EmployerTopBar({super.key, this.avatarKey});

  /// Key for the avatar, used by the guided tour.
  final Key? avatarKey;

  void _openDrawer(BuildContext context) {
    unawaited(context.read<UserStore>().load());
    Scaffold.of(context).openDrawer();
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<UserStore>();
    final summary = store.summary;
    final org = context.watch<EmployerProfileStore?>()?.profile;
    return AppTopBar(
      initials: summary?.initials ?? '2C',
      avatarKey: avatarKey,
      imagePath: employerAvatarPath(store, org),
      notificationCount: summary?.notificationCount ?? 0,
      onAvatarTap: () => _openDrawer(context),
      onBellTap: () =>
          Navigator.pushNamed(context, EmployerRoutes.notifications),
    );
  }
}
