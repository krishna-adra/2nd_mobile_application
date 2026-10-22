import 'dart:collection' show UnmodifiableListView;

import 'package:flutter/foundation.dart';

import '../../app/common/offline/network_error.dart';
import '../../models/employer/pool_filters.dart';
import '../../models/employer/pool_page.dart';
import '../../models/employer/pool_professional.dart';
import '../../services/api/api_exception.dart';
import '../../services/employer/employer_pool_service.dart';
import '../../validate/employer/pool_validators.dart';

/// Talent pool list state: the applied search text and filters and the
/// profiles loaded so far. The list grows by one page each time the user
/// scrolls near the end ([loadMore]); a search, filter change or refresh starts
/// again from page 1. Without a search or filter the plain pool endpoint is
/// used, like the web.
class EmployerPoolStore extends ChangeNotifier {
  EmployerPoolStore(this._service);

  final EmployerPoolService _service;

  final List<PoolProfessional> _items = [];
  final Set<String> _ids = {};
  int _pagesLoaded = 0;
  int _total = 0;
  bool _isExhausted = false;
  String _searchText = '';
  PoolFilters _filters = const PoolFilters();
  bool _loading = false;
  bool _loadingMore = false;
  bool _offline = false;
  bool _hasLoaded = false;
  String? _error;
  String? _refreshError;
  String? _moreError;
  int _request = 0;

  List<PoolProfessional> get professionals => UnmodifiableListView(_items);
  int get total => _total;

  /// Pages fetched so far (the next one is `pagesLoaded + 1`).
  int get pagesLoaded => _pagesLoaded;
  String get searchText => _searchText;
  PoolFilters get filters => _filters;

  /// The first page is loading (skeleton); false while later pages load.
  bool get isLoading => _loading;
  bool get isLoadingMore => _loadingMore;
  bool get isOffline => _offline;
  String? get error => _error;

  /// Why the last next-page request failed; the list footer offers Retry.
  String? get loadMoreError => _moreError;
  bool get hasLoaded => _hasLoaded;

  /// Why the last [refresh] failed, or null; the old list stays on screen.
  String? get refreshError => _refreshError;

  /// More profiles are waiting on the server (loaded count is below the total).
  bool get hasMore => _hasLoaded && !_isExhausted && _items.length < _total;

  /// A search or a filter is applied.
  bool get hasQuery => _searchText.isNotEmpty || !_filters.isEmpty;

  /// Loads the first page the first time the tab is shown.
  Future<void> load() async {
    if (_hasLoaded || _loading) return;
    await _fetchFirst();
  }

  /// A fresh visit: search, filters, paging and errors go back to the
  /// defaults and page 1 loads again with the skeleton. Replies of requests
  /// started before are ignored.
  Future<void> resetAndLoad() {
    _searchText = '';
    _filters = const PoolFilters();
    _hasLoaded = false;
    _refreshError = null;
    return _fetchFirst();
  }

  /// Retries the first page after an error.
  Future<void> retry() => _fetchFirst();

  /// Pull-to-refresh: reloads page 1 (search and filters stay) and keeps the
  /// list on screen meanwhile, and after a failure ([refreshError] says why).
  /// From an error state it reloads like [retry].
  Future<void> refresh() {
    _refreshError = null;
    return _fetchFirst(keepList: _error == null && !_offline);
  }

  Future<void> search(String text) {
    _searchText = text.trim();
    return _fetchFirst();
  }

  Future<void> clearSearch() {
    _searchText = '';
    return _fetchFirst();
  }

  Future<void> applyFilters(PoolFilters filters) {
    _filters = filters;
    return _fetchFirst();
  }

  Future<void> clearFilters() => applyFilters(const PoolFilters());

  Future<void> removeFilter(String label) =>
      applyFilters(_filters.without(label));

  /// Appends the next page (same endpoint and filters, `page_number + 1`).
  /// Does nothing while a request runs or when everything is loaded; a failure
  /// is kept in [loadMoreError] so the list can show a Retry row.
  Future<void> loadMore() async {
    if (!hasMore || _loading || _loadingMore) return;
    final token = _request;
    _loadingMore = true;
    _moreError = null;
    notifyListeners();
    try {
      final next = await _load(_pagesLoaded, firstPageFlags: false);
      if (token != _request) return;
      _pagesLoaded++;
      final added = _append(next.professionals);
      _total = next.total;
      // A short page, or one with nothing new, means the server has no more.
      _isExhausted = next.professionals.length < kPoolPageSize || added == 0;
    } on ApiException catch (e) {
      if (token == _request) _moreError = e.message;
    } on Object catch (e) {
      if (!isNetworkError(e)) rethrow;
      if (token == _request) _moreError = kOfflineMessage;
    } finally {
      if (token == _request) {
        _loadingMore = false;
        notifyListeners();
      }
    }
  }

  /// Adds the profiles not shown yet; returns how many were new.
  int _append(List<PoolProfessional> incoming) {
    var added = 0;
    for (final p in incoming) {
      if (!_ids.add(p.professionalId)) continue;
      _items.add(p);
      added++;
    }
    return added;
  }

  void _reset() {
    _items.clear();
    _ids.clear();
    _pagesLoaded = 0;
    _total = 0;
    _isExhausted = false;
    _moreError = null;
  }

  Future<void> _fetchFirst({bool keepList = false}) async {
    final isSoft = keepList && _hasLoaded;
    final token = ++_request;
    _loading = !keepList;
    _loadingMore = false;
    _error = null;
    _offline = false;
    if (!keepList) _reset();
    notifyListeners();
    try {
      final first = await _load(0, firstPageFlags: false);
      if (token != _request) return;
      _reset();
      _append(first.professionals);
      _pagesLoaded = 1;
      _total = first.total;
      _isExhausted = first.professionals.length < kPoolPageSize;
      _hasLoaded = true;
    } on ApiException catch (e) {
      if (token != _request) return;
      if (isSoft) {
        _refreshError = e.message;
      } else {
        _error = e.message;
        _reset();
      }
    } on Object catch (e) {
      if (!isNetworkError(e)) rethrow;
      if (token == _request) {
        if (isSoft) {
          _refreshError = kOfflineMessage;
        } else {
          _offline = true;
          _reset();
        }
      }
    } finally {
      if (token == _request) {
        _loading = false;
        notifyListeners();
      }
    }
  }

  Future<PoolPage> _load(int index, {required bool firstPageFlags}) {
    if (!hasQuery) return _service.fetchPage(index + 1);
    final errors = validatePoolFilterPage(index + 1);
    if (errors.isNotEmpty) throw ApiException(errors.values.first);
    return _service.search(
      _filters.toRequest(
        searchText: _searchText,
        page: index + 1,
        firstPageFlags: firstPageFlags,
      ),
    );
  }
}
