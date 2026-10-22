import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// On/off flags kept in the same secure storage as the token, for state that
/// must survive a restart (tour pending, notification prompt shown).
class FlagStorage {
  const FlagStorage([this._storage = const FlutterSecureStorage()]);

  static const _on = '1';

  final FlutterSecureStorage _storage;

  Future<bool> read(String key) async => await _storage.read(key: key) == _on;

  Future<void> write(String key, {required bool value}) =>
      value ? _storage.write(key: key, value: _on) : _storage.delete(key: key);
}
