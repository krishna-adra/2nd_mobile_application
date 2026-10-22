import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/nav/app_top_bar.dart';
import '../tour/tour_keys.dart';

const int _kNoonHour = 12;
const int _kEveningHour = 17;
const double _kGreetingTop = 24;

String _greeting(DateTime now) {
  if (now.hour < _kNoonHour) return 'Good morning,';
  return now.hour < _kEveningHour ? 'Good afternoon,' : 'Good evening,';
}

/// Top of Home: wordmark, bell and avatar row, then the greeting and the
/// user's first name.
class HomeHeader extends StatelessWidget {
  const HomeHeader({
    super.key,
    required this.initials,
    required this.firstName,
    required this.notificationCount,
    required this.onAvatarTap,
    required this.onBellTap,
    this.imagePath = '',
  });

  final String initials;
  final String firstName;
  final String imagePath;
  final int notificationCount;
  final VoidCallback onAvatarTap;
  final VoidCallback onBellTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTopBar(
          initials: initials,
          imagePath: imagePath,
          notificationCount: notificationCount,
          onAvatarTap: onAvatarTap,
          onBellTap: onBellTap,
          avatarKey: TourKeys.accountMenu,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.gutter,
            _kGreetingTop,
            AppSpacing.gutter,
            0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _greeting(DateTime.now()),
                style: AppText.bodyLarge.copyWith(
                  fontWeight: FontWeight.w400,
                  height: 1.55,
                  color: AppColors.muted,
                ),
              ),
              Text(
                firstName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.displaySmall.copyWith(
                  height: 1.15,
                  letterSpacing: -0.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
