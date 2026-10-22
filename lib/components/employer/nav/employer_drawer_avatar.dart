import 'package:flutter/material.dart';

import '../../../models/common/avatar_source.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_text.dart';
import '../../professional/home/cdn_image.dart';

const double _kSize = 56;
const double _kRadius = 18;

/// The organisation's square orange avatar at the top of the account menu.
class EmployerDrawerAvatar extends StatelessWidget {
  const EmployerDrawerAvatar({
    super.key,
    required this.initials,
    this.imagePath = '',
  });

  final String initials;

  /// CDN path of the logo or photo; the initials show when empty or it fails.
  final String imagePath;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: _kSize,
      height: _kSize,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.action,
        borderRadius: BorderRadius.circular(_kRadius),
      ),
      clipBehavior: Clip.antiAlias,
      child: ExcludeSemantics(
        child: CdnImage(
          path: AvatarSource.resolve(imagePath),
          width: _kSize,
          height: _kSize,
          fallback: Center(
            child: Text(initials, style: AppText.button.copyWith(fontSize: 16)),
          ),
        ),
      ),
    );
  }
}
