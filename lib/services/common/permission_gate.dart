import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../components/common/sheets/permission_sheet.dart';
import '../../utils/toast.dart';
import 'android_sdk.dart';
import 'permission_target.dart';

export 'permission_target.dart' show AppPermission;

/// Asks for a permission the friendly way. Granted (or limited): true at once.
/// Denied: explainer sheet, then the OS dialog. Blocked for good: sheet with
/// "Open settings"; when the user comes back the status is re-checked and the
/// original action goes on if it is now granted. Refused: toast, false. The
/// status is read from the OS on every call and a refusal is never remembered,
/// so the next attempt asks again.
class PermissionGate {
  const PermissionGate({this.readSdk = readAndroidSdkInt});

  final AndroidSdkReader readSdk;

  /// True when [kind] is granted and the caller may proceed.
  Future<bool> ensure(BuildContext context, AppPermission kind) async {
    final permission = await kind.resolve(readSdk);
    if (permission == null) return true;
    final status = await permission.status;
    if (_isAllowed(status)) return true;
    if (!context.mounted) return false;
    final blocked = _isBlocked(status);
    final agreed = await PermissionSheet.show(
      context,
      copy: kind.copy,
      opensSettings: blocked,
    );
    final allowed =
        agreed == true &&
        (blocked
            ? await _askInSettings(permission)
            : _isAllowed(await permission.request()));
    if (allowed) return true;
    if (kind.isUserInitiated && context.mounted) {
      showToast(context, kind.copy.deniedToast);
    }
    return false;
  }

  /// Opens system settings, waits for the app to resume, then re-checks.
  Future<bool> _askInSettings(Permission permission) async {
    final resumed = _ResumeWaiter()..start();
    try {
      if (!await openAppSettings()) return false;
      await resumed.future;
    } finally {
      resumed.stop();
    }
    return _isAllowed(await permission.status);
  }

  static bool _isAllowed(PermissionStatus s) =>
      s.isGranted || s.isProvisional || s.isLimited;

  static bool _isBlocked(PermissionStatus s) =>
      s.isPermanentlyDenied || s.isRestricted;
}

/// Completes the first time the app returns to the foreground.
class _ResumeWaiter with WidgetsBindingObserver {
  final Completer<void> _done = Completer<void>();

  Future<void> get future => _done.future;

  void start() => WidgetsBinding.instance.addObserver(this);

  void stop() => WidgetsBinding.instance.removeObserver(this);

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && !_done.isCompleted) {
      _done.complete();
    }
  }
}
