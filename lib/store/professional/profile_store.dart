import 'package:flutter/foundation.dart';

import '../../app/common/offline/network_error.dart';
import '../../models/common/picked_document.dart';
import '../../models/professional/profile_data.dart';
import '../../services/api/api_exception.dart';
import '../../services/professional/profile_service.dart';

const String _kLoadFailed = 'Could not load your profile. Please try again.';

/// Profile ("Me") state. Every write method resolves to an error message, or
/// null on success, and reloads the profile afterwards like the web does.
/// [onChanged] lets the header summary (profile percentage) refresh too.
class ProfileStore extends ChangeNotifier {
  ProfileStore(this._service, {this.onChanged});

  final ProfileService _service;
  final VoidCallback? onChanged;

  ProfileData? _profile;
  bool _loading = false;
  bool _saving = false;
  bool _offline = false;
  String? _error;
  int _request = 0;
  final Set<String> _busyKeys = {};

  ProfileData? get profile => _profile;
  bool get isLoading => _loading;
  bool get isSaving => _saving;
  bool get isOffline => _offline;
  String? get error => _error;

  /// Forgets the previous user's data on sign-out. Does not notify: the
  /// screens are being torn down at that moment.
  void reset() {
    _profile = null;
    _error = null;
    _offline = false;
  }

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
      if (token == _request) {
        if (isNetworkError(e)) {
          _offline = true;
        } else {
          // An unexpected payload must end in the retry view, not a skeleton forever.
          _error = _kLoadFailed;
        }
      }
    } finally {
      if (token == _request) {
        _loading = false;
        notifyListeners();
      }
    }
  }

  Future<String?> savePersonalDetails(Map<String, dynamic> params) =>
      _write(() => _service.updatePersonalDetails(params));

  Future<String?> saveAbout(String about) =>
      _write(() => _service.updateAbout(about));

  Future<String?> savePreferences(String preferences) =>
      _write(() => _service.updatePreferences(preferences));

  Future<String?> saveExperience(Map<String, dynamic> params) =>
      _write(() => _service.saveExperience(params));

  Future<String?> deleteExperience(int id) => _write(
    () => _service.deleteExperience(id),
    busyKey: ProfileBusyKeys.experience(id),
  );

  Future<String?> saveEducation(Map<String, dynamic> params) =>
      _write(() => _service.saveEducation(params));

  Future<String?> deleteEducation(int id) => _write(
    () => _service.deleteEducation(id),
    busyKey: ProfileBusyKeys.education(id),
  );

  Future<String?> saveSkill(Map<String, dynamic> params) =>
      _write(() => _service.saveSkill(params));

  Future<String?> deleteSkill(int id) => _write(
    () => _service.deleteSkill(id),
    busyKey: ProfileBusyKeys.skill(id),
  );

  Future<String?> saveLanguage(Map<String, dynamic> params) =>
      _write(() => _service.saveLanguage(params));

  Future<String?> deleteLanguage(int id) => _write(
    () => _service.deleteLanguage(id),
    busyKey: ProfileBusyKeys.language(id),
  );

  Future<String?> saveAdditionalInfo(Map<String, dynamic> params) =>
      _write(() => _service.saveAdditionalInfo(params));

  Future<String?> deleteAdditionalInfo(int id) => _write(
    () => _service.deleteAdditionalInfo(id),
    busyKey: ProfileBusyKeys.info(id),
  );

  Future<String?> saveSocialLink(Map<String, dynamic> params) =>
      _write(() => _service.saveSocialLink(params));

  Future<String?> deleteSocialLink(int id) => _write(
    () => _service.deleteSocialLink(id),
    busyKey: ProfileBusyKeys.social(id),
  );

  Future<String?> uploadResume(PickedDocument file) => _tracked(
    ProfileBusyKeys.resumeUpload,
    () => _write(() => _service.uploadResume(file)),
  );

  Future<String?> uploadVideo(PickedDocument file) => _tracked(
    ProfileBusyKeys.videoUpload,
    () => _write(() => _service.uploadVideo(file)),
  );

  Future<String?> deleteVideo() =>
      _write(_service.deleteVideo, busyKey: ProfileBusyKeys.video);

  /// Marks [key] busy while [action] runs, so a card can show its own
  /// "please wait" text (resume parsing, video upload).
  Future<String?> _tracked(
    String key,
    Future<String?> Function() action,
  ) async {
    _busyKeys.add(key);
    notifyListeners();
    try {
      return await action();
    } finally {
      _busyKeys.remove(key);
      notifyListeners();
    }
  }

  Future<String?> deleteResume() =>
      _write(_service.deleteResume, busyKey: ProfileBusyKeys.resume);

  Future<String?> uploadPhoto(PickedDocument file) =>
      _write(() => _service.uploadPhoto(file));

  Future<String?> deletePhoto() =>
      _write(_service.deletePhoto, busyKey: ProfileBusyKeys.photo);

  /// Whether the delete keyed [key] (see [ProfileBusyKeys]) is running.
  bool isBusy(String key) => _busyKeys.contains(key);

  /// A keyed write marks only its own item busy, not the whole page; a second
  /// call for the same key while it runs is ignored.
  Future<String?> _write(
    Future<void> Function() action, {
    String? busyKey,
  }) async {
    if (busyKey != null) {
      if (!_busyKeys.add(busyKey)) return null;
    } else {
      _saving = true;
    }
    notifyListeners();
    try {
      await action();
      _profile = await _service.fetchProfile();
      onChanged?.call();
      return null;
    } on ApiException catch (e) {
      return e.message;
    } on Object catch (e) {
      if (!isNetworkError(e)) rethrow;
      return kOfflineMessage;
    } finally {
      if (busyKey != null) {
        _busyKeys.remove(busyKey);
      } else {
        _saving = false;
      }
      notifyListeners();
    }
  }
}

/// Keys for [ProfileStore.isBusy], one per deletable item.
abstract final class ProfileBusyKeys {
  static String experience(int id) => 'experience:$id';
  static String education(int id) => 'education:$id';
  static String skill(int id) => 'skill:$id';
  static String language(int id) => 'language:$id';
  static String info(int id) => 'info:$id';
  static String social(int id) => 'social:$id';
  static const String resume = 'resume';
  static const String photo = 'photo';
  static const String video = 'video';
  static const String resumeUpload = 'resume_upload';
  static const String videoUpload = 'video_upload';
}
