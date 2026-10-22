import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import 'navi_logo.dart';

const double _kAvatarSize = 44;
const String _kSubtitle = 'Your personal 2nd Careers guide';

/// Blue top bar of the Navi chat. Minimise hides the chat but keeps the
/// conversation; close ends it.
class NaviHeader extends StatelessWidget {
  const NaviHeader({
    super.key,
    required this.onClose,
    required this.onMinimize,
  });

  final VoidCallback onClose;
  final VoidCallback onMinimize;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.primary,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.md,
            18,
          ),
          child: Row(
            children: [
              const NaviLogo(size: _kAvatarSize),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        'Navi',
                        style: AppText.titleSmall.copyWith(
                          fontWeight: FontWeight.w800,
                          color: AppColors.white,
                        ),
                      ),
                    ),
                    Text(
                      _kSubtitle,
                      style: AppText.bodySmall.copyWith(
                        color: AppColors.primaryTint,
                      ),
                    ),
                  ],
                ),
              ),
              _HeaderButton(
                label: 'Minimise chat',
                icon: AppIcons.expandMore,
                onTap: onMinimize,
              ),
              const SizedBox(width: AppSpacing.xs),
              _HeaderButton(
                label: 'End chat',
                icon: AppIcons.close,
                onTap: onClose,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeaderButton extends StatelessWidget {
  const _HeaderButton({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: Tooltip(
        message: label,
        child: Material(
          color: AppColors.onActionSoft,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: SizedBox(
              width: _kAvatarSize,
              height: _kAvatarSize,
              child: Icon(icon, size: 24, color: AppColors.white),
            ),
          ),
        ),
      ),
    );
  }
}
