import 'package:flutter/foundation.dart';

import '../../app/common/offline/network_error.dart';
import '../../models/professional/home_data.dart';
import '../../services/api/api_exception.dart';
import '../../services/professional/home_service.dart';

/// Home tab state: the `/professional_updated_home` payload plus loading,
/// error and offline flags.
class HomeStore extends ChangeNotifier {
  HomeStore(this._service, {this.onFirstVisit});

  final HomeService _service;

  /// Called when the API flags a new user (web: raises the tour flags).
  final VoidCallback? onFirstVisit;

  HomeData? _data;
  bool _loading = false;
  bool _offline = false;
  String? _error;
  int _request = 0;

  HomeData? get data => _data;
  bool get isLoading => _loading;
  bool get isOffline => _offline;
  String? get error => _error;

  /// Forgets the previous user's data on sign-out. Does not notify: the
  /// screens are being torn down at that moment.
  void reset() {
    _data = null;
    _error = null;
    _offline = false;
  }

  Future<void> load() async {
    if (_data != null || _loading) return;
    await refresh();
  }

  /// A fresh visit: forgets the loaded data and loads it again with the
  /// skeleton. A reply to an earlier request is ignored.
  Future<void> resetAndLoad() {
    _data = null;
    return refresh();
  }

  Future<void> refresh() async {
    final token = ++_request;
    _loading = true;
    _error = null;
    _offline = false;
    notifyListeners();
    try {
      final data = await _service.fetchHome();
      if (token != _request) return;
      _data = data;
      if (data.isFirstVisit) onFirstVisit?.call();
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
}
