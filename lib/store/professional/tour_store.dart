import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../models/common/user_role.dart';
import '../../utils/flag_storage.dart';
import '../../utils/hash.dart';

/// Web `project_log` flags, one per guided tour.
const String kShowHomeTourKey = 'show_home_joy_ride';
const String kShowProfileTourKey = 'show_profile_joy_ride';
const String kShowPoolTourKey = 'show_pool_joy_ride';

const List<String> _kAllFlags = [
  kShowHomeTourKey,
  kShowProfileTourKey,
  kShowPoolTourKey,
];
const int _kAccountIdLength = 16;
const Duration _kReadyTimeout = Duration(seconds: 3);

/// Stable, non-reversible id of one account on this device: the e-mail plus the
/// role, so a different user (or the same e-mail in the other role) gets their
/// own tours. Null until the e-mail is known.
String? tourAccountId({required String? email, required UserRole role}) {
  final mail = (email ?? '').trim().toLowerCase();
  if (mail.isEmpty) return null;
  return sha256Hex('$mail|${role.headerValue}').substring(0, _kAccountIdLength);
}

/// Which guided tours are pending (web: `show_*_joy_ride` in `project_log`).
/// A flag is raised when the home API reports a first visit and cleared when
/// the tour ends or is skipped. Flags live in secure storage per account, and a
/// cleared flag is remembered as done so a tour never runs twice by itself.
class TourStore extends ChangeNotifier {
  TourStore(this._flags);

  final FlagStorage _flags;
  final Set<String> _pending = {};
  final Set<String> _done = {};
  final Completer<void> _ready = Completer<void>();
  String? _account;
  bool _isDisposed = false;

  bool isPending(String flag) => _pending.contains(flag);
  bool get showHome => isPending(kShowHomeTourKey);
  bool get showProfile => isPending(kShowProfileTourKey);
  bool get showPool => isPending(kShowPoolTourKey);

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }

  /// Completes once the signed-in account's saved flags are read (or after a
  /// short wait when the account is not known yet).
  Future<void> whenReady() =>
      _ready.future.timeout(_kReadyTimeout, onTimeout: () {});

  /// Switches to [account] and restores its saved flags. Flags raised before
  /// the account was known are kept and saved now; another account's flags are
  /// forgotten.
  Future<void> bindAccount(String? account) async {
    if (account == _account) return;
    if (_account != null) {
      _pending.clear();
      _done.clear();
    }
    _account = account;
    if (account == null) return notifyListeners();
    final saved = {
      for (final f in _kAllFlags) f: await _flags.read(_key(account, f)),
    };
    final finished = {
      for (final f in _kAllFlags) f: await _flags.read(_doneKey(account, f)),
    };
    if (_isDisposed || _account != account) return;
    final queued = _pending.difference({
      for (final f in _kAllFlags)
        if (saved[f]!) f,
    });
    for (final flag in _kAllFlags) {
      if (finished[flag]!) _done.add(flag);
      if (saved[flag]!) _pending.add(flag);
    }
    _pending.removeAll(_done);
    for (final flag in queued.intersection(_pending)) {
      await _flags.write(_key(account, flag), value: true);
    }
    if (!_ready.isCompleted) _ready.complete();
    notifyListeners();
  }

  /// The API reported a first visit: queue [flags] unless they already ran.
  Future<void> raise(Iterable<String> flags) async {
    final fresh = [
      for (final f in flags)
        if (!_pending.contains(f) && !_done.contains(f)) f,
    ];
    if (fresh.isEmpty) return;
    _pending.addAll(fresh);
    notifyListeners();
    final account = _account;
    if (account == null) return;
    for (final flag in fresh) {
      await _flags.write(_key(account, flag), value: true);
    }
  }

  /// The tour ended or was skipped: stop it for good.
  Future<void> clear(String flag) async {
    _pending.remove(flag);
    _done.add(flag);
    notifyListeners();
    final account = _account;
    if (account == null) return;
    await _flags.write(_key(account, flag), value: false);
    await _flags.write(_doneKey(account, flag), value: true);
  }

  Future<void> markFirstVisit() =>
      raise([kShowHomeTourKey, kShowProfileTourKey]);
  Future<void> markEmployerFirstVisit() =>
      raise([kShowHomeTourKey, kShowPoolTourKey]);
  Future<void> clearHome() => clear(kShowHomeTourKey);
  Future<void> clearProfile() => clear(kShowProfileTourKey);
  Future<void> clearPool() => clear(kShowPoolTourKey);

  /// Sign-out: forget what is in memory. Saved flags stay for the next visit
  /// of the same account.
  void reset() {
    _pending.clear();
    _done.clear();
    _account = null;
  }

  static String _key(String account, String flag) => 'tour.$account.$flag';
  static String _doneKey(String account, String flag) =>
      'tour.$account.$flag.done';
}
