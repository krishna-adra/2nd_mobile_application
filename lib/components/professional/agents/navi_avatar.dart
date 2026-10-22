import 'package:flutter/material.dart';

import 'navi_logo.dart';

const double _kAvatarSize = 32;

/// Navi's round logo shown beside its chat bubbles.
class NaviAvatar extends StatelessWidget {
  const NaviAvatar({super.key});

  @override
  Widget build(BuildContext context) {
    return const NaviLogo(size: _kAvatarSize);
  }
}
