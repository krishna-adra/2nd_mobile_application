import 'package:second_careers/models/common/user_role.dart';
import 'package:second_careers/utils/token_storage.dart';

/// In-memory stand-in for the secure-storage backed [TokenStorage].
class MemoryTokenStorage implements TokenStorage {
  final Map<UserRole, String> tokens = {};

  @override
  Future<String?> readAccess({UserRole role = UserRole.professional}) async => tokens[role];

  @override
  Future<void> save(String access, {UserRole role = UserRole.professional}) async => tokens[role] = access;

  @override
  Future<void> clear() async => tokens.clear();
}
