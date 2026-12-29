import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../models/common/avatar_source.dart';
import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import 'app_version_label.dart';
import 'initials_avatar.dart';

const double _kDrawerWidth = 312;
const double _kDrawerWidthFraction = 0.85;
const double _kTopPadding = 24;
const double _kBottomPadding = 16;
const double _kAvatarSize = 56;
const double _kCloseSize = 40;
const double _kItemGap = 6;

/// The account sheet shared by both roles (312px, at most 85% of the screen):
/// avatar, name and subtitle on top, the [items] below (scrolling when the
/// screen is short), and the [footer] pinned to the bottom under a divider.
/// Content respects the status bar and gesture-bar safe areas.
class AccountDrawerFrame extends StatelessWidget {
  const AccountDrawerFrame({
    super.key,
    required this.initials,
    required this.name,
    required this.subtitle,
    required this.items,
    required this.footer,
    this.avatar,
    this.badge,
    this.imagePath = '',
  });

  final String initials;
  final String name;
  final String subtitle;
  final List<Widget> items;
  final Widget footer;

  /// Replaces the round initials avatar (the employer drawer uses a square one).
  final Widget? avatar;

  /// Shown under the subtitle, e.g. the plan chip.
  final Widget? badge;

  /// CDN path of the user's photo for the default round avatar.
  final String imagePath;

  @override
  Widget build(BuildContext context) {
    final width = math.min(
      _kDrawerWidth,
      MediaQuery.sizeOf(context).width * _kDrawerWidthFraction,
    );
    return Drawer(
      width: width,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(
          right: Radius.circular(AppRadius.sheet),
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            _kTopPadding,
            AppSpacing.md,
            _kBottomPadding,
          ),
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _header(context),
                      for (final (index, item) in items.indexed) ...[
                        if (index > 0) const SizedBox(height: _kItemGap),
                        item,
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              const Divider(height: 1, color: AppColors.border),
              const SizedBox(height: AppSpacing.xs),
              footer,
              const SizedBox(height: AppSpacing.xs),
              const AppVersionLabel(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xs,
        0,
        0,
        AppSpacing.gutter,
      ),
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          avatar ??
              InitialsAvatar(
                initials: initials,
                imagePath: AvatarSource.resolve(imagePath),
                size: _kAvatarSize,
              ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: AppText.titleSmall.copyWith(height: 1.35),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (subtitle.isNotEmpty)
                  Text(
                    subtitle,
                    style: AppText.bodySmall.copyWith(height: 1.4),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                if (badge != null)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xs),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: FittedBox(fit: BoxFit.scaleDown, child: badge),
                    ),
                  ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Close menu',
            onPressed: () => Navigator.pop(context),
            constraints: const BoxConstraints.tightFor(
              width: _kCloseSize,
              height: _kCloseSize,
            ),
            icon: const Icon(AppIcons.close, size: 22, color: AppColors.ink),
          ),
        ],
      ),
    );
  }
}
