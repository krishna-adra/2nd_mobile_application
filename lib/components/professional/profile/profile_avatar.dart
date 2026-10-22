import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../models/common/avatar_source.dart';
import '../../../models/professional/profile_data.dart';
import '../../../public/app_icons.dart';
import '../../../store/common/user_store.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_text.dart';
import '../home/cdn_image.dart';

const double _kAvatarSize = 92;
const double _kAvatarBorder = 4;
const double _kCameraSize = 32;
const double _kCameraBorder = 3;

/// Round profile photo (initials when there is none) with the blue camera
/// button on its lower right corner.
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({
    super.key,
    required this.profile,
    required this.onChangePhoto,
  });

  final ProfileData profile;
  final VoidCallback onChangePhoto;

  @override
  Widget build(BuildContext context) {
    const inner = _kAvatarSize - _kAvatarBorder * 2;
    final initials = Center(
      child: Text(
        profile.initials,
        style: AppText.displaySmall.copyWith(
          fontSize: 26,
          color: AppColors.white,
        ),
      ),
    );
    return SizedBox(
      width: _kAvatarSize,
      height: _kAvatarSize,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          GestureDetector(
            onTap: onChangePhoto,
            behavior: HitTestBehavior.opaque,
            child: Container(
              width: _kAvatarSize,
              height: _kAvatarSize,
              padding: const EdgeInsets.all(_kAvatarBorder),
              decoration: const BoxDecoration(
                color: AppColors.white,
                shape: BoxShape.circle,
              ),
              child: ClipOval(
                child: ColoredBox(
                  color: AppColors.action,
                  child: CdnImage(
                    path:
                        context.watch<UserStore?>()?.pathWithVersion(
                          profile.profileImage,
                        ) ??
                        AvatarSource.resolve(profile.profileImage),
                    width: inner,
                    height: inner,
                    fallback: initials,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            right: -2,
            bottom: 2,
            child: Semantics(
              button: true,
              label: 'Change photo',
              child: Material(
                color: AppColors.primary,
                shape: const CircleBorder(
                  side: BorderSide(
                    color: AppColors.white,
                    width: _kCameraBorder,
                  ),
                ),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: onChangePhoto,
                  child: const SizedBox(
                    width: _kCameraSize,
                    height: _kCameraSize,
                    child: Icon(
                      AppIcons.camera,
                      size: 16,
                      color: AppColors.white,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
