import 'package:flutter/foundation.dart';

import '../../app/common/offline/network_error.dart';
import '../../models/professional/notification_item.dart';
import '../../services/api/api_exception.dart';
import '../../services/professional/notifications_service.dart';

/// Notification list. [onUnreadChanged] keeps the header badge
/// (`UserStore.setNotificationCount`) in step with the list.
class NotificationsStore extends ChangeNotifier {
  NotificationsStore(this._service, {this.onUnreadChanged});

  final NotificationsService _service;
  final ValueChanged<int>? onUnreadChanged;

  List<NotificationItem> _items = const [];
  bool _loading = false;
  bool _offline = false;
  String? _error;
  int _request = 0;

  List<NotificationItem> get items => _items;
  bool get isLoading => _loading;
  bool get isOffline => _offline;
  String? get error => _error;
  int get unreadCount => _items.where((n) => n.isUnread).length;

  /// Forgets the previous user's data on sign-out. Does not notify: the
  /// screens are being torn down at that moment.
  void reset() {
    _items = const [];
    _error = null;
    _offline = false;
  }

  /// A fresh visit: forgets the loaded list (skeleton) and loads it again.
  Future<void> resetAndLoad() {
    _items = const [];
    return load();
  }

  Future<void> load() async {
    final token = ++_request;
    _loading = true;
    _error = null;
    _offline = false;
    notifyListeners();
    try {
      final items = await _service.fetch();
      if (token != _request) return;
      _items = items;
      onUnreadChanged?.call(unreadCount);
    } on ApiException catch (e) {
      if (token == _request) _error = e.message;
    } on Object catch (e) {
      if (!isNetworkError(e)) rethrow;
      if (token == _request) _offline = true;
    } finally {
      if (token == _request) {
        _loading = false;
        notifyListeners();
      }
    }
  }

  /// Removes one notification at once (a swipe cannot wait for the network)
  /// and restores it if the server refuses. Returns an error message or null.
  Future<String?> delete(NotificationItem item) => _delete(
    id: item.id,
    remaining: _items.where((n) => n.id != item.id).toList(),
  );

  /// Removes every notification (web "All").
  Future<String?> deleteAll() => _delete(remaining: const []);

  Future<String?> _delete({
    String? id,
    required List<NotificationItem> remaining,
  }) async {
    final previous = _items;
    _items = remaining;
    onUnreadChanged?.call(unreadCount);
    notifyListeners();
    try {
      await _service.delete(id: id);
      return null;
    } on ApiException catch (e) {
      _restore(previous);
      return e.message;
    } on Object catch (e) {
      _restore(previous);
      if (!isNetworkError(e)) rethrow;
      return kOfflineMessage;
    }
  }

  void _restore(List<NotificationItem> previous) {
    _items = previous;
    onUnreadChanged?.call(unreadCount);
    notifyListeners();
  }
}
