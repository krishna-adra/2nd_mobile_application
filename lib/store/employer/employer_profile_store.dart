import 'package:flutter/foundation.dart';

import '../../app/common/offline/network_error.dart';
import '../../models/common/picked_document.dart';
import '../../models/employer/employer_org_profile.dart';
import '../../services/api/api_exception.dart';
import '../../services/employer/employer_profile_service.dart';
import '../../validate/employer/employer_profile_validators.dart';

/// Organisation profile and hiring team state. Every write resolves to an
/// error message, or null on success, and reloads the profile afterwards like
/// the web does.
class EmployerProfileStore extends ChangeNotifier {
  EmployerProfileStore(this._service, {this.onPhotoChanged});

  final EmployerProfileService _service;

  /// Called after a logo/photo upload or delete succeeded (the web updates the
  /// header's `profile_image`); the app refreshes the shared user details.
  final VoidCallback? onPhotoChanged;

  EmployerOrgProfile? _profile;
  bool _loading = false;
  bool _saving = false;
  bool _offline = false;
  String? _error;
  int _request = 0;

  EmployerOrgProfile? get profile => _profile;
  bool get isLoading => _loading;
  bool get isSaving => _saving;
  bool get isOffline => _offline;
  String? get error => _error;

  Future<void> load() async {
    if (_profile != null || _loading) return;
    await refresh();
  }

  /// A fresh visit: forgets the loaded profile and loads it again with the
  /// skeleton. A reply to an earlier request is ignored.
  Future<void> resetAndLoad() {
    _profile = null;
    return refresh();
  }

  Future<void> refresh() async {
    final token = ++_request;
    _loading = true;
    _error = null;
    _offline = false;
    notifyListeners();
    try {
      final profile = await _service.fetchProfile();
      if (token == _request) _profile = profile;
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

  Future<String?> saveOrganisation({
    required String orgType,
    required String sector,
    required String website,
  }) {
    final current = _profile;
    final errors = validateOrganisationDetails(
      orgType: orgType,
      sector: sector,
      city: current?.city,
      country: current?.country,
      websiteUrl: website,
    );
    if (errors.isNotEmpty) return Future.value(errors.values.first);
    final body = {
      'org_type': orgType,
      'sector': sector,
      'city': current!.city,
      'country': current.country,
      'website_url': website,
    };
    return _write(() => _service.updateOrganisation(body));
  }

  Future<String?> saveDescription(String description) {
    final errors = validateOrganisationDescription(description);
    if (errors.isNotEmpty) return Future.value(errors.values.first);
    return _write(() => _service.updateDescription(description));
  }

  Future<String?> addMember(Map<String, dynamic> body) =>
      _write(() => _service.addMember(body));

  Future<String?> updateMember(
    Map<String, dynamic> body, {
    required bool isOwner,
  }) => _write(() => _service.updateMember(body, isOwner: isOwner));

  Future<String?> deleteMember(String userId) {
    final errors = validateDeleteTeamMember(userId);
    if (errors.isNotEmpty) return Future.value(errors.values.first);
    return _write(() => _service.deleteMember(userId));
  }

  Future<String?> uploadLogo(PickedDocument file) =>
      _write(() => _service.uploadLogo(file), photo: true);

  Future<String?> deleteLogo() => _write(_service.deleteLogo, photo: true);

  Future<String?> _write(
    Future<void> Function() action, {
    bool photo = false,
  }) async {
    _saving = true;
    notifyListeners();
    try {
      await action();
      _profile = await _service.fetchProfile();
      if (photo) onPhotoChanged?.call();
      return null;
    } on ApiException catch (e) {
      return e.message;
    } on Object catch (e) {
      if (!isNetworkError(e)) rethrow;
      return kOfflineMessage;
    } finally {
      _saving = false;
      notifyListeners();
    }
  }
}
