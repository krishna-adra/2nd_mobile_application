import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_text.dart';

const double _kIconTile = 40;
const double _kEditHeight = 44;

/// Heading of a Me tab card: a blue icon tile, the title and an optional
/// trailing widget (the Edit button).
class ProfileCardHeader extends StatelessWidget {
  const ProfileCardHeader({
    super.key,
    required this.icon,
    required this.title,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: _kIconTile,
          height: _kIconTile,
          decoration: BoxDecoration(
            color: AppColors.primaryTint,
            borderRadius: AppRadius.buttonRadius,
          ),
          child: Icon(icon, size: 20, color: AppColors.primary),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              title,
              style: AppText.titleMedium.copyWith(
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
        if (trailing != null) ...[const SizedBox(width: 10), trailing!],
      ],
    );
  }
}

/// The 44px outlined "Edit" button next to a card heading.
class ProfileEditButton extends StatelessWidget {
  const ProfileEditButton({
    super.key,
    required this.semanticLabel,
    required this.onPressed,
  });

  final String semanticLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      excludeSemantics: true,
      child: OutlinedButton.icon(
        onPressed: onPressed,
        icon: const Icon(AppIcons.edit, size: 18),
        label: Text('Edit', style: AppText.labelLarge.copyWith(fontSize: 13)),
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, _kEditHeight),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          foregroundColor: AppColors.ink,
          backgroundColor: AppColors.white,
          side: const BorderSide(color: AppColors.borderStrong),
          shape: RoundedRectangleBorder(borderRadius: AppRadius.buttonRadius),
        ),
      ),
    );
  }
}
