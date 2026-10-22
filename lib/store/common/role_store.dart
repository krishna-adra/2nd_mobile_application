import 'package:flutter/foundation.dart';

import '../../models/common/user_role.dart';
import '../../services/api/api_client.dart';
import '../../utils/role_storage.dart';

/// The role of the signed-in user. Keeps the API client's `x-role` header and
/// the persisted flag in step; defaults to professional.
class RoleStore extends ChangeNotifier {
  RoleStore(
    this._storage,
    this._api, {
    UserRole initial = UserRole.professional,
  }) : _role = initial {
    _api.role = initial;
  }

  final RoleStorage _storage;
  final ApiClient _api;
  UserRole _role;

  UserRole get role => _role;

  bool get isEmployer => _role == UserRole.employer;

  Future<void> setRole(UserRole role) async {
    _role = role;
    _api.role = role;
    await _storage.write(role);
    notifyListeners();
  }

  /// Back to the professional default after sign-out.
  Future<void> reset() async {
    _role = UserRole.professional;
    _api.role = UserRole.professional;
    await _storage.clear();
    notifyListeners();
  }
}
