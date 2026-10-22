import 'package:flutter/foundation.dart';

import '../../models/professional/learning_marketplace.dart';
import '../../services/api/api_exception.dart';
import '../../services/professional/learning_service.dart';

/// Learn tab data: featured, live, on-demand, resources and perspectives.
class LearningStore extends ChangeNotifier {
  LearningStore(this._service);

  final LearningService _service;

  LearningMarketplace? _marketplace;
  bool _loading = false;
  String? _error;
  int _request = 0;

  LearningMarketplace? get marketplace => _marketplace;
  bool get isLoading => _loading;
  String? get error => _error;

  Future<void> load() async {
    if (_marketplace != null || _loading) return;
    await refresh();
  }

  /// A fresh visit: forgets the loaded lists and loads them again with the
  /// skeleton. A reply to an earlier request is ignored.
  Future<void> resetAndLoad() {
    _marketplace = null;
    return refresh();
  }

  Future<void> refresh() async {
    final token = ++_request;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final data = await _service.fetchMarketplace();
      if (token == _request) _marketplace = data;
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
