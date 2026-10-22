import 'dart:io' show Platform;

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart' show kIsWeb, visibleForTesting;

/// Reads the Android API level, null when not on Android.
typedef AndroidSdkReader = Future<int?> Function();

/// First Android version with the granular media permissions (Android 13).
const int kAndroidMediaPermissionsSdk = 33;

/// First Android version with scoped storage (Android 10): saving to
/// Downloads through MediaStore needs no permission from here on.
const int kAndroidScopedStorageSdk = 29;

/// Used when the version cannot be read: assume a current device.
const int _kAssumedSdk = kAndroidMediaPermissionsSdk;

/// Tests set this to pretend to be on a given Android version.
@visibleForTesting
AndroidSdkReader? androidSdkOverride;

/// Reads the Android API level (`sdkInt`), or null on every other platform.
/// Falls back to a current version when the platform channel is unavailable.
Future<int?> readAndroidSdkInt() async {
  final override = androidSdkOverride;
  if (override != null) return override();
  if (kIsWeb || !Platform.isAndroid) return null;
  try {
    return (await DeviceInfoPlugin().androidInfo).version.sdkInt;
  } on Object {
    return _kAssumedSdk;
  }
}
