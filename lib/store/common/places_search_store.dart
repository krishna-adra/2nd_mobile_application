import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../models/common/place_pick.dart';
import '../../services/common/places_service.dart';

const Duration kPlacesDebounce = Duration(milliseconds: 300);

enum PlacesSearchStatus { idle, loading, ready, empty, error }

/// Debounced search state for one open location sheet.
class PlacesSearchStore extends ChangeNotifier {
  PlacesSearchStore({
    required this._service,
    this.countryCode,
    this._debounce = kPlacesDebounce,
  });

  final PlacesService _service;
  final String? countryCode;
  final Duration _debounce;

  Timer? _timer;
  int _request = 0;
  bool _disposed = false;

  PlacesSearchStatus status = PlacesSearchStatus.idle;
  List<PlaceSuggestion> suggestions = const [];

  /// Real reason of the last failed search (invalid key, API not enabled, quota).
  String? errorMessage;

  void onQueryChanged(String query) {
    _timer?.cancel();
    final q = query.trim();
    _request++;
    if (q.isEmpty) {
      suggestions = const [];
      _set(PlacesSearchStatus.idle);
      return;
    }
    _set(PlacesSearchStatus.loading);
    final id = _request;
    _timer = Timer(_debounce, () => _search(q, id));
  }

  Future<void> _search(String q, int id) async {
    try {
      final result = await _service.autocomplete(q, countryCode: countryCode);
      if (id != _request) return;
      suggestions = result;
      errorMessage = null;
      _set(
        result.isEmpty ? PlacesSearchStatus.empty : PlacesSearchStatus.ready,
      );
    } catch (e) {
      if (id != _request) return;
      suggestions = const [];
      errorMessage = describePlacesError(e);
      _set(PlacesSearchStatus.error);
    }
  }

  /// Throws when Google cannot resolve the place; the sheet shows an error.
  Future<PlacePick> pick(PlaceSuggestion suggestion) =>
      _service.details(suggestion);

  void _set(PlacesSearchStatus next) {
    status = next;
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    super.dispose();
  }
}
