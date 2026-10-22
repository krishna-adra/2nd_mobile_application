import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models/common/user_role.dart';

/// Remembers which role was signed in so the app reopens on the right side.
/// The role is not sensitive; it sits in the same store as the token only for
/// convenience.
class RoleStorage {
  const RoleStorage([this._storage = const FlutterSecureStorage()]);

  static const _roleKey = 'user_role';

  final FlutterSecureStorage _storage;

  Future<UserRole> read() async =>
      UserRole.fromStored(await _storage.read(key: _roleKey));

  Future<void> write(UserRole role) =>
      _storage.write(key: _roleKey, value: role.headerValue);

  Future<void> clear() => _storage.delete(key: _roleKey);
}
