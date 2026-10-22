import 'package:flutter/foundation.dart';

import '../../models/employer/post_job_listing.dart';
import '../../services/api/api_exception.dart';
import '../../services/employer/post_job_service.dart';

/// Which saved list a page shows.
enum ListingKind { drafts, templates }

/// Order of a saved list; [newest] keeps the backend's order.
enum ListingSort {
  newest('Newest first'),
  oldest('Oldest first'),
  title('Title A to Z');

  const ListingSort(this.label);
  final String label;
}

/// Status filter chips of the template page: all or one `job_status`.
const String kAllStatuses = '';

/// The saved drafts and past jobs the employer can start from, with search,
/// status filter, sort and a selected row. Shared by the draft sheet and the
/// two list pages.
class PostListingsStore extends ChangeNotifier {
  PostListingsStore(this._service);

  final PostJobService _service;

  final Map<ListingKind, List<PostJobListing>> _items = {
    for (final k in ListingKind.values) k: const [],
  };
  final Set<ListingKind> _loading = {};
  final Set<ListingKind> _loaded = {};
  final Map<ListingKind, String> _errors = {};

  String _query = '';
  String _status = kAllStatuses;
  ListingSort _sort = ListingSort.newest;
  String? _selectedId;
  bool _deleting = false;

  String get query => _query;
  String get status => _status;
  ListingSort get sort => _sort;
  String? get selectedId => _selectedId;
  bool get isDeleting => _deleting;

  bool isLoading(ListingKind kind) => _loading.contains(kind);
  bool hasLoaded(ListingKind kind) => _loaded.contains(kind);
  String? errorOf(ListingKind kind) => _errors[kind];

  /// Every item of [kind], unfiltered.
  List<PostJobListing> all(ListingKind kind) => _items[kind]!;

  /// Items of [kind] after search, status filter and sort.
  List<PostJobListing> visible(ListingKind kind) {
    final list = [
      for (final item in all(kind))
        if (item.matches(_query) &&
            (_status == kAllStatuses || item.status == _status))
          item,
    ];
    return switch (_sort) {
      ListingSort.newest => list,
      ListingSort.oldest => list.reversed.toList(),
      ListingSort.title =>
        list..sort(
          (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
        ),
    };
  }

  /// Distinct statuses of [kind], in first-seen order, for the filter chips.
  List<String> statuses(ListingKind kind) => {
    for (final i in all(kind))
      if (i.status.isNotEmpty) i.status,
  }.toList();

  PostJobListing? get selected {
    for (final list in _items.values) {
      for (final item in list) {
        if (item.id == _selectedId) return item;
      }
    }
    return null;
  }

  /// Loads [kind] unless it is loaded already (pass [force] to refresh).
  Future<void> load(ListingKind kind, {bool force = false}) async {
    if (_loading.contains(kind) || (_loaded.contains(kind) && !force)) return;
    _loading.add(kind);
    _errors.remove(kind);
    notifyListeners();
    try {
      _items[kind] = kind == ListingKind.drafts
          ? await _service.fetchDrafts()
          : await _service.fetchTemplates();
      _loaded.add(kind);
    } on ApiException catch (e) {
      _errors[kind] = e.message;
    } finally {
      _loading.remove(kind);
      notifyListeners();
    }
  }

  void setQuery(String value) {
    _query = value;
    notifyListeners();
  }

  void setStatus(String value) {
    _status = value;
    notifyListeners();
  }

  void setSort(ListingSort value) {
    _sort = value;
    notifyListeners();
  }

  void select(String id) {
    _selectedId = id;
    notifyListeners();
  }

  /// Clears search, filter, sort and selection when a list page opens.
  void resetView() {
    _query = '';
    _status = kAllStatuses;
    _sort = ListingSort.newest;
    _selectedId = null;
    notifyListeners();
  }

  /// Deletes a draft; returns an error message or null.
  Future<String?> deleteDraft(String id) async {
    _deleting = true;
    notifyListeners();
    try {
      await _service.deleteDraft(id);
      _items[ListingKind.drafts] = [
        for (final d in all(ListingKind.drafts))
          if (d.id != id) d,
      ];
      if (_selectedId == id) _selectedId = null;
      return null;
    } on ApiException catch (e) {
      return e.message;
    } finally {
      _deleting = false;
      notifyListeners();
    }
  }
}
