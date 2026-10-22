import 'package:permission_handler/permission_handler.dart';

/// Where the OS notification permission stands.
enum NotificationAccess { granted, denied, permanentlyDenied }

/// Thin wrapper over `permission_handler`'s notification permission. It only
/// handles permission; push delivery needs a Firebase project, which the app
/// does not have yet.
class NotificationPermissionService {
  const NotificationPermissionService();

  Future<NotificationAccess> status() async =>
      accessFor(await Permission.notification.status);

  /// Shows the OS dialog (Android 13+ / iOS) and returns the outcome.
  Future<NotificationAccess> request() async =>
      accessFor(await Permission.notification.request());

  Future<bool> openSettings() => openAppSettings();

  static NotificationAccess accessFor(PermissionStatus status) {
    if (status.isGranted || status.isProvisional || status.isLimited) {
      return NotificationAccess.granted;
    }
    if (status.isPermanentlyDenied || status.isRestricted) {
      return NotificationAccess.permanentlyDenied;
    }
    return NotificationAccess.denied;
  }
}
