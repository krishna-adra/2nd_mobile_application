import 'package:flutter/widgets.dart';

import '../../services/common/notification_permission_service.dart';
import '../../utils/flag_storage.dart';

const String kNotificationsPromptedKey = 'notifications_prompted';

/// OS notification permission plus the "already asked" memory. Device-level,
/// so it survives sign-out. Re-reads the OS state when the app is resumed,
/// e.g. after the user came back from system settings.
class NotificationPermissionStore extends ChangeNotifier
    with WidgetsBindingObserver {
  NotificationPermissionStore(this._service, this._flags);

  final NotificationPermissionService _service;
  final FlagStorage _flags;

  NotificationAccess _access = NotificationAccess.denied;

  NotificationAccess get access => _access;
  bool get isGranted => _access == NotificationAccess.granted;

  /// Starts refreshing the state whenever the app returns to the foreground.
  void watchLifecycle() => WidgetsBinding.instance.addObserver(this);

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> refresh() async {
    final next = await _service.status();
    if (next == _access) return;
    _access = next;
    notifyListeners();
  }

  /// True when the first-run prompt should appear: never shown before and the
  /// permission is not already granted.
  Future<bool> shouldPrompt() async {
    if (await _flags.read(kNotificationsPromptedKey)) return false;
    await refresh();
    return !isGranted;
  }

  Future<void> markPrompted() =>
      _flags.write(kNotificationsPromptedKey, value: true);

  Future<NotificationAccess> request() async {
    _access = await _service.request();
    notifyListeners();
    return _access;
  }

  Future<void> openSettings() => _service.openSettings();
}
