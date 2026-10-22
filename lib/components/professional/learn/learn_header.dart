import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/common/app_routes.dart';
import '../../../store/common/user_store.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/nav/top_bar_row.dart';

/// Tab top bar: logo, notification bell and account avatar, then an optional
/// eyebrow line and large title (Agents uses them; Learn shows the bar only).
class LearnHeader extends StatelessWidget {
  const LearnHeader({
    super.key,
    this.eyebrow,
    this.title,
  });

  final String? eyebrow;
  final String? title;

  void _openNotifications(BuildContext context) =>
      Navigator.pushNamed(context, AppRoutes.notifications);

  void _openDrawer(BuildContext context) => Scaffold.of(context).openDrawer();

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserStore>();
    final summary = user.summary;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.gutter,
        AppSpacing.md,
        AppSpacing.gutter,
        AppSpacing.xs,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TopBarRow(
            initials: summary?.initials ?? '2C',
            imagePath: user.photoPath,
            notificationCount: summary?.notificationCount ?? 0,
            onAvatarTap: () => _openDrawer(context),
            onBellTap: () => _openNotifications(context),
          ),
          if (eyebrow != null || title != null) ...[
            const SizedBox(height: AppSpacing.md),
            if (eyebrow != null) Text(eyebrow!, style: AppText.bodySmall),
            if (eyebrow != null && title != null)
              const SizedBox(height: AppSpacing.xxs / 2),
            if (title != null)
              Semantics(
                header: true,
                child: Text(
                  title!,
                  style: AppText.titleLarge.copyWith(
                    color: AppColors.ink,
                    letterSpacing: -0.3,
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
