import 'package:permission_handler/permission_handler.dart';
// ignore: depend_on_referenced_packages
import 'package:permission_handler_platform_interface/permission_handler_platform_interface.dart'
    show PermissionHandlerPlatform;

/// In-memory `permission_handler` platform: [status] is what the OS reports,
/// [onRequest] is what the OS dialog resolves to, [onSettings] runs when
/// settings are opened (e.g. to flip [status] like a user would).
class FakePermissionPlatform extends PermissionHandlerPlatform {
  FakePermissionPlatform(
    this.status, {
    this.onRequest = PermissionStatus.granted,
    this.onSettings,
  });

  PermissionStatus status;
  PermissionStatus onRequest;
  void Function()? onSettings;
  int requests = 0;

  /// Every permission the app asked the OS dialog for, in order.
  final List<Permission> requested = [];
  int settingsOpened = 0;

  @override
  Future<PermissionStatus> checkPermissionStatus(Permission permission) async =>
      status;

  @override
  Future<Map<Permission, PermissionStatus>> requestPermissions(
    List<Permission> permissions,
  ) async {
    requests++;
    requested.addAll(permissions);
    status = onRequest;
    return {for (final p in permissions) p: status};
  }

  @override
  Future<bool> openAppSettings() async {
    settingsOpened++;
    onSettings?.call();
    return true;
  }

  @override
  Future<bool> shouldShowRequestPermissionRationale(
    Permission permission,
  ) async => false;
}
