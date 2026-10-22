import 'package:flutter/foundation.dart';

import '../../models/professional/learning_post.dart';
import '../../services/api/api_exception.dart';
import '../../services/professional/learning_service.dart';

/// The full on-demand video list for the "See all" page.
class OnDemandStore extends ChangeNotifier {
  OnDemandStore(this._service);

  final LearningService _service;

  List<LearningPost> _posts = const [];
  bool _loading = false;
  bool _loaded = false;
  String? _error;

  List<LearningPost> get posts => _posts;
  bool get isLoading => _loading;
  bool get isLoaded => _loaded;
  String? get error => _error;

  /// Distinct categories, in first-seen order.
  List<String> get categories => {
    for (final p in _posts)
      if (p.category.isNotEmpty) p.category,
  }.toList();

  Future<void> load() async {
    if (_loaded || _loading) return;
    await refresh();
  }

  Future<void> refresh() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _posts = await _service.fetchOnDemand();
      _loaded = true;
    } on ApiException catch (e) {
      _error = e.message;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
