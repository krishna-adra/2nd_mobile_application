import 'package:second_careers/models/common/user_role.dart';
import 'package:second_careers/utils/role_storage.dart';

/// In-memory stand-in for the secure-storage backed [RoleStorage].
class MemoryRoleStorage implements RoleStorage {
  UserRole? stored;

  @override
  Future<UserRole> read() async => stored ?? UserRole.professional;

  @override
  Future<void> write(UserRole role) async => stored = role;

  @override
  Future<void> clear() async => stored = null;
}
