import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models/common/user_role.dart';

/// Keychain / Keystore backed storage for the access tokens, one per role so
/// an employer session never overwrites a professional one. Nothing sensitive
/// ever goes into shared preferences.
class TokenStorage {
  const TokenStorage([this._storage = const FlutterSecureStorage()]);

  static const _accessKey = 'access_token';

  final FlutterSecureStorage _storage;

  /// The professional key keeps its original name so existing sessions survive.
  static String _keyFor(UserRole role) => role == UserRole.professional
      ? _accessKey
      : '${_accessKey}_${role.headerValue}';

  Future<String?> readAccess({UserRole role = UserRole.professional}) =>
      _storage.read(key: _keyFor(role));

  Future<void> save(String access, {UserRole role = UserRole.professional}) =>
      _storage.write(key: _keyFor(role), value: access);

  /// Signs every role out.
  Future<void> clear() => Future.wait([
    for (final role in UserRole.values) _storage.delete(key: _keyFor(role)),
  ]);
}
