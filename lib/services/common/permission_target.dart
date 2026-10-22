import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:permission_handler/permission_handler.dart';

import '../../components/common/sheets/permission_copy.dart';
import 'android_sdk.dart';

/// Permissions the app asks for at the moment a feature needs them.
/// [isUserInitiated] ones come from a button the user pressed, so a refusal
/// is explained with a toast (and asked again on the next attempt).
enum AppPermission {
  notification(PermissionCopy.notification, isUserInitiated: false),
  camera(PermissionCopy.camera),
  photos(PermissionCopy.photos),
  files(PermissionCopy.files),
  downloads(PermissionCopy.downloads);

  const AppPermission(this.copy, {this.isUserInitiated = true});

  final PermissionCopy copy;
  final bool isUserInitiated;

  /// The OS permission that guards this feature on this device, or null when
  /// the OS needs none (system pickers, web).
  ///
  /// - photos: Android 13+ `READ_MEDIA_IMAGES`; Android 12 and below
  ///   `READ_EXTERNAL_STORAGE`; iOS Photos.
  /// - files: Android 12 and below `READ_EXTERNAL_STORAGE`; Android 13+ and
  ///   iOS none (the document picker grants access to the chosen file only).
  /// - downloads: Android 9 and below `WRITE_EXTERNAL_STORAGE` (public
  ///   Download folder); Android 10+ (MediaStore) and iOS none.
  Future<Permission?> resolve(AndroidSdkReader readSdk) async {
    switch (this) {
      case AppPermission.notification:
        return Permission.notification;
      case AppPermission.camera:
        return kIsWeb ? null : Permission.camera;
      case AppPermission.photos:
        return _media(await _sdk(readSdk), Permission.photos);
      case AppPermission.files:
        return _media(await _sdk(readSdk), null);
      case AppPermission.downloads:
        final sdk = await _sdk(readSdk);
        return sdk != null && sdk < kAndroidScopedStorageSdk
            ? Permission.storage
            : null;
    }
  }

  static Future<int?> _sdk(AndroidSdkReader readSdk) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return null;
    return readSdk();
  }

  static Permission? _media(int? sdk, Permission? modern) {
    if (kIsWeb) return null;
    if (defaultTargetPlatform == TargetPlatform.iOS) return modern;
    if (sdk == null) return null;
    return sdk >= kAndroidMediaPermissionsSdk ? modern : Permission.storage;
  }
}
