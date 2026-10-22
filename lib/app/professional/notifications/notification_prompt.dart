import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../services/common/permission_gate.dart';
import '../../../store/professional/notification_permission_store.dart';
import '../../../utils/toast.dart';

const String _kAlreadyOn =
    'Notifications are on. You can turn them off in your phone settings.';

/// The notification-permission flows: the one-time prompt after Home loads and
/// the manual "enable" from the account drawer.
abstract final class NotificationPrompt {
  /// Asks once per device, never again after the user has seen the sheet.
  static Future<void> maybeShow(BuildContext context) async {
    final store = context.read<NotificationPermissionStore>();
    if (!await store.shouldPrompt() || !context.mounted) return;
    await store.markPrompted();
    if (context.mounted) await _ask(context, store);
  }

  /// Drawer row: shows the sheet unless the permission is already granted.
  static Future<void> enable(BuildContext context) async {
    final store = context.read<NotificationPermissionStore>();
    await store.refresh();
    if (!context.mounted) return;
    if (store.isGranted) return showToast(context, _kAlreadyOn);
    await _ask(context, store);
  }

  static Future<void> _ask(
    BuildContext context,
    NotificationPermissionStore store,
  ) async {
    await const PermissionGate().ensure(context, AppPermission.notification);
    await store.refresh();
  }
}
