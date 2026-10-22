import 'package:flutter/foundation.dart';

import '../../models/professional/help_video.dart';
import '../../services/api/api_exception.dart';
import '../../services/professional/help_service.dart';

/// Help videos list.
class HelpStore extends ChangeNotifier {
  HelpStore(this._service);

  final HelpService _service;

  List<HelpVideo> _videos = const [];
  bool _loading = false;
  bool _loaded = false;
  String? _error;
  int _request = 0;

  List<HelpVideo> get videos => _videos;
  bool get isLoading => _loading;
  bool get isLoaded => _loaded;
  String? get error => _error;

  Future<void> load() async {
    if (_loaded || _loading) return;
    await refresh();
  }

  /// A fresh visit: forgets the loaded videos and loads them again with the
  /// skeleton. A reply to an earlier request is ignored.
  Future<void> resetAndLoad() {
    _videos = const [];
    _loaded = false;
    return refresh();
  }

  Future<void> refresh() async {
    final token = ++_request;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final videos = await _service.fetchVideos();
      if (token != _request) return;
      _videos = videos;
      _loaded = true;
    } on ApiException catch (e) {
      if (token == _request) _error = e.message;
    } finally {
      if (token == _request) {
        _loading = false;
        notifyListeners();
      }
    }
  }
}
