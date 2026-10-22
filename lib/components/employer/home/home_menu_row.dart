import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_text.dart';

const double _kRowMinHeight = 64;
const double _kIconBox = 44;

/// One action of the job menu: a blue icon tile, a title with a line under it
/// and a chevron. A disabled row is greyed and does nothing.
class HomeMenuRow extends StatelessWidget {
  const HomeMenuRow({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.hasDivider = true,
    this.isEnabled = true,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool hasDivider;
  final bool isEnabled;

  @override
  Widget build(BuildContext context) {
    final tileColor = isEnabled ? AppColors.primaryTint : AppColors.surface;
    final iconColor = isEnabled ? AppColors.primary : AppColors.muted;
    return Semantics(
      button: true,
      enabled: isEnabled,
      label: '$title. $subtitle',
      excludeSemantics: true,
      child: InkWell(
        onTap: isEnabled ? onTap : null,
        child: Container(
          constraints: const BoxConstraints(minHeight: _kRowMinHeight),
          decoration: hasDivider
              ? const BoxDecoration(
                  border: Border(bottom: BorderSide(color: AppColors.border)),
                )
              : null,
          child: Row(
            children: [
              Container(
                width: _kIconBox,
                height: _kIconBox,
                decoration: BoxDecoration(
                  color: tileColor,
                  borderRadius: AppRadius.controlRadius,
                ),
                child: Icon(icon, size: 22, color: iconColor),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppText.bodyLarge.copyWith(
                        fontWeight: FontWeight.w700,
                        color: isEnabled ? AppColors.ink : AppColors.muted,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        subtitle,
                        style: AppText.labelLarge.copyWith(
                          fontWeight: FontWeight.w500,
                          color: AppColors.muted,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (isEnabled)
                const Icon(
                  AppIcons.chevronRight,
                  size: 22,
                  color: AppColors.muted,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
