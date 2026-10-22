import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_text.dart';

const double _kRowHeight = 52;
const double _kBadgeHeight = 26;

/// One tappable row of the account drawer: icon, label and, at the end, an
/// unread [badge] or a plain [status] text such as On/Off.
class DrawerItem extends StatelessWidget {
  const DrawerItem({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.badge,
    this.status,
    this.color = AppColors.ink,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final String? badge;
  final String? status;

  /// Icon and label colour; the sign-out row uses the error colour.
  final Color color;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: AppRadius.controlRadius,
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: _kRowHeight),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            children: [
              Icon(icon, size: 22, color: color),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.bodyLarge.copyWith(
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
              ),
              if (status != null)
                Text(
                  status!,
                  style: AppText.bodySmall.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppColors.subtle,
                  ),
                ),
              if (badge != null)
                Container(
                  height: _kBadgeHeight,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.errorTint,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Text(
                    badge!,
                    style: AppText.bodySmall.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.error,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
