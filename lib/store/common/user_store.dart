import 'package:flutter/foundation.dart';

import '../../models/common/avatar_source.dart';
import '../../models/common/user_summary.dart';
import '../../services/api/api_exception.dart';
import '../../services/professional/user_service.dart';

/// Signed-in user's header data, shared by the home header, drawer and
/// profile tab. Call [load] once after login and [refresh] after edits.
class UserStore extends ChangeNotifier {
  UserStore(this._service);

  final UserService _service;

  UserSummary? _summary;
  bool _loading = false;
  String? _error;
  int _photoVersion = 0;

  UserSummary? get summary => _summary;
  bool get isLoading => _loading;
  String? get error => _error;

  Future<void> load() async {
    if (_summary != null || _loading) return;
    await refresh();
  }

  /// CDN path for the signed-in user's avatar: their photo, else the default
  /// picture (web: `profile_image || default`). After a photo change
  /// ([refresh] with `bustPhoto`) a `?v=` suffix makes the image cache fetch
  /// the picture again even when the backend reuses the file name.
  String get photoPath => pathWithVersion(_summary?.photoPath ?? '');

  /// Avatar path for the signed-in user: their photo, else [fallback] (for
  /// example an employer's logo), else the default picture.
  String avatarPath({String fallback = ''}) {
    final own = _summary?.photoPath ?? '';
    return pathWithVersion(own.isNotEmpty ? own : fallback);
  }

  /// [raw] resolved like [photoPath], with the current cache-busting version.
  String pathWithVersion(String raw) =>
      AvatarSource.resolve(raw, version: _photoVersion);

  Future<void> refresh({bool bustPhoto = false}) async {
    if (bustPhoto) _photoVersion++;
    final isErrorShown = _error != null;
    _loading = true;
    _error = null;
    // Nothing on screen reads the loading flag: tell listeners now only when
    // something they show changes (the photo address, or a cleared error).
    if (bustPhoto || isErrorShown) notifyListeners();
    try {
      _summary = await _service.fetchSummary();
    } on ApiException catch (e) {
      _error = e.message;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  void clear() {
    _summary = null;
    _photoVersion = 0;
    notifyListeners();
  }

  /// Lowers the unread badge after notifications are dismissed or read.
  void setNotificationCount(int count) {
    final current = _summary;
    if (current == null || current.notificationCount == count) return;
    _summary = current.withNotificationCount(count);
    notifyListeners();
  }
}
