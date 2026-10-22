import 'package:flutter/foundation.dart';

import '../../models/professional/next_chapter.dart';
import '../../services/professional/profile_overlay_service.dart';
import '../../utils/flag_storage.dart';

const String kShowProfileOverlayKey = 'show_profile_overlay';

/// The post-login "Review your profile" overlay (web: `show_profile_overlay`
/// in `project_log`, raised by `/login` when `resume_builder_model` is true).
/// The flag survives a restart and only a successful confirm clears it. Like
/// the web header's `profile_overlay_opened`, it opens once per session.
class ProfileOverlayStore extends ChangeNotifier {
  ProfileOverlayStore(this._service, this._flags);

  final ProfileOverlayService _service;
  final FlagStorage _flags;

  bool _pending = false;
  bool _closed = false;
  Future<void>? _restoring;

  /// True while the overlay is due or open: other first-visit prompts (the
  /// tour, the notification sheet) wait for it, as on the web.
  bool get isActive => _pending && !_closed;

  /// Reads the persisted flag. [loginFlag] is `/login`'s `resume_builder_model`
  /// right after signing in (it replaces whatever an earlier user left); null
  /// when the app restarted with a stored token. Safe to await often: only the
  /// first call counts.
  Future<void> ensureLoaded({bool? loginFlag}) =>
      _restoring ??= _restore(loginFlag);

  Future<void> _restore(bool? login) async {
    if (login != null) await _flags.write(kShowProfileOverlayKey, value: login);
    _pending = login ?? await _flags.read(kShowProfileOverlayKey);
    notifyListeners();
  }

  Future<ResumeBuilderData> fetch() => _service.fetch();

  /// Saves the answers; on success the flag is cleared for good. Throws the
  /// service's error otherwise and leaves the overlay open.
  Future<void> confirm(NextChapter answers, {required String email}) async {
    await _service.submit(answers, email: email);
    _pending = false;
    await _flags.write(kShowProfileOverlayKey, value: false);
    notifyListeners();
  }

  /// The overlay closed without saving (load failed): hide it for this
  /// session, keep the flag for the next sign-in.
  void closeForSession() {
    _closed = true;
    notifyListeners();
  }
}
