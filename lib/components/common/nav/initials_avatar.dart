import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_text.dart';
import '../../professional/home/cdn_image.dart';

/// Round orange avatar showing a user's initials (fallback when no photo).
class InitialsAvatar extends StatelessWidget {
  const InitialsAvatar({
    super.key,
    required this.initials,
    this.size = 44,
    this.onTap,
    this.label = 'Account menu',
    this.imagePath = '',
  });

  final String initials;
  final double size;
  final VoidCallback? onTap;
  final String label;

  /// CDN path of the user's photo; the initials show when empty or it fails.
  final String imagePath;

  Widget _initials() => SizedBox(
    width: size,
    height: size,
    child: Center(
      child: Text(
        initials,
        style: AppText.button.copyWith(fontSize: size * 0.32),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: onTap != null,
      label: label,
      child: Material(
        color: AppColors.action,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: size,
            height: size,
            child: ClipOval(
              child: CdnImage(
                path: imagePath,
                width: size,
                height: size,
                fallback: _initials(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
