import '../../models/common/json_read.dart';
import '../../models/professional/notification_item.dart';
import '../api/api_client.dart';
import '../api/api_endpoints.dart';
import 'ensure_success.dart';

/// Notification list and deletion (web: `handle_get_notifications`,
/// `handle_delete_notifications`). The web uses the same endpoints for every
/// role; [listPath] lets a role point at its own list endpoint.
class NotificationsService {
  NotificationsService(
    this._api, {
    this.listPath = ApiEndpoints.professionalNotifications,
  });

  final ApiClient _api;
  final String listPath;

  Future<List<NotificationItem>> fetch() async {
    final res = ensureSuccess(
      await _api.get(listPath),
      'Could not load notifications',
    );
    return readList(res.data).map(NotificationItem.fromJson).toList();
  }

  /// Deletes one notification, or every one when [id] is null (the web sends
  /// an empty `notification_id` for "All").
  Future<void> delete({String? id}) async {
    final res = await _api.post(
      ApiEndpoints.deleteNotifications,
      body: {'notification_id': id ?? ''},
    );
    ensureSuccess(res, 'Could not delete the notification');
  }
}
